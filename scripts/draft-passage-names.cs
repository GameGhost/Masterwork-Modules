#:package YamlDotNet@18.1.0
#:property PublishAot=false

// Drafts a scenario's passage IDs, <Part>_<Path>_<Round>_<Name>, as a rename map to finish by hand.
// The pattern is in my-fathers-work-template/README.md, "Naming passages".
//
// The part, path and round come from walking the module from its entry passage. A hub is a passage
// with a hub_early, hub_middle or hub_late layout, and the end of its round sets _ProgressRound to 1-9,
// which gives its generation and round. Any other passage takes those of the hubs it's reached
// from without passing another hub. Every branch counts as possible except one that `round` rules
// out, so a passage can look more shared than it is.
//
// The name segment is only the old ID, tidied. Naming it, and numbering chains, is a person's job.

using System.Text;
using System.Text.RegularExpressions;
using YamlDotNet.RepresentationModel;

const string Usage = """
    Usage: dotnet run scripts/draft-passage-names.cs -- <module-directory> [--out <map.yaml>]

    Writes a draft `passages:` rename map to standard output, or to --out. Entries to decide by hand
    have a CHECK comment that says why. Passages that already have their name are left out.
    """;

if (args.Contains("--help") || args.Contains("-h")) { Console.WriteLine(Usage); return 0; }
var outAt = Array.IndexOf(args, "--out");
var positional = args.Where((_, i) => outAt < 0 || (i != outAt && i != outAt + 1)).ToArray();
if (positional.Length != 1 || positional[0].StartsWith('-') || outAt == args.Length - 1)
{
    Console.Error.WriteLine(Usage);
    return 2;
}
var moduleDir = Path.GetFullPath(positional[0]);
var passagesDir = Path.Combine(moduleDir, "passages");
var manifestPath = Path.Combine(moduleDir, "manifest.yaml");
if (!Directory.Exists(passagesDir) || !File.Exists(manifestPath))
{
    Console.Error.WriteLine($"Not a module directory: {moduleDir}");
    return 2;
}

// --- Load -----------------------------------------------------------------------------------------
var passages = new Dictionary<string, Passage>(StringComparer.Ordinal);
foreach (var file in Directory.EnumerateFiles(passagesDir, "*.mws.yaml").Order(StringComparer.Ordinal))
{
    var root = LoadYaml(file);
    var id = Text(root, "passage_id") ?? throw new InvalidDataException($"{file}: no passage_id");
    var tags = Child(root, "tags") is YamlSequenceNode list ? list.OfType<YamlScalarNode>().Select(t => t.Value) : [];
    passages.Add(id, new Passage(id, Text(root, "layout"), tags.Contains("template"), root));
}
var entry = Text(LoadYaml(manifestPath), "entry");
if (entry is null || !passages.ContainsKey(entry))
{
    Console.Error.WriteLine($"{manifestPath}: entry '{entry}' is not a passage.");
    return 2;
}

// variable -> the passages some assignment stores in it, for targets such as ${Ending_Start_next}.
var stored = new Dictionary<string, HashSet<string>>(StringComparer.Ordinal);
foreach (var passage in passages.Values)
    foreach (var node in Descendants(passage.Root).Where(n => Text(n, "type") is "assign" or "let"))
        if (Text(node, "var") is { } variable && Text(node, "expr") is { } expression)
            foreach (var id in PassagesNamedIn(expression))
                (stored.TryGetValue(variable, out var ids) ? ids : stored[variable] = []).Add(id);

