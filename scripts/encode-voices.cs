#:property PublishAot=false

// Encodes the voice packs' narration to mono Ogg Vorbis from the reference-archive originals named
// in voice-sources.json, or only measures those originals. Needs ffmpeg and ffprobe on PATH. Run
// with --help for the options (Options.Usage below).

using System.Collections.Concurrent;
using System.Diagnostics;
using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.Json.Serialization;
using System.Text.RegularExpressions;

// A side (L−R) channel this far below the mid (L+R) channel is codec noise, not stereo content.
const double StereoThresholdDb = -30;
const double TruePeakCeilingDb = -1;
var inv = CultureInfo.InvariantCulture;

Options options;
try
{
    if (args.Any(a => a is "--help" or "-h"))
    {
        Console.WriteLine(Options.Usage);
        return 0;
    }
    options = Options.Parse(args);
}
catch (ArgumentException ex)
{
    Console.Error.WriteLine(ex.Message);
    Console.Error.WriteLine();
    Console.Error.WriteLine(Options.Usage);
    return 2;
}

var scriptDir = (string)AppContext.GetData("EntryPointFileDirectoryPath")!;
var sourcesPath = Path.GetFullPath(options.Sources ?? Path.Combine(scriptDir, "voice-sources.json"));
var repoRoot = Path.GetFullPath(Path.Combine(scriptDir, ".."));
var archiveRoot = Path.GetFullPath(options.ArchiveRoot);
var outRoot = options.Out is null ? repoRoot : Path.GetFullPath(options.Out);

if (!Directory.Exists(archiveRoot))
{
    Console.Error.WriteLine($"Archive root not found: {archiveRoot}");
    return 2;
}

List<Job> jobs;
try
{
    jobs = LoadJobs(sourcesPath, options.Only);
}
catch (Exception ex) when (ex is FormatException or JsonException or IOException)
{
    Console.Error.WriteLine($"{sourcesPath}: {ex.Message}");
    return 2;
}
if (jobs.Count == 0)
{
    Console.WriteLine("No files selected.");
    return 0;
}

var problems = VerifySources(jobs);
if (problems.Count > 0)
{
    Console.Error.WriteLine("Nothing was measured or encoded:");
    foreach (var problem in problems)
    {
        Console.Error.WriteLine($"  {problem}");
    }
    return 1;
}

var parallel = new ParallelOptions { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount / 2) };

Console.WriteLine($"Measuring {jobs.Count} source clip(s) from {archiveRoot}");
var measured = RunAll(jobs, job => Measure(job));
if (measured is null)
{
    return 1;
}

PrintSources(measured);
var loudness = LoudnessSummary(measured);
PrintLoudness(loudness);

if (options.Quality is not { } quality)
{
    WriteJson(new Report("measure", null, measured.Select(m => new FileReport(m, null)).ToList(), loudness));
    return 0;
}

var stereo = measured.Where(m => m.SideToMidDb > StereoThresholdDb).ToList();
var unsafeGain = measured.Where(m => m.Job.Gain != 0 && m.TruePeakDb + m.Job.Gain > TruePeakCeilingDb).ToList();
if (stereo.Count > 0 || unsafeGain.Count > 0)
{
    Console.Error.WriteLine("Nothing was encoded:");
    foreach (var m in stereo)
    {
        Console.Error.WriteLine($"  {m.Job.Key}: side is {Db(m.SideToMidDb)} dB below mid, above {StereoThresholdDb} dB: real stereo content, decide by ear before downmixing");
    }
    foreach (var m in unsafeGain)
    {
        Console.Error.WriteLine($"  {m.Job.Key}: gain {Db(m.Job.Gain)} dB leaves true peak at {Db(m.TruePeakDb + m.Job.Gain)} dBTP, above {TruePeakCeilingDb} dBTP");
    }
    return 1;
}

Console.WriteLine();
Console.WriteLine($"Encoding {jobs.Count} file(s) at libvorbis quality {quality.ToString(inv)} into {outRoot}");
var encoded = RunAll(measured, m => Encode(m, quality));
if (encoded is null)
{
    return 1;
}

PrintEncoded(encoded);
WriteJson(new Report("encode", quality, encoded.Select(e => new FileReport(e.Source, e)).ToList(), loudness));
return 0;

