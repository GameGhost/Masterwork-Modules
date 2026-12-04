#:package Magick.NET-Q8-AnyCPU@14.*

// Converts every PNG under a root directory to WebP: lossy (q90) by default, lossless for paths
// matching a --lossless glob. Run with --help for the options (Options.Usage below).

using System.Collections.Concurrent;
using System.Globalization;
using System.Net;
using System.Text;
using System.Text.RegularExpressions;
using ImageMagick;
using ImageMagick.Formats;

const int LossyQuality = 90;
const int CropSize = 160;
const uint CropScale = 3;
var midGrey = new MagickColor("#808080");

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

var root = Path.GetFullPath(options.Root);
if (!Directory.Exists(root))
{
    Console.Error.WriteLine($"Root directory not found: {root}");
    return 2;
}

var lossless = options.Lossless.Select(Glob.ToRegex).ToList();
var excludes = options.Excludes.Select(Glob.ToRegex).ToList();

var jobs = Directory.EnumerateFiles(root, "*", SearchOption.AllDirectories)
    .Where(p => p.EndsWith(".png", StringComparison.OrdinalIgnoreCase))
    .Select(p => Path.GetRelativePath(root, p).Replace('\\', '/'))
    .Where(rel => !excludes.Any(g => g.IsMatch(rel)))
    .Order(StringComparer.Ordinal)
    .Select(rel => new Job(rel, lossless.Any(g => g.IsMatch(rel)) ? Mode.Lossless : Mode.Lossy))
    .ToList();

if (jobs.Count == 0)
{
    Console.WriteLine("No PNG files to convert.");
    return 0;
}

string? previewDir = options.PreviewDir is null ? null : Path.GetFullPath(options.PreviewDir);
if (previewDir is not null)
{
    var relToRoot = Path.GetRelativePath(root, previewDir);
    if (relToRoot == "." || !(relToRoot == ".." || relToRoot.StartsWith(".." + Path.DirectorySeparatorChar) || Path.IsPathRooted(relToRoot)))
    {
        Console.Error.WriteLine($"--preview must be outside <root>: {previewDir}");
        return 2;
    }
    Directory.CreateDirectory(previewDir);
}
else
{
    var clashes = jobs.Select(j => WebPPath(Path.Combine(root, j.RelativePath))).Where(File.Exists).ToList();
    if (clashes.Count > 0)
    {
        Console.Error.WriteLine("A .webp already exists next to these PNGs; nothing was converted:");
        foreach (var clash in clashes)
        {
            Console.Error.WriteLine($"  {Path.GetRelativePath(root, clash)}");
        }
        return 1;
    }
}

Console.WriteLine($"{(previewDir is null ? "Applying" : "Previewing")} {jobs.Count} PNG(s) under {root}");

var results = new ConcurrentBag<Result>();
var failures = new ConcurrentBag<(string Path, string Error)>();
var done = 0;

Parallel.ForEach(
    jobs,
    new ParallelOptions { MaxDegreeOfParallelism = Math.Max(1, Environment.ProcessorCount / 2) },
    job =>
    {
        try
        {
            results.Add(Convert(job));
        }
        catch (Exception ex)
        {
            failures.Add((job.RelativePath, ex.Message));
        }
        var n = Interlocked.Increment(ref done);
        Console.Write($"\r  {n}/{jobs.Count}");
    });
Console.WriteLine();

var ordered = results.OrderBy(r => r.Job.RelativePath, StringComparer.Ordinal).ToList();

if (previewDir is not null)
{
    WriteCsv(Path.Combine(previewDir, "results.csv"), ordered);
    WriteIndex(Path.Combine(previewDir, "index.html"), ordered);
    Console.WriteLine($"Preview written to {previewDir}");
}

PrintTotals(ordered);

if (!failures.IsEmpty)
{
    Console.Error.WriteLine($"{failures.Count} file(s) failed:");
    foreach (var (path, error) in failures.OrderBy(f => f.Path, StringComparer.Ordinal))
    {
        Console.Error.WriteLine($"  {path}: {error}");
    }
    return 1;
}
return 0;