// --- Hubs -----------------------------------------------------------------------------------------
var hubIds = passages.Values.Where(p => p.Layout is "hub_early" or "hub_middle" or "hub_late").Select(p => p.Id).ToHashSet(StringComparer.Ordinal);
var hubs = new Dictionary<string, Hub>(StringComparer.Ordinal);
var notes = new SortedDictionary<string, List<string>>(StringComparer.Ordinal);
foreach (var passage in hubIds.Select(id => passages[id]))
{
    var inLayout = passage.Layout switch { "hub_early" => 1, "hub_middle" => 2, _ => 3 };
    var clocks = AssignedNumbers(passage, "round").Distinct().ToList();
    int? clock = clocks.Count == 1 ? clocks[0] : null;
    var steps = ProgressSteps(passage);
    if (steps.Count == 0) // some hubs end their round in a passage of its own; a later round's step is always higher
        steps = Region(passage.Id, clock).Passages.SelectMany(id => ProgressSteps(passages[id])).Where(s => (s - 1) % 3 + 1 == inLayout).Order().Take(1).ToList();
    if (steps.Count != 1)
    {
        Note(passage.Id, $"a hub whose end of round sets _ProgressRound to {(steps.Count == 0 ? "nothing" : string.Join(" and ", steps))}, so it couldn't be placed");
        continue;
    }
    var (generation, round) = ((steps[0] - 1) / 3 + 1, (steps[0] - 1) % 3 + 1);
    if (round != inLayout) Note(passage.Id, $"its layout is {passage.Layout}, but its progress step is {steps[0]}");
    hubs.Add(passage.Id, new Hub(passage.Id, generation, round, clock));
}
if (hubs.Count == 0)
{
    Console.Error.WriteLine("No hub found: no passage has a hub layout and sets _ProgressRound.");
    return 1;
}

// --- Walk -----------------------------------------------------------------------------------------
// From the entry, from each hub reached and from the ending: what is reached before the next hub.
var reached = new Dictionary<string, HashSet<string>>(StringComparer.Ordinal);  // start -> passages
var nextHubs = new Dictionary<string, HashSet<string>>(StringComparer.Ordinal); // start -> hubs
var queue = new Queue<string>([entry]);
while (queue.TryDequeue(out var start))
{
    if (reached.ContainsKey(start)) continue;
    (reached[start], nextHubs[start]) = Region(start, hubs.GetValueOrDefault(start)?.Clock);
    foreach (var hub in nextHubs[start]) queue.Enqueue(hub);
    if (reached[start].Contains(EndingStart)) queue.Enqueue(EndingStart);
}

// A hub's path is that of the first-round hubs of its generation that lead to it.
var paths = hubs.Keys.ToDictionary(id => id, _ => new SortedSet<string>(StringComparer.Ordinal), StringComparer.Ordinal);
foreach (var first in hubs.Values.Where(h => h.Round == 1 && reached.ContainsKey(h.Id)))
{
    var pending = new Stack<string>([first.Id]);
    while (pending.TryPop(out var id))
    {
        if (!paths[id].Add(PathName(first.Id))) continue;
        foreach (var next in nextHubs[id].Where(n => hubs[n].Generation == first.Generation && hubs[n].Round > hubs[id].Round))
            pending.Push(next);
    }
}

// --- Place ----------------------------------------------------------------------------------------
var drafts = new List<Draft>();
foreach (var passage in passages.Values.Where(p => !p.IsTemplate))
{
    var id = passage.Id;
    if (id is EndingStart or "Intro_Preparations" || Regex.IsMatch(id, "^(Gen[123]|Intro|Ending|Shared)_[A-Za-z0-9_]+$")) continue;

    var places = new HashSet<Place>();
    if (hubs.TryGetValue(id, out var self))
    {
        if (reached.ContainsKey(id)) foreach (var path in paths[id]) places.Add(new($"Gen{self.Generation}", path, self.Round));
        if (paths[id].Count > 1) Note(id, $"a hub on several paths: {string.Join(", ", paths[id])}");
    }
    else
    {
        foreach (var (start, region) in reached)
            if (region.Contains(id)) places.UnionWith(PlacesFrom(start, id));
    }
    if (places.Count == 0) Note(id, "never reached from the start");
    drafts.Add(new Draft(id, Compose(id, places, self is not null)));
}
foreach (var clash in drafts.GroupBy(d => d.Name, StringComparer.OrdinalIgnoreCase).Where(g => g.Count() > 1))
    foreach (var draft in clash) Note(draft.Id, $"the same draft as {string.Join(", ", clash.Where(d => d != draft).Select(d => d.Id))}");

// --- Write ----------------------------------------------------------------------------------------
var output = new StringBuilder();
output.Append($"""
    # Draft by scripts/draft-passage-names.cs: {drafts.Count} passages, {drafts.Count(d => notes.ContainsKey(d.Id))} marked CHECK.
    # Write each name segment, number the chains and settle every CHECK before applying.
    passages:

    """.ReplaceLineEndings("\n"));