List<Job> LoadJobs(string path, IReadOnlyList<string> only)
{
    var file = JsonSerializer.Deserialize<SourcesFile>(File.ReadAllText(path), JsonOptions.Read)
        ?? throw new FormatException("empty file");
    var filters = only.Select(Glob.ToRegex).ToList();
    var result = new List<Job>();
    foreach (var (key, source) in file.Files.OrderBy(f => f.Key, StringComparer.Ordinal))
    {
        if (filters.Count > 0 && !filters.Any(f => f.IsMatch(key)))
        {
            continue;
        }
        var parts = key.Split('/');
        const string marker = "-voices-";
        var languageAt = parts[0].LastIndexOf(marker, StringComparison.Ordinal);
        if (parts.Length != 3 || parts.Any(p => p.Length == 0) || languageAt <= 0 || parts[0].EndsWith(marker, StringComparison.Ordinal))
        {
            throw new FormatException($"{key}: a key is <pack>-voices-<language>/<track>/<slug>");
        }
        if (source.Clip is null || source.Sha256 is null)
        {
            throw new FormatException($"{key}: needs clip and sha256");
        }
        if (source.Start < 0 || source.End <= (source.Start ?? 0))
        {
            throw new FormatException($"{key}: start must be at least 0 and end after start");
        }
        var language = parts[0][(languageAt + marker.Length)..];
        var relative = $"{parts[0]}/assets/audio/vo/{language}/{parts[1]}/{parts[2]}.ogg";
        result.Add(new Job(key, relative, source.Clip, source.Sha256, source.Start, source.End, source.Gain ?? 0));
    }
    return result;
}

List<string> VerifySources(List<Job> jobs)
{
    var result = new List<string>();
    foreach (var job in jobs)
    {
        var clip = ClipPath(job);
        if (!File.Exists(clip))
        {
            result.Add($"{job.Key}: clip not found: {clip}");
            continue;
        }
        var hash = Convert.ToHexStringLower(SHA256.HashData(File.ReadAllBytes(clip)));
        if (!hash.Equals(job.Sha256, StringComparison.OrdinalIgnoreCase))
        {
            result.Add($"{job.Key}: {job.Clip} has SHA-256 {hash}, not the {job.Sha256} in the source map");
        }
    }
    if (options.Out is null && options.Quality is not null)
    {
        foreach (var dir in jobs.Select(j => Path.GetDirectoryName(Path.Combine(repoRoot, j.OutputPath))!).Distinct())
        {
            if (!Directory.Exists(dir))
            {
                result.Add($"voice pack folder not found: {dir}");
            }
        }
    }
    return result;
}

List<TResult>? RunAll<TIn, TResult>(IReadOnlyList<TIn> items, Func<TIn, TResult> work)
{
    var results = new ConcurrentBag<(int Index, TResult Result)>();
    var failures = new ConcurrentBag<string>();
    var done = 0;
    Parallel.For(0, items.Count, parallel, i =>
    {
        try
        {
            results.Add((i, work(items[i])));
        }
        catch (Exception ex)
        {
            failures.Add(ex is InvalidOperationException ? ex.Message : $"{ex.GetType().Name}: {ex.Message}");
        }
        Console.Write($"\r  {Interlocked.Increment(ref done)}/{items.Count}");
    });
    Console.WriteLine();
    if (!failures.IsEmpty)
    {
        Console.Error.WriteLine($"{failures.Count} file(s) failed:");
        foreach (var failure in failures.Order(StringComparer.Ordinal))
        {
            Console.Error.WriteLine($"  {failure}");
        }
        return null;
    }
    return results.OrderBy(r => r.Index).Select(r => r.Result).ToList();
}