Result Convert(Job job)
{
    var pngPath = Path.Combine(root, job.RelativePath);
    var pngBytes = new FileInfo(pngPath).Length;

    using var image = new MagickImage(pngPath);
    // Stripping drops any embedded ICC profile, so bring the pixels into sRGB first.
    if (image.GetColorProfile() is { } profile
        && profile.Description?.Contains("sRGB", StringComparison.OrdinalIgnoreCase) != true)
    {
        image.TransformColorSpace(ColorProfiles.SRGB);
    }
    image.Strip();

    var webp = Encode(image, job.Mode);

    if (previewDir is null)
    {
        var webpPath = WebPPath(pngPath);
        var tempPath = webpPath + ".tmp";
        try
        {
            File.WriteAllBytes(tempPath, webp);
            File.Move(tempPath, webpPath);
        }
        finally
        {
            File.Delete(tempPath);
        }
        File.Delete(pngPath);
        return new Result(job, pngBytes, webp.Length, null, null);
    }

    var previewPath = WebPPath(Path.Combine(previewDir, job.RelativePath));
    Directory.CreateDirectory(Path.GetDirectoryName(previewPath)!);
    File.WriteAllBytes(previewPath, webp);

    using var flatPng = Flatten(image);
    using var decoded = new MagickImage(webp);
    using var flatWebp = Flatten(decoded);
    // Magick.NET reports the SSIM metric as a distortion (0 = identical), i.e. 1 - SSIM.
    var ssim = 1 - flatPng.Compare(flatWebp, ErrorMetric.StructuralSimilarity);

    var crop = MostDetailedArea(flatPng);
    var cropStem = "_crops/" + job.RelativePath[..^".png".Length];
    var cropDir = Path.GetDirectoryName(Path.Combine(previewDir, cropStem))!;
    Directory.CreateDirectory(cropDir);
    WriteCrop(flatPng, crop, Path.Combine(previewDir, cropStem + ".png.png"));
    WriteCrop(flatWebp, crop, Path.Combine(previewDir, cropStem + ".webp.png"));

    return new Result(job, pngBytes, webp.Length, ssim, new Preview(crop, cropStem, image.Width, image.Height));
}

byte[] Encode(MagickImage image, Mode mode)
{
    using var clone = (MagickImage)image.Clone();
    clone.Format = MagickFormat.WebP;
    WebPWriteDefines defines;
    if (mode == Mode.Lossless)
    {
        // In lossless mode quality is compression effort, not fidelity: 100 is the smallest output.
        clone.Quality = 100;
        defines = new WebPWriteDefines { Lossless = true, Method = 6 };
    }
    else
    {
        clone.Quality = LossyQuality;
        defines = new WebPWriteDefines { Method = 6, UseSharpYuv = true, AlphaQuality = 100 };
    }
    clone.Settings.SetDefines(defines);
    return clone.ToByteArray();
}

MagickImage Flatten(MagickImage image)
{
    var flat = (MagickImage)image.Clone();
    flat.BackgroundColor = midGrey;
    flat.Alpha(AlphaOption.Remove);
    flat.ColorType = ColorType.TrueColor;
    return flat;
}

// The square window (up to CropSize) with the most luminance gradient: the place where lossy
// artefacts would show first.
MagickGeometry MostDetailedArea(MagickImage flat)
{
    var w = (int)flat.Width;
    var h = (int)flat.Height;
    var cw = Math.Min(CropSize, w);
    var ch = Math.Min(CropSize, h);
    if (cw == w && ch == h)
    {
        return new MagickGeometry(0, 0, (uint)w, (uint)h);
    }

    using var pixels = flat.GetPixels();
    var rgb = pixels.ToByteArray(PixelMapping.RGB)!;
    var luma = new int[w * h];
    for (var i = 0; i < luma.Length; i++)
    {
        luma[i] = (299 * rgb[i * 3] + 587 * rgb[i * 3 + 1] + 114 * rgb[i * 3 + 2]) / 1000;
    }

    // Summed-area table of |dx| + |dy|, one row and column of padding.
    var sat = new long[(w + 1) * (h + 1)];
    for (var y = 0; y < h; y++)
    {
        long rowSum = 0;
        for (var x = 0; x < w; x++)
        {
            var v = luma[y * w + x];
            var dx = x + 1 < w ? Math.Abs(luma[y * w + x + 1] - v) : 0;
            var dy = y + 1 < h ? Math.Abs(luma[(y + 1) * w + x] - v) : 0;
            rowSum += dx + dy;
            sat[(y + 1) * (w + 1) + x + 1] = sat[y * (w + 1) + x + 1] + rowSum;
        }
    }

    var step = Math.Max(1, Math.Min(cw, ch) / 8);
    long best = -1;
    int bestX = 0, bestY = 0;
    for (var y = 0; y + ch <= h; y += step)
    {
        for (var x = 0; x + cw <= w; x += step)
        {
            var sum = sat[(y + ch) * (w + 1) + x + cw] - sat[y * (w + 1) + x + cw]
                    - sat[(y + ch) * (w + 1) + x] + sat[y * (w + 1) + x];
            if (sum > best)
            {
                best = sum;
                bestX = x;
                bestY = y;
            }
        }
    }
    return new MagickGeometry(bestX, bestY, (uint)cw, (uint)ch);
}