string? group = null;
foreach (var (heading, draft) in drafts.Select(d => (Heading: string.Join('_', d.Name.Split('_').TakeWhile(IsPlaceSegment(d.Name))), Draft: d))
             .OrderBy(e => PartOrder(e.Heading)).ThenBy(e => e.Heading, StringComparer.Ordinal).ThenBy(e => e.Draft.Name, StringComparer.Ordinal))
{
    if (heading != group) { output.Append($"\n  # {heading}\n"); group = heading; }
    var key = Regex.IsMatch(draft.Id, "^[A-Za-z_][A-Za-z0-9_-]*$") ? draft.Id : $"'{draft.Id.Replace("'", "''")}'";
    output.Append($"  {key}: {draft.Name}");
    if (notes.TryGetValue(draft.Id, out var reasons)) output.Append($"  # CHECK: {string.Join("; ", reasons)}");
    output.Append('\n');
}
if (outAt < 0) Console.Write(output);
else File.WriteAllText(args[outAt + 1], output.ToString());
return 0;

// --- Placing --------------------------------------------------------------------------------------
IEnumerable<Place> PlacesFrom(string start, string id)
{
    if (start == EndingStart) return [new("Ending", null, null)];
    if (start == entry) return [new("Intro", null, null)];
    var hub = hubs[start];
    var here = paths[start].Select(p => new Place($"Gen{hub.Generation}", p, hub.Round)).ToList();
    if (hub.Round != 3) return here;

    // After a generation's last hub: either still that round, or already the next generation's intro.
    var (region, ahead) = Region(id, hub.Clock);
    var next = ahead.Where(h => hubs[h].Generation == hub.Generation + 1 && hubs[h].Round == 1).ToList();
    if (next.Count == 0 || ahead.Contains(start)) return here;
    var intro = next.SelectMany(h => paths[h]).Distinct().Select(p => new Place($"Gen{hub.Generation + 1}", p, 1)).ToList();
    if (passages[id].Layout == "introduction" || IntroducedBefore(start, id)) return intro;
    Note(id, $"between generations {hub.Generation} and {hub.Generation + 1}: the end of one, or the intro to the other?");
    return region.Any(p => passages[p].Layout == "introduction") || intro.Count > 1 ? here : intro;
}

// Whether every way from the hub to the passage goes through an introduction.
bool IntroducedBefore(string start, string id) =>
    !Region(start, hubs[start].Clock, stopAt: p => passages[p].Layout == "introduction").Passages.Contains(id);

string Compose(string id, HashSet<Place> places, bool isHub)
{
    var name = isHub ? "Hub" : Tidy(id);
    if (places.Count == 0) return $"Unplaced_{Tidy(id)}";
    var parts = places.Select(p => p.Part).Distinct().ToList();
    if (parts.Count > 1) return $"Shared_{name}";
    if (parts[0] is "Intro" or "Ending") return $"{parts[0]}_{name}";
    var on = places.Select(p => p.Path).Distinct().ToList();
    var rounds = places.Select(p => p.Round).Distinct().ToList();
    return $"{parts[0]}_{(on.Count == 1 ? on[0] : "Shared")}_{(rounds.Count == 1 ? $"R{rounds[0]}_" : "")}{name}";
}

void Note(string id, string note)
{
    if (!notes.TryGetValue(id, out var list)) notes[id] = list = [];
    if (!list.Contains(note)) list.Add(note);
}

static int PartOrder(string heading) => Array.IndexOf(["Intro", "Gen1", "Gen2", "Gen3", "Ending", "Shared", "Unplaced"], heading.Split('_')[0]);

// The leading segments that say where a passage is, for the map's headings.
static Func<string, int, bool> IsPlaceSegment(string name) =>
    (segment, i) => i == 0 || (name.StartsWith("Gen") && (i == 1 || (i == 2 && Regex.IsMatch(segment, "^R[123]$"))));

static string PathName(string hub) => Tidy(Regex.Replace(hub, @"\d+$", ""));

// The old ID as one PascalCase segment.
static string Tidy(string id) =>
    string.Concat(Regex.Split(id, "[^A-Za-z0-9]+").Where(w => w.Length > 0).Select(w => char.ToUpperInvariant(w[0]) + w[1..]));