Measured Measure(Job job)
{
    var clip = ClipPath(job);
    var probe = ProbeFile(job.Key, clip);
    if (probe.Channels != 2)
    {
        throw new InvalidOperationException($"{job.Key}: {job.Clip} has {probe.Channels} channel(s); the sources are stereo");
    }

    var stats = "astats@{0}=metadata=0:measure_perchannel=none:measure_overall=RMS_level+Peak_level,anullsink";
    var graph = $"[0:a]{TrimFilter(job)}asplit=3[l][s][m];[l]ebur128=peak=true:framelog=quiet[out];"
        + $"[s]pan=mono|c0=0.5*c0-0.5*c1,{string.Format(inv, stats, "side")};"
        + $"[m]pan=mono|c0=0.5*c0+0.5*c1,{string.Format(inv, stats, "mid")}";
    var log = Ffmpeg(job.Key, ["-i", clip, "-filter_complex", graph, "-map", "[out]", "-f", "null", "-"]);

    var (lufs, truePeak) = Ebur128(job.Key, log);
    var sideRms = Stat(job.Key, log, "side", "RMS level dB");
    var midRms = Stat(job.Key, log, "mid", "RMS level dB");
    if (job.End > probe.Duration || job.Start >= probe.Duration)
    {
        throw new InvalidOperationException($"{job.Key}: start/end lie past the end of {job.Clip} ({probe.Duration.ToString("F2", inv)}s)");
    }
    var duration = (job.End ?? probe.Duration) - (job.Start ?? 0);
    return new Measured(job, duration, probe.Bitrate, lufs, truePeak, sideRms - midRms, Stat(job.Key, log, "side", "Peak level dB"));
}

Encoded Encode(Measured source, double quality)
{
    var job = source.Job;
    var target = Path.Combine(outRoot, job.OutputPath);
    Directory.CreateDirectory(Path.GetDirectoryName(target)!);
    var temp = target + ".tmp";
    var gain = job.Gain == 0 ? "" : $",volume={job.Gain.ToString("0.0#", inv)}dB";
    try
    {
        Ffmpeg(job.Key, [
            "-i", ClipPath(job),
            "-af", $"{TrimFilter(job)}pan=mono|c0=0.5*c0+0.5*c1{gain}",
            "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact",
            "-c:a", "libvorbis", "-q:a", quality.ToString(inv),
            "-f", "ogg", "-y", temp,
        ]);
        File.Move(temp, target, overwrite: true);
    }
    finally
    {
        File.Delete(temp);
    }

    // ebur128 counts a mono file as one channel; dualmono matches how it sounds on two speakers,
    // which is what the stereo source's figure measured.
    var log = Ffmpeg(job.Key, ["-i", target, "-af", "ebur128=peak=true:dualmono=true:framelog=quiet", "-f", "null", "-"]);
    var (lufs, truePeak) = Ebur128(job.Key, log);
    var probe = ProbeFile(job.Key, target);
    return new Encoded(source, new FileInfo(target).Length, probe.Duration, probe.Bitrate, lufs, truePeak);
}

string TrimFilter(Job job)
{
    if (job.Start is null && job.End is null)
    {
        return "";
    }
    var bounds = new List<string>();
    if (job.Start is { } start)
    {
        bounds.Add($"start={start.ToString(inv)}");
    }
    if (job.End is { } end)
    {
        bounds.Add($"end={end.ToString(inv)}");
    }
    return $"atrim={string.Join(':', bounds)},asetpts=PTS-STARTPTS,";
}

string ClipPath(Job job) => Path.Combine(archiveRoot, job.Clip);

Probe ProbeFile(string key, string path)
{
    var json = Run("ffprobe", key, ["-v", "error", "-select_streams", "a:0",
        "-show_entries", "stream=channels:format=duration,size", "-of", "json", path]).Output;
    using var doc = JsonDocument.Parse(json);
    var format = doc.RootElement.GetProperty("format");
    var duration = double.Parse(format.GetProperty("duration").GetString()!, inv);
    var size = long.Parse(format.GetProperty("size").GetString()!, inv);
    var channels = doc.RootElement.GetProperty("streams")[0].GetProperty("channels").GetInt32();
    return new Probe(channels, duration, size * 8 / duration / 1000);
}

string Ffmpeg(string key, string[] arguments) =>
    Run("ffmpeg", key, ["-hide_banner", "-nostdin", "-nostats", .. arguments]).Error;

(string Output, string Error) Run(string tool, string key, string[] arguments)
{
    var start = new ProcessStartInfo(tool) { RedirectStandardOutput = true, RedirectStandardError = true };
    foreach (var argument in arguments)
    {
        start.ArgumentList.Add(argument);
    }
    using var process = Process.Start(start)!;
    var output = process.StandardOutput.ReadToEndAsync();
    var error = process.StandardError.ReadToEndAsync();
    process.WaitForExit();
    if (process.ExitCode != 0)
    {
        var tail = string.Join(" | ", error.Result.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries).TakeLast(3));
        throw new InvalidOperationException($"{key}: {tool} exited with {process.ExitCode}: {tail}");
    }
    return (output.Result, error.Result);
}