void WriteCrop(MagickImage flat, MagickGeometry area, string path)
{
    using var crop = (MagickImage)flat.CloneArea(area);
    crop.ResetPage();
    crop.Sample(crop.Width * CropScale, crop.Height * CropScale);
    crop.Write(path, MagickFormat.Png);
}

void WriteCsv(string path, IReadOnlyList<Result> rows)
{
    var sb = new StringBuilder("path,mode,png_bytes,webp_bytes,ssim\n");
    foreach (var r in rows)
    {
        sb.Append(CultureInfo.InvariantCulture,
            $"{CsvField(r.Job.RelativePath)},{ModeName(r.Job.Mode)},{r.PngBytes},{r.WebPBytes},{r.Ssim:F5}\n");
    }
    File.WriteAllText(path, sb.ToString());
}

void WriteIndex(string path, IReadOnlyList<Result> rows)
{
    var sb = new StringBuilder();
    sb.Append("""
        <!DOCTYPE html>
        <html lang="en"><head><meta charset="utf-8"><title>PNG vs WebP</title>
        <style>
        body { font-family: system-ui, sans-serif; margin: 1.5rem; background: #222; color: #ddd; }
        table.totals td, table.totals th { padding: 0.2rem 0.8rem; text-align: right; }
        table.totals th:first-child { text-align: left; }
        section { margin: 2rem 0; border-top: 1px solid #555; padding-top: 1rem; }
        .pair { display: flex; gap: 1rem; flex-wrap: wrap; }
        figure { margin: 0; }
        figcaption { font-size: 0.85rem; margin-bottom: 0.3rem; }
        img { image-rendering: pixelated; display: block; }
        .low { color: #f88; }
        </style></head><body>
        <h1>PNG vs WebP</h1>
        <p>Each crop is the image's most detailed area, flattened on mid-grey and enlarged 3&times;
        (nearest neighbour). SSIM is measured over the whole image at native size, also on mid-grey.
        Lowest SSIM first.</p>

        """);
    sb.Append(TotalsHtml(rows));

    foreach (var r in rows.OrderBy(r => r.Ssim).ThenBy(r => r.Job.RelativePath, StringComparer.Ordinal))
    {
        var crop = r.Preview!;
        var webpHref = Href(WebPPath(r.Job.RelativePath));
        var low = r.Ssim < 0.95 ? " class=\"low\"" : "";
        sb.Append(CultureInfo.InvariantCulture, $"""
            <section>
            <h3>{WebUtility.HtmlEncode(r.Job.RelativePath)}</h3>
            <p>{ModeName(r.Job.Mode)} &middot; {crop.ImageWidth}&times;{crop.ImageHeight} &middot;
            PNG {Kb(r.PngBytes)} &rarr; WebP {Kb(r.WebPBytes)} ({Percent(r.WebPBytes, r.PngBytes)}) &middot;
            <span{low}>SSIM {r.Ssim:F4}</span> &middot;
            crop at {crop.Area.X},{crop.Area.Y} ({crop.Area.Width}&times;{crop.Area.Height}) &middot;
            <a href="{webpHref}">full WebP</a></p>
            <div class="pair">
            <figure><figcaption>PNG</figcaption><img loading="lazy" src="{Href(crop.CropStem + ".png.png")}" alt=""></figure>
            <figure><figcaption>WebP</figcaption><img loading="lazy" src="{Href(crop.CropStem + ".webp.png")}" alt=""></figure>
            </div>
            </section>

            """);
    }
    sb.Append("</body></html>\n");
    File.WriteAllText(path, sb.ToString());
}

string TotalsHtml(IReadOnlyList<Result> rows)
{
    var sb = new StringBuilder("<table class=\"totals\"><tr><th></th><th>Files</th><th>PNG</th><th>WebP</th><th>Change</th></tr>\n");
    foreach (var (label, files, png, webp) in Totals(rows))
    {
        sb.Append(CultureInfo.InvariantCulture,
            $"<tr><th>{label}</th><td>{files}</td><td>{Mb(png)}</td><td>{Mb(webp)}</td><td>{Percent(webp, png)}</td></tr>\n");
    }
    return sb.Append("</table>\n").ToString();
}