// --- Walking --------------------------------------------------------------------------------------
// The passages reached from one without passing a hub, and the hubs reached. `clock` is the module's
// `round` variable while that part is played, when known.
(HashSet<string> Passages, HashSet<string> Hubs) Region(string start, int? clock, Func<string, bool>? stopAt = null)
{
    var seen = new HashSet<string>(StringComparer.Ordinal);
    var found = new HashSet<string>(StringComparer.Ordinal);
    var pending = new Stack<string>([start]);
    while (pending.TryPop(out var id))
        foreach (var target in Targets(passages[id].Root, clock))
        {
            if (hubs.ContainsKey(target)) found.Add(target);
            else if (stopAt?.Invoke(target) != true && seen.Add(target) && target != EndingStart) pending.Push(target);
        }
    return (seen, found);
}

IEnumerable<string> Targets(YamlNode node, int? clock)
{
    if (node is YamlSequenceNode sequence) return sequence.SelectMany(n => Targets(n, clock));
    if (node is not YamlMappingNode map) return [];
    var on = Text(map, "on");
    return map.Children.SelectMany(child => ((YamlScalarNode)child.Key).Value switch
    {
        "target" when child.Value is YamlScalarNode target => Resolve(target.Value ?? "", clock),
        "then" when RoundTest(Text(map, "if"), clock) == false => [],
        "else" when RoundTest(Text(map, "if"), clock) == true => [],
        "cases" when on == "round" && clock is not null && child.Value is YamlSequenceNode cases =>
            cases.Where(c => !int.TryParse(Text(c, "match"), out var n) || n == clock).SelectMany(c => Targets(c, clock)),
        _ => Targets(child.Value, clock),
    });
}

// The passages a target can name: itself, or those in a ${…} expression and in the variables it reads.
IEnumerable<string> Resolve(string target, int? clock)
{
    if (!target.StartsWith("${")) return passages.ContainsKey(target) ? [target] : [];
    var expression = target[2..^1];
    // round == 7 ? "A" : round == 8 ? "B" : "C", when the round is known
    while (Regex.Match(expression, @"^\s*(round == \d+) \? (""[^""]*"") : (.*)$") is { Success: true } branch
           && RoundTest(branch.Groups[1].Value, clock) is { } holds)
        expression = branch.Groups[holds ? 2 : 3].Value;
    var variables = Regex.Matches(Regex.Replace(expression, @"""[^""]*""", ""), @"[A-Za-z_]\w*").Select(m => m.Value);
    return PassagesNamedIn(expression).Concat(variables.SelectMany(v => stored.GetValueOrDefault(v) ?? []));
}

IEnumerable<string> PassagesNamedIn(string expression) =>
    Regex.Matches(expression, @"""([^""]*)""").Select(m => m.Groups[1].Value).Where(passages.ContainsKey);

static bool? RoundTest(string? condition, int? clock) =>
    clock is not null && condition is not null && Regex.Match(condition, @"^\s*round == (\d+)\s*$") is { Success: true } test
        ? int.Parse(test.Groups[1].Value) == clock
        : null;

static List<int> ProgressSteps(Passage passage) =>
    AssignedNumbers(passage, "_ProgressRound").Where(n => n is >= 1 and <= 9).Distinct().ToList();

static IEnumerable<int> AssignedNumbers(Passage passage, string variable) =>
    Descendants(passage.Root).Where(n => Text(n, "type") == "assign" && Text(n, "var") == variable)
        .Select(n => int.TryParse(Text(n, "expr"), out var value) ? value : -1);

// --- YAML -----------------------------------------------------------------------------------------
static YamlMappingNode LoadYaml(string path)
{
    var stream = new YamlStream();
    using var reader = new StreamReader(path);
    stream.Load(reader);
    return (YamlMappingNode)stream.Documents[0].RootNode;
}

static YamlNode? Child(YamlNode node, string key) =>
    node is YamlMappingNode map && map.Children.TryGetValue(new YamlScalarNode(key), out var value) ? value : null;

static string? Text(YamlNode node, string key) => (Child(node, key) as YamlScalarNode)?.Value;

static IEnumerable<YamlNode> Descendants(YamlNode node) => node switch
{
    YamlSequenceNode sequence => sequence.SelectMany(Descendants),
    YamlMappingNode map => map.Children.Values.SelectMany(Descendants).Prepend(map),
    _ => [],
};

record Passage(string Id, string? Layout, bool IsTemplate, YamlMappingNode Root);
record Hub(string Id, int Generation, int Round, int? Clock);
record Place(string Part, string? Path, int? Round);
record Draft(string Id, string Name);

partial class Program
{
    // The passage that starts a scenario's ending, after the scoring.
    const string EndingStart = "Ending_Start";
}