(double Lufs, double TruePeak) Ebur128(string key, string log)
{
    var summary = log[(log.LastIndexOf("Summary:", StringComparison.Ordinal) is var at and >= 0
        ? at : throw new InvalidOperationException($"{key}: ebur128 printed no summary"))..];
    return (Number(key, summary, @"I:\s+(\S+) LUFS"), Number(key, summary, @"Peak:\s+(\S+) dBFS"));
}

double Stat(string key, string log, string instance, string name) =>
    Number(key, log, $@"\[astats@{instance} @ [^\]]+\] {Regex.Escape(name)}: (\S+)");

double Number(string key, string text, string pattern)
{
    var match = Regex.Match(text, pattern);
    if (!match.Success)
    {
        throw new InvalidOperationException($"{key}: no match for /{pattern}/ in ffmpeg's output");
    }
    var value = match.Groups[1].Value;
    return value is "-inf" ? double.NegativeInfinity : double.Parse(value, inv);
}

Loudness LoudnessSummary(List<Measured> rows)
{
    // A recording shared by several files counts once.
    var sorted = rows.DistinctBy(r => (r.Job.Clip, r.Job.Start, r.Job.End)).Select(r => r.Lufs).Order().ToList();
    var median = sorted.Count % 2 == 1
        ? sorted[sorted.Count / 2]
        : (sorted[sorted.Count / 2 - 1] + sorted[sorted.Count / 2]) / 2;
    var gains = rows.Select(r =>
    {
        var wanted = median - r.Lufs;
        var gain = Math.Min(wanted, TruePeakCeilingDb - r.TruePeakDb);
        return new SuggestedGain(r.Job.Key, Math.Round(wanted, 1), Math.Round(gain, 1));
    }).ToList();
    return new Loudness(median, sorted[^1] - sorted[0], sorted.Count, gains);
}

void PrintSources(List<Measured> rows)
{
    Console.WriteLine();
    Console.WriteLine($"{"Source",-58} {"Length",7} {"kbit/s",7} {"LUFS",6} {"dBTP",6} {"S/M dB",7} {"S pk",6}");
    foreach (var m in rows)
    {
        Console.WriteLine(string.Create(inv, $"{m.Job.Key,-58} {m.Duration,7:F1} {m.SourceKbps,7:F0} {m.Lufs,6:F1} {m.TruePeakDb,6:F1} {Db(m.SideToMidDb),7} {Db(m.SidePeakDb),6}"));
    }
    var stereo = rows.Count(m => m.SideToMidDb > StereoThresholdDb);
    Console.WriteLine();
    Console.WriteLine(stereo == 0
        ? $"Channels: every side (L−R) channel is more than {-StereoThresholdDb} dB below its mid."
        : $"Channels: {stereo} source(s) have a side channel within {-StereoThresholdDb} dB of the mid, which may be real stereo content.");
}

void PrintLoudness(Loudness loudness)
{
    Console.WriteLine(string.Create(inv, $"Loudness over the {loudness.Recordings} selected recording(s): median {loudness.MedianLufs:F1} LUFS, spread {loudness.SpreadLu:F1} LU (normalize only past about 3 LU)."));
    if (loudness.SpreadLu > 3)
    {
        Console.WriteLine($"Gain to the median, capped so true peak ends at or below {TruePeakCeilingDb} dBTP:");
        foreach (var g in loudness.Gains.Where(g => Math.Abs(g.Capped) >= 0.1))
        {
            var missed = g.Capped < g.ToMedian - 0.05 ? string.Create(inv, $" (wanted {g.ToMedian:+0.0;-0.0}: misses the median under the cap)") : "";
            Console.WriteLine(string.Create(inv, $"  {g.Key,-58} {g.Capped,6:+0.0;-0.0} dB{missed}"));
        }
    }
}