void PrintTotals(IReadOnlyList<Result> rows)
{
    Console.WriteLine();
    Console.WriteLine($"{"",-10} {"Files",6} {"PNG",12} {"WebP",12} {"Change",8}");
    foreach (var (label, files, png, webp) in Totals(rows))
    {
        Console.WriteLine($"{label,-10} {files,6} {Mb(png),12} {Mb(webp),12} {Percent(webp, png),8}");
    }
}

IEnumerable<(string Label, int Files, long PngBytes, long WebPBytes)> Totals(IReadOnlyList<Result> rows)
{
    foreach (var (label, group) in new[]
    {
        ("Lossy", rows.Where(r => r.Job.Mode == Mode.Lossy).ToList()),
        ("Lossless", rows.Where(r => r.Job.Mode == Mode.Lossless).ToList()),
        ("Total", rows.ToList()),
    })
    {
        yield return (label, group.Count, group.Sum(r => r.PngBytes), group.Sum(r => r.WebPBytes));
    }
}

static string WebPPath(string pngPath) => Path.ChangeExtension(pngPath, ".webp");

static string ModeName(Mode mode) => mode == Mode.Lossless ? "lossless" : "lossy";

static string Href(string relativePath) =>
    string.Join('/', relativePath.Split('/').Select(Uri.EscapeDataString));

static string CsvField(string value) =>
    value.IndexOfAny([',', '"', '\n']) >= 0 ? $"\"{value.Replace("\"", "\"\"")}\"" : value;

static string Kb(long bytes) => (bytes / 1024.0).ToString("F1", CultureInfo.InvariantCulture) + " KB";

static string Mb(long bytes) => (bytes / 1024.0 / 1024.0).ToString("F2", CultureInfo.InvariantCulture) + " MB";

static string Percent(long after, long before) =>
    before == 0 ? "n/a" : ((after - before) * 100.0 / before).ToString("+0.0;-0.0", CultureInfo.InvariantCulture) + "%";

enum Mode { Lossy, Lossless }

record Job(string RelativePath, Mode Mode);

record Preview(MagickGeometry Area, string CropStem, uint ImageWidth, uint ImageHeight);

record Result(Job Job, long PngBytes, long WebPBytes, double? Ssim, Preview? Preview);

record Options(string Root, string? PreviewDir, List<string> Lossless, List<string> Excludes)
{
    public const string Usage = """
        Usage: dotnet run scripts/convert-images.cs -- <root> (--preview <dir> | --apply)
                   [--lossless <glob>]... [--exclude <glob>]...

        Converts every *.png under <root>. Lossy: quality 90, method 6, sharp YUV, alpha quality
        100. Lossless (paths matching --lossless): method 6. Metadata is stripped from both.

          --preview <dir>    Change nothing under <root>. Write to <dir> (outside <root>) the
                             converted files, results.csv (path, mode, PNG bytes, WebP bytes, SSIM
                             at native size over mid-grey) and index.html (a 3x crop of each
                             image's most detailed area, PNG beside WebP, lowest SSIM first).
          --apply            Write each .webp next to its PNG and delete the PNG.
          --lossless <glob>  Convert matching paths losslessly. Repeatable.
          --exclude <glob>   Leave matching paths untouched. Repeatable.

        Globs are relative to <root> with '/' separators, and ignore case. '*' and '?' stay within
        one path segment; '**' spans any number of segments, including none.

        Example:
          dotnet run scripts/convert-images.cs -- . --preview ../webp-preview/modules
              --lossless "**/borders/**" --lossless "**/icons/**" --lossless "**/inputs/**"
              --lossless "**/popup/**" --lossless "**/progress/**"
              --exclude ".catalog/**" --exclude "**/.source/**" --exclude ".git/**"
        """;

    public static Options Parse(string[] args)
    {
        string? root = null, preview = null;
        var apply = false;
        var lossless = new List<string>();
        var excludes = new List<string>();

        for (var i = 0; i < args.Length; i++)
        {
            switch (args[i])
            {
                case "--preview": preview = Value(args, ref i); break;
                case "--apply": apply = true; break;
                case "--lossless": lossless.Add(Value(args, ref i)); break;
                case "--exclude": excludes.Add(Value(args, ref i)); break;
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
            throw new ArgumentException("Missing <root>.");
        }
        if ((preview is null) == !apply)
        {
            throw new ArgumentException("Give exactly one of --preview <dir> or --apply.");
        }
        return new Options(root, preview, lossless, excludes);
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