void PrintEncoded(List<Encoded> rows)
{
    Console.WriteLine();
    Console.WriteLine($"{"Output",-58} {"kbit/s",7} {"LUFS",6} {"dBTP",6} {"S/M dB",7} {"Size",9} {"Change",7}");
    foreach (var e in rows)
    {
        var before = SourceBytes(e.Source);
        var overCeiling = e.TruePeakDb > TruePeakCeilingDb ? " *" : "";
        Console.WriteLine(string.Create(inv, $"{e.Source.Job.Key,-58} {e.Kbps,7:F1} {e.Lufs,6:F1} {e.TruePeakDb,6:F1} {Db(e.Source.SideToMidDb),7} {Kb(e.Bytes),9} {Percent(e.Bytes, before),7}{overCeiling}"));
    }
    var over = rows.Count(e => e.TruePeakDb > TruePeakCeilingDb);
    if (over > 0)
    {
        Console.WriteLine($"* {over} output(s) have a true peak above {TruePeakCeilingDb} dBTP.");
    }
    var sourceBytes = rows.Sum(e => SourceBytes(e.Source));
    var outputBytes = rows.Sum(e => e.Bytes);
    var seconds = rows.Sum(e => e.Duration);
    Console.WriteLine();
    Console.WriteLine(string.Create(inv, $"Total: {Mb(sourceBytes)} -> {Mb(outputBytes)} ({Percent(outputBytes, sourceBytes)}), average {outputBytes * 8 / seconds / 1000:F1} kbit/s"));
}

void WriteJson(Report report)
{
    if (options.Json is { } path)
    {
        File.WriteAllText(path, JsonSerializer.Serialize(report, JsonOptions.Write));
        Console.WriteLine($"Report written to {Path.GetFullPath(path)}");
    }
}

// The source's share of its clip's bytes: all of them, or a cut's proportion.
static long SourceBytes(Measured m) => (long)(m.SourceKbps * 1000 / 8 * m.Duration);

static string Db(double value) =>
    double.IsNegativeInfinity(value) ? "-inf" : value.ToString("F1", CultureInfo.InvariantCulture);

static string Kb(long bytes) => (bytes / 1024.0).ToString("F1", CultureInfo.InvariantCulture) + " KB";

static string Mb(long bytes) => (bytes / 1024.0 / 1024.0).ToString("F2", CultureInfo.InvariantCulture) + " MB";

static string Percent(long after, long before) =>
    before == 0 ? "n/a" : ((after - before) * 100.0 / before).ToString("+0.0;-0.0", CultureInfo.InvariantCulture) + "%";

record SourcesFile([property: JsonPropertyName("_comment")] string? Comment, Dictionary<string, Source> Files);

record Source(string? Clip, string? Sha256, double? Start, double? End, double? Gain);

record Job(string Key, string OutputPath, string Clip, string Sha256, double? Start, double? End, double Gain);

record Probe(int Channels, double Duration, double Bitrate);

record Measured(Job Job, double Duration, double SourceKbps, double Lufs, double TruePeakDb, double SideToMidDb, double SidePeakDb);

record Encoded(Measured Source, long Bytes, double Duration, double Kbps, double Lufs, double TruePeakDb);

record SuggestedGain(string Key, double ToMedian, double Capped);

record Loudness(double MedianLufs, double SpreadLu, int Recordings, List<SuggestedGain> Gains);

record FileReport(Measured Source, Encoded? Output);

record Report(string Mode, double? Quality, List<FileReport> Files, Loudness Loudness);

static class JsonOptions
{
    public static readonly JsonSerializerOptions Read = new()
    {
        PropertyNamingPolicy = JsonNamingPolicy.SnakeCaseLower,
        UnmappedMemberHandling = JsonUnmappedMemberHandling.Disallow,
    };

    public static readonly JsonSerializerOptions Write = new()
    {
        PropertyNamingPolicy = JsonNamingPolicy.SnakeCaseLower,
        WriteIndented = true,
        NumberHandling = JsonNumberHandling.AllowNamedFloatingPointLiterals,
    };
}

record Options(string ArchiveRoot, double? Quality, string? Out, string? Sources, string? Json, List<string> Only)
{
    public const string Usage = """
        Usage: dotnet run scripts/encode-voices.cs -- <archive-root> (--measure | --quality <q>)
                   [--out <dir>] [--only <glob>]... [--sources <file>] [--json <file>]

        Reads scripts/voice-sources.json: each voice-pack narration file and the reference-archive
        clip it comes from. Refuses to run if any clip's SHA-256 differs from the map's, so it
        never encodes a previous re-encode. <archive-root> is the Unity project folder of Renegade
        Game Studios' community-resources release (the folder holding Assets/).

          --measure          Encode nothing. Report each source clip's length, bitrate, integrated
                             loudness (LUFS, EBU R128), true peak, and side (L-R) level relative to
                             mid (L+R), then the loudness spread and median of the selected
                             recordings. With a spread past about 3 LU it also lists each file's
                             gain to the median, capped so true peak ends at or below -1 dBTP,
                             and marks the files the cap keeps from the median.
          --quality <q>      Measure, then encode each clip to mono Ogg Vorbis (libvorbis -q:a <q>,
                             fractions allowed) with its start/end cut and gain, no resampling.
                             Refuses if any source may have stereo content (side within 30 dB of
                             mid) or a file's gain leaves its true peak above -1 dBTP. Reports
                             each output's bitrate, loudness (dual-mono), true peak (marking any
                             above -1 dBTP) and size.
          --out <dir>        Write outputs under <dir>, in the same <pack>/assets/... layout,
                             instead of over the voice packs' own files.
          --only <glob>      Only the keys (<pack>/<track>/<slug>) matching <glob>. Repeatable.
                             '*' stays within one segment, '**' spans segments.
          --sources <file>   Another source map instead of scripts/voice-sources.json.
          --json <file>      Also write the report as JSON.

        Example (listening-test candidates):
          dotnet run scripts/encode-voices.cs -- <archive-root> --quality 1 --out ../vo-q1
              --only "*/male/peaceintro" --only "*/female/peaceintro"
        """;

    public static Options Parse(string[] args)
    {
        string? root = null, output = null, sources = null, json = null;
        double? quality = null;
        var measure = false;
        var only = new List<string>();

        for (var i = 0; i < args.Length; i++)
        {
            switch (args[i])
            {
                case "--measure": measure = true; break;
                case "--quality":
                    var q = Value(args, ref i);
                    quality = double.TryParse(q, NumberStyles.Float, CultureInfo.InvariantCulture, out var parsed) && parsed is >= -1 and <= 10
                        ? parsed
                        : throw new ArgumentException($"--quality takes a number from -1 to 10, not {q}.");
                    break;
                case "--out": output = Value(args, ref i); break;
                case "--only": only.Add(Value(args, ref i)); break;
                case "--sources": sources = Value(args, ref i); break;
                case "--json": json = Value(args, ref i); break;
                case var a when a.StartsWith("--", StringComparison.Ordinal):
                    throw new ArgumentException($"Unknown option: {a}");
                default:
                    if (root is not null)
                    {
                        throw new ArgumentException($"Unexpected argument: {args[i]}");
                    }
                    root = args[i];
                    break;
            }
        }

        if (root is null)
        {
            throw new ArgumentException("Missing <archive-root>.");
        }
        if (measure == quality.HasValue)
        {
            throw new ArgumentException("Give exactly one of --measure or --quality <q>.");
        }
        if (measure && output is not null)
        {
            throw new ArgumentException("--out has no effect with --measure.");
        }
        return new Options(root, quality, output, sources, json, only);
    }

    static string Value(string[] args, ref int i) =>
        i + 1 < args.Length ? args[++i] : throw new ArgumentException($"{args[i]} needs a value.");
}

static class Glob
{
    public static Regex ToRegex(string glob)
    {
        var g = glob.Replace('\\', '/');
        var sb = new StringBuilder("^");
        for (var i = 0; i < g.Length; i++)
        {
            var c = g[i];
            if (c == '*' && i + 1 < g.Length && g[i + 1] == '*')
            {
                i++;
                if (i + 1 < g.Length && g[i + 1] == '/')
                {
                    i++;
                    sb.Append("(?:.*/)?");
                }
                else
                {
                    sb.Append(".*");
                }
            }
            else if (c == '*')
            {
                sb.Append("[^/]*");
            }
            else if (c == '?')
            {
                sb.Append("[^/]");
            }
            else
            {
                sb.Append(Regex.Escape(c.ToString()));
            }
        }
        return new Regex(sb.Append('$').ToString(), RegexOptions.IgnoreCase | RegexOptions.CultureInvariant);
    }
}
