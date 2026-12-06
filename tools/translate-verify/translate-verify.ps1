<#
.SYNOPSIS
    Translates and round-trip-verifies a scenario's restext, or the app's resx, into another language.

.DESCRIPTION
    Stages, each agent stage one headless `claude -p` call per group of passages (or of app strings):
        terms     (scenario only, once) mine the scenario terms from its existing translation
        forward   translate drafts and missing strings, whole passages at a time
        checks    `Masterwork.ModulePacker checktranslation --fix`: typography, integrity, terms
        back      blind back-translation: the translation, its passage and the reversed term base only
        judge     English vs back-translation vs translation: a verdict and a minimal fix for each string
        revision  fixes re-checked; meaning and term fixes back-translated and judged once more
        write     the locale file with `# origin:` comments, and the report
    Every agent answer is stored under -WorkDir with a hash of its request, so a rerun resumes where
    the last one stopped. See README.md.

.PARAMETER Module
    A scenario directory (en-US.restext, passages/, and any existing <Locale>.restext).
.PARAMETER Resx
    The app's English AppStrings.resx. The translation is AppStrings.<Locale>.resx beside it.
.PARAMETER Locale
    Target locale, such as fr. Needs terms.<Locale>.yaml and style.<Locale>.md beside this script.
.PARAMETER WorkDir
    Stage outputs. Default: .translate-verify/<module or app>/<Locale> at the repo root (gitignored).
.PARAMETER Report
    Default: <Module>/.source/_translate-report.<Locale>.md, or report.md in -WorkDir for the app.
.PARAMETER Drafts
    Earlier translations from another source, revised for strings the locale file lacks:
    { "origin": "unity", "description": "the Unity app's French", "strings": { "<key>": "<text>" } }.
    A revised one gets the origin "<origin>, revised". Default: <Module>/.source/drafts.<Locale>.json when it exists.
.PARAMETER CodeRepoPath
    The Masterwork checkout whose checktranslation runs the checks. Default: the sibling of this repo.
.PARAMETER NoBuild
    Don't build Masterwork.ModulePacker first.
.PARAMETER Agent
    The agent command and any leading arguments. Default: claude.
.PARAMETER Model
    Passed to the agent as --model, for every stage -StageModel doesn't name. Default: the agent's own default.
.PARAMETER StageModel
    A model per stage, keyed terms, forward, back or judge: @{ back = 'sonnet' }. The revision round
    uses its first round's model.
.PARAMETER GroupSize
    The most strings one call sends, context included. Passages are grouped in order up to it, and
    never split: a bigger passage goes alone.
.PARAMETER Parallel
    Agent calls run at once.
.PARAMETER TimeoutMinutes
    How long one agent call may run before it is stopped and retried.
.PARAMETER StopAfter
    terms: stop once the scenario terms are written, to review them. forward: stop after the drafts.
.PARAMETER WaitForReset
    At a usage limit, wait for the reset instead of stopping: sleep until the time the limit message
    gives (30 minutes when it gives none), try one call, and resume when it succeeds. This can hold the
    shell for hours.
.PARAMETER DryRun
    Build every stage's calls without calling an agent, feeding each later stage from the answers
    already in -WorkDir, matched by key whatever their hash. Prints each stage's call count, prompt
    sizes and the keys it asks for, and writes them to dry-run.json in -WorkDir. The checks still
    run; the locale file, the scenario terms and the report are not written.

.EXAMPLE
    ./tools/translate-verify/translate-verify.ps1 -Module a-time-of-war -Locale fr -StopAfter terms
    Mines A Time of War's scenario terms into a-time-of-war/.source/terms.fr.yaml for review.

.EXAMPLE
    ./tools/translate-verify/translate-verify.ps1 -Module a-time-of-war -Locale fr
    The whole pass. Run it again after an interruption to resume.

.EXAMPLE
    ./tools/translate-verify/translate-verify.ps1 -Resx ../Masterwork/src/Masterwork.App.Shared/Resources/AppStrings.resx -Locale fr
    Verifies AppStrings.fr.resx and adds its missing strings.
#>
#Requires -Version 7.2
[CmdletBinding(DefaultParameterSetName = 'Module')]
param(
    [Parameter(Mandatory, ParameterSetName = 'Module')][string]$Module,
    [Parameter(Mandatory, ParameterSetName = 'Resx')][string]$Resx,
    [Parameter(Mandatory)][string]$Locale,
    [string]$WorkDir,
    [string]$Report,
    [string]$Drafts,
    [string]$CodeRepoPath = (Join-Path $PSScriptRoot '..' '..' '..' 'Masterwork'),
    [switch]$NoBuild,
    [string[]]$Agent = @('claude'),
    [string]$Model,
    [int]$Parallel = 4,
    [int]$TimeoutMinutes = 20,
    [ValidateSet('terms', 'forward', 'all')][string]$StopAfter = 'all',
    [switch]$WaitForReset,
    [switch]$DryRun,
    [hashtable]$StageModel = @{},
    [ValidateRange(1, [int]::MaxValue)][int]$GroupSize = 40,
    # For the tests: how to wait, given a [TimeSpan], and the current [DateTimeOffset].
    [Parameter(DontShow)][scriptblock]$Sleep,
    [Parameter(DontShow)][scriptblock]$Clock
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 3.0
$Utf8 = [Text.UTF8Encoding]::new($false)
Import-Module (Join-Path $PSScriptRoot 'TranslateVerify.psm1') -Force

$prompts = Join-Path $PSScriptRoot 'prompts'
$sharedTerms = Join-Path $PSScriptRoot "terms.$Locale.yaml"
$styleFile = Join-Path $PSScriptRoot "style.$Locale.md"
foreach ($f in $sharedTerms, $styleFile) { if (-not (Test-Path $f)) { throw "No $(Split-Path -Leaf $f) for $Locale beside this script." } }
$language = [Globalization.CultureInfo]::GetCultureInfo($Locale).EnglishName
foreach ($k in $StageModel.Keys) {
    if ($k -notin 'terms', 'forward', 'back', 'judge') { throw "-StageModel: no stage '$k'. The stages are terms, forward, back and judge." }
}

# --- Scope -------------------------------------------------------------------------------------
$draftSet = @{ Origin = $null; Description = ''; Strings = @{} }
if ($PSCmdlet.ParameterSetName -eq 'Module') {
    $Module = (Resolve-Path $Module).Path
    $name = Split-Path -Leaf $Module
    $scenarioTerms = Join-Path $Module ".source/terms.$Locale.yaml"
    if (-not $Drafts -and (Test-Path (Join-Path $Module ".source/drafts.$Locale.json"))) { $Drafts = Join-Path $Module ".source/drafts.$Locale.json" }
    if ($Drafts) {
        $d = Get-Content $Drafts -Raw -Encoding utf8 | ConvertFrom-Json -AsHashtable
        if (-not ($d['origin'] -and $d['strings'] -is [hashtable])) { throw "${Drafts}: needs an 'origin' and a 'strings' object of key -> text." }
        $draftSet = @{ Origin = $d.origin; Description = "$($d['description'])"; Strings = $d.strings }
    }
    if (-not (Test-Path (Join-Path $Module "$Locale.restext"))) { Write-Warning "No $Locale.restext in $Module; every string is translated from scratch." }
    $scope = Get-ModuleScope $Module $Locale $draftSet.Strings
    $title = $name
    $manifest = Join-Path $Module 'manifest.yaml'
    $manifestTitle = if (Test-Path $manifest) { Get-ManifestTitle ([IO.File]::ReadAllText($manifest)) }
    if ($manifestTitle) {
        $title = $manifestTitle
        if ($title -match '^restext://(.+)$') { $title = (Read-Restext (Join-Path $Module 'en-US.restext')).Values[$Matches[1]] ?? $name }
    }
    if (-not $Report) { $Report = Join-Path $Module ".source/_translate-report.$Locale.md" }
}
else {
    $Resx = (Resolve-Path $Resx).Path
    $localeResx = $Resx -replace '\.resx$', ".$Locale.resx"
    $name = 'app'
    $title = 'the app interface'
    $scenarioTerms = $null
    $scope = Get-ResxScope $Resx $localeResx
}
if (-not $WorkDir) { $WorkDir = Join-Path $PSScriptRoot "../../.translate-verify/$name/$Locale" }
New-Item -ItemType Directory -Force $WorkDir | Out-Null
$WorkDir = (Resolve-Path $WorkDir).Path
if (-not $Report) { $Report = Join-Path $WorkDir 'report.md' }
# .NET resolves a relative path against the process folder, not the current location.
$Report = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Report)

$strings = $scope.Records
$units = $scope.Units
Write-Host "$title ($Locale): $($strings.Count) strings in $($units.Count) units; $(@($strings.Values | Where-Object Bucket -eq 'draft').Count) drafts, $(@($strings.Values | Where-Object Bucket -eq 'gap').Count) missing"

# --- Tools -------------------------------------------------------------------------------------
$agentCmd = $Agent
if (-not $DryRun) {
    $cmd = Get-Command $Agent[0] -ErrorAction SilentlyContinue
    if (-not $cmd) { throw "Agent command '$($Agent[0])' not found. Install Claude Code, or pass -Agent." }
    $agentCmd = if ($cmd.Source -like '*.ps1') { @((Get-Process -Id $PID).Path, '-NoProfile', '-File', $cmd.Source) + @($Agent | Select-Object -Skip 1) }
    else { @($cmd.Source) + @($Agent | Select-Object -Skip 1) }
}
# An empty directory, so the agent loads no project instructions.
$agentCwd = Join-Path ([IO.Path]::GetTempPath()) 'translate-verify-agent'
New-Item -ItemType Directory -Force $agentCwd | Out-Null

$packer = Join-Path (Resolve-Path $CodeRepoPath).Path 'src/Masterwork.ModulePacker'
if (-not (Test-Path $packer)) { throw "No Masterwork.ModulePacker under $CodeRepoPath. Pass -CodeRepoPath." }
if (-not $NoBuild) {
    dotnet build $packer -nologo -v q | Out-Null
    if ($LASTEXITCODE) { throw 'Building Masterwork.ModulePacker failed.' }
}
$checker = @('dotnet', 'run', '--project', $packer, '--no-build', '--')

$agentParams = @{ Agent = $agentCmd; Model = $Model; Parallel = $Parallel; TimeoutMinutes = $TimeoutMinutes; Cwd = $agentCwd; WaitForReset = $WaitForReset }
if ($Sleep) { $agentParams.Sleep = $Sleep }
if ($Clock) { $agentParams.Clock = $Clock }
$allAnswers = [Collections.Generic.List[object]]::new()
$dryStages = [ordered]@{}
$dryCache = @{}
function Invoke-Stage([string]$Label, $Jobs) {
    if (-not @($Jobs).Count) { return @{} }
    Write-Host "Stage: $Label"
    if ($DryRun) {
        $m = Measure-AgentJobs $Jobs
        $dry = Get-DryRunAnswers $Jobs $dryCache
        $dryStages[$Label] = [ordered]@{ calls = $m.Calls; promptBytes = $m.PromptBytes; medianPromptBytes = $m.MedianBytes
            keyCount = $m.Keys.Count; keyDigest = (Get-TextHash ($m.Keys -join "`n")); uncached = $dry.Uncached.Count; keys = $m.Keys }
        Write-Host ('  {0:N0} call(s), {1:N0} prompt bytes, median {2:N0}; {3:N0} key(s), {4:N0} without a stored answer' -f $m.Calls, $m.PromptBytes, $m.MedianBytes, $m.Keys.Count, $dry.Uncached.Count)
        return $dry.Answers
    }
    $answers = Invoke-AgentJobs -Jobs $Jobs @agentParams
    foreach ($a in $answers.Values) { $allAnswers.Add($a) }
    $answers
}
# The dry run's totals, printed and written to dry-run.json in the work directory.
function Complete-DryRun {
    $path = Join-Path $WorkDir 'dry-run.json'
    [IO.File]::WriteAllText($path, ([ordered]@{ title = $title; locale = $Locale; stages = $dryStages } | ConvertTo-Json -Depth 5), $Utf8)
    Write-Host 'Dry run: no agent was called and nothing was written but the checks and this summary.'
    Write-Host '| Stage | Calls | Prompt bytes | Median | Keys | Key digest |'
    Write-Host '|---|---:|---:|---:|---:|---|'
    foreach ($s in $dryStages.Keys) {
        $d = $dryStages[$s]
        Write-Host ('| {0} | {1:N0} | {2:N0} | {3:N0} | {4:N0} | {5} |' -f $s, $d.calls, $d.promptBytes, $d.medianPromptBytes, $d.keyCount, $d.keyDigest)
    }
    Write-Host "Keys per stage: $path"
}
function New-AgentJob([string]$Stage, [string]$Template, [string]$Id, [string]$Name, [hashtable]$Values, $Expected, [string]$Dir = $Stage, [string]$Salt) {
    $modelStage = if ($Stage -eq 'mine-terms') { 'terms' } else { $Stage }
    @{ Stage = $Stage; Name = $Name; Prompt = (Format-Prompt (Join-Path $prompts $Template) $Values)
        System = "You are one stage of a translation pipeline for a board game companion app. Follow the instructions in the message and answer only through the structured output."
        Schema = (Get-Schema $(if ($Stage -eq 'mine-terms') { 'mine' } else { $Stage }))
        OutFile = (Join-Path $WorkDir "$Dir/$Id.json"); ExpectedKeys = $Expected
        Model = "$($StageModel[$modelStage])"; Salt = $Salt }
}

# A unit's share of one stage's work: the heading, the items it sends and the keys it asks for.
function New-UnitWork($Unit, $Items, [string[]]$Todo) { @{ Unit = $Unit; Subject = (Get-Subject $Unit); Items = @($Items); Todo = $Todo } }

# One job per group of units, filled in passage order up to -GroupSize items. Each call gets the
# terms its strings use: by their English (source) or, for the back-translator, their translation (target).
function New-GroupJobs([string]$Stage, [string]$Template, $Works, [hashtable]$Values, [ValidateSet('source', 'target')][string]$TermField, [string]$Dir = $Stage) {
    foreach ($group in (Group-UnitWork $Works $GroupSize)) {
        $v = $Values.Clone()
        $v.PASSAGES = Format-PromptPassages $group
        if ($TermField -eq 'source') {
            $v.TERMS = Format-TermTable @(Select-Terms $layers @($group | ForEach-Object { $_.Items } | ForEach-Object { $_.en }) 'source' $scope.Kind) $language
        }
        else {
            $v.REVERSED_TERMS = Format-TermTable @(Select-Terms $layers @($group | ForEach-Object { $_.Items } | ForEach-Object { $_.translation }) 'target' $scope.Kind) $language -Reversed
        }
        $id = $group[0].Unit.Id
        $name = if ($group.Count -gt 1) { "$id (+$($group.Count - 1))" } else { $id }
        New-AgentJob $Stage $Template $id $name $v @($group | ForEach-Object { $_.Todo }) $Dir "group size: $GroupSize"
    }
}

# --- Term base ---------------------------------------------------------------------------------
$layers = @(@{ Title = 'Shared terms'; Base = (Read-TermBase $sharedTerms); Path = (Resolve-Path $sharedTerms).Path })
if ($scenarioTerms -and -not (Test-Path $scenarioTerms)) {
    # Pairs a person translated: official, or an existing translation with no origin comments.
    $pairs = @($strings.Values | Where-Object { $_.Bucket -eq 'verify' -and $_.Origin -in 'official', $null } | ForEach-Object { [ordered]@{ key = $_.Key; en = $_.En; translation = $_.Input } })
    $n = 0
    $jobs = foreach ($chunk in @(Split-Chunks $pairs 150)) {
        $id = 'chunk-{0:d3}' -f (++$n)
        New-AgentJob 'mine-terms' 'mine-terms.md' $id $id @{
            TITLE = $title; LANGUAGE = $language; LOCALE = $Locale; TERMS = (Format-TermTable $layers $language); STRINGS = (ConvertTo-PromptJson $chunk) } $null 'terms'
    }
    $mined = Invoke-Stage 'terms' $jobs
    if ($DryRun) { Write-Host "  No scenario terms in a dry run: the later stages go without them." }
    else {
        $terms = @(Merge-MinedTerms @($mined.Values | ForEach-Object { $_.items }) $layers[0].Base)
        New-Item -ItemType Directory -Force (Split-Path $scenarioTerms) | Out-Null
        [IO.File]::WriteAllText($scenarioTerms, (Format-MinedTermBase $terms $title $Locale), $Utf8)
        Write-Host "Wrote $($terms.Count) scenario terms to $scenarioTerms. Review them before the forward stage."
    }
}
if ($StopAfter -eq 'terms') { if ($DryRun) { Complete-DryRun }; return }
if ($scenarioTerms -and (Test-Path $scenarioTerms)) {
    $layers += @{ Title = "Scenario terms ($title)"; Base = (Read-TermBase $scenarioTerms); Path = (Resolve-Path $scenarioTerms).Path }
}
$termPaths = @($layers | ForEach-Object Path)
$common = @{ LANGUAGE = $language; LOCALE = $Locale; STYLE = [IO.File]::ReadAllText($styleFile); FORBIDDEN = (Format-Forbidden $layers)
    DRAFT_SOURCE = $(if ($draftSet.Description) { " ($($draftSet.Description))" } else { '' }) }
function Get-Subject($Unit) {
    if ($scope.Kind -eq 'resx') { "the $($Unit.Name) of the app's own interface" } else { "the passage ``$($Unit.Name)`` of the scenario *$title*" }
}
function Get-Status($Rec) {
    switch ($Rec.Bucket) { 'draft' { 'draft' } 'gap' { 'missing' } default { $Rec.Origin ?? 'existing' } }
}
function Merge-Values([hashtable]$Values) { $v = $common.Clone(); foreach ($k in $Values.Keys) { $v[$k] = $Values[$k] }; $v }

foreach ($rec in $strings.Values) {
    foreach ($f in 'Forward', 'ForwardNote', 'Cand1', 'Checks1', 'Back1', 'BackNote1', 'Judge1', 'Fix', 'Cand2', 'Checks2', 'Back2', 'BackNote2', 'Judge2', 'Status', 'Problem', 'Final', 'Written', 'FinalOrigin') { $rec[$f] = $null }
    $rec.KeptInput = $false
}

# --- Forward -----------------------------------------------------------------------------------
$works = foreach ($unit in $units) {
    $todo = @($unit.Keys | Where-Object { $strings[$_].Bucket -in 'draft', 'gap' })
    if (-not $todo) { continue }
    $items = foreach ($k in $unit.Context) {
        $rec = $strings[$k]
        $i = [ordered]@{ key = $k; status = (Get-Status $rec); en = $rec.En; translation = $rec.Input; translate = ($k -cin $todo) }
        if ($i.translate -and $rec.PriorDraft) { $i.priorDraft = $rec.PriorDraft }
        if ($i.translate -and $rec.Passages.Count -gt 1) { $i.alsoUsedIn = @($rec.Passages | Select-Object -Skip 1) }
        $i
    }
    New-UnitWork $unit $items $todo
}
$answers = Invoke-Stage 'forward' @(New-GroupJobs 'forward' 'forward.md' @($works) (Merge-Values @{}) 'source')
foreach ($a in $answers.Values) { foreach ($i in $a.items) { $strings[$i.key].Forward = $i.translation; $strings[$i.key].ForwardNote = $i.note } }
if ($StopAfter -eq 'forward') { if ($DryRun) { Complete-DryRun }; return }

# --- Checks ------------------------------------------------------------------------------------
# Checks every record's $Field and returns key -> result; a string the checker didn't report fails.
function Invoke-CheckRound([string]$Name, $Recs, [string]$Field) {
    $pairs = @($Recs | ForEach-Object { @{ Key = $_.Key; En = $_.En; Text = $_[$Field] } })
    Write-Host "Stage: checks ($Name)"
    $checks = Invoke-Checks -Name $Name -Kind $scope.Kind -Locale $Locale -Pairs $pairs -TermBases $termPaths -WorkDir $WorkDir -Checker $checker
    foreach ($p in $pairs) {
        if (-not $checks.ContainsKey($p.Key)) { $checks[$p.Key] = @{ Text = $p.Text; Fixed = $false; Fixes = @(); Failures = @('missing: no candidate'); Flags = @() } }
    }
    $checks
}
foreach ($rec in $strings.Values) { $rec.Cand1 = if ($rec.Bucket -eq 'verify') { $rec.Input } else { $rec.Forward } }
$checks = Invoke-CheckRound 'first' @($strings.Values) 'Cand1'
foreach ($rec in $strings.Values) { $rec.Checks1 = $checks[$rec.Key]; $rec.Cand1 = $rec.Checks1.Text }

# --- Back-translation and judge ----------------------------------------------------------------
function Get-BackJobs([int]$Round, [string[]]$Keys) {
    $works = foreach ($unit in $units) {
        $todo = @($unit.Keys | Where-Object { $_ -cin $Keys -and $null -ne ($strings[$_].Cand2 ?? $strings[$_].Cand1) })
        if (-not $todo) { continue }
        $items = foreach ($k in $unit.Context) {
            $text = $strings[$k].Cand2 ?? $strings[$k].Cand1
            if ($null -ne $text) { [ordered]@{ key = $k; translation = $text; translate = ($k -cin $todo) } }
        }
        New-UnitWork $unit $items $todo
    }
    # Blind: only the language and the round, none of the English-side inputs.
    $values = @{ LANGUAGE = $language; ROUND = "<!-- round: $Round -->" }
    New-GroupJobs 'back' 'backtranslate.md' @($works) $values 'target' $(if ($Round -eq 2) { 'back2' } else { 'back' })
}
function Get-JudgeJobs([int]$Round, [string[]]$Keys) {
    $works = foreach ($unit in $units) {
        $todo = @($unit.Keys | Where-Object { $_ -cin $Keys })
        if (-not $todo) { continue }
        $items = foreach ($k in $unit.Context) {
            $rec = $strings[$k]
            if ($k -cnotin $todo) { [ordered]@{ key = $k; en = $rec.En; translation = ($rec.Cand2 ?? $rec.Cand1); translate = $false }; continue }
            $checksN = if ($Round -eq 2) { $rec.Checks2 } else { $rec.Checks1 }
            $i = [ordered]@{ key = $k; status = (Get-Status $rec); en = $rec.En; translation = $(if ($Round -eq 2) { $rec.Cand2 } else { $rec.Cand1 })
                backTranslation = $(if ($Round -eq 2) { $rec.Back2 } else { $rec.Back1 }); backTranslatorNote = $(if ($Round -eq 2) { $rec.BackNote2 } else { $rec.BackNote1 })
                checks = [ordered]@{ failures = @($checksN.Failures); flags = @($checksN.Flags) }; translate = $true }
            if ($rec.Bucket -eq 'draft') { $i.draftInput = $rec.Input }
            if ($rec.PriorDraft) { $i.priorDraft = $rec.PriorDraft }
            if ($rec.ForwardNote) { $i.translatorNote = $rec.ForwardNote }
            if ($Round -eq 2) { $i.previousAttempt = $rec.Cand1; $i.previousVerdict = "$($rec.Judge1.verdict): $($rec.Judge1.reason)" }
            $i
        }
        New-UnitWork $unit $items $todo
    }
    $values = Merge-Values @{ ROUND = "<!-- round: $Round -->" }
    New-GroupJobs 'judge' 'judge.md' @($works) $values 'source' $(if ($Round -eq 2) { 'judge2' } else { 'judge' })
}

$allKeys = @($strings.Keys)
$answers = Invoke-Stage 'back-translation' @(Get-BackJobs 1 $allKeys)
foreach ($a in $answers.Values) { foreach ($i in $a.items) { $strings[$i.key].Back1 = $i.en; $strings[$i.key].BackNote1 = $i.note } }
$answers = Invoke-Stage 'judge' @(Get-JudgeJobs 1 $allKeys)
foreach ($a in $answers.Values) { foreach ($i in $a.items) { $strings[$i.key].Judge1 = $i } }

# --- Revision ----------------------------------------------------------------------------------
foreach ($rec in $strings.Values) {
    $j = $rec.Judge1
    # Only a dry run leaves a string without a verdict: one with no stored answer.
    if ($null -eq $j) { continue }
    if ($j.verdict -eq 'pass') {
        if ($rec.Checks1.Failures.Count) { $rec.Status = 'unresolved'; $rec.Problem = 'The judge passed a string that fails the hard checks.' }
        else { $rec.Status = 'pass' }
    }
    elseif (-not "$($j.fix)".Trim()) { $rec.Status = 'unresolved'; $rec.Problem = 'The judge gave no fix.' }
    else { $rec.Fix = $j.fix }
}
$revised = @($strings.Values | Where-Object { $null -ne $_.Fix })
if ($revised) {
    $checks = Invoke-CheckRound 'revision' $revised 'Fix'
    foreach ($rec in $revised) { $rec.Checks2 = $checks[$rec.Key]; $rec.Cand2 = $rec.Checks2.Text }
    foreach ($rec in $revised | Where-Object { $_.Judge1.verdict -in 'fail: typo', 'fail: integrity' }) {
        if ($rec.Checks2.Failures.Count) { $rec.Status = 'unresolved'; $rec.Problem = 'The fix fails the hard checks.' } else { $rec.Status = 'revised' }
    }
    $again = @($revised | Where-Object { $_.Judge1.verdict -in 'fail: meaning', 'fail: term' } | ForEach-Object Key)
    if ($again) {
        $answers = Invoke-Stage 'back-translation (revision)' @(Get-BackJobs 2 $again)
        foreach ($a in $answers.Values) { foreach ($i in $a.items) { $strings[$i.key].Back2 = $i.en; $strings[$i.key].BackNote2 = $i.note } }
        $answers = Invoke-Stage 'judge (revision)' @(Get-JudgeJobs 2 $again)
        foreach ($a in $answers.Values) { foreach ($i in $a.items) { $strings[$i.key].Judge2 = $i } }
        foreach ($k in $again) {
            $rec = $strings[$k]
            if ($null -ne $rec.Judge2 -and $rec.Judge2.verdict -eq 'pass' -and -not $rec.Checks2.Failures.Count) { $rec.Status = 'revised' }
            else { $rec.Status = 'unresolved'; $rec.Problem = if ($rec.Checks2.Failures.Count) { 'The fix fails the hard checks.' } else { 'The revision failed the judge again.' } }
        }
    }
}
if ($DryRun) { Complete-DryRun; return }

# --- Final strings and origins -----------------------------------------------------------------
foreach ($rec in $strings.Values) {
    $rec.Final = switch ($rec.Status) {
        'pass' { $rec.Cand1 }
        'revised' { $rec.Cand2 }
        default {
            # Unresolved: the latest attempt that passes the hard checks.
            if ($null -ne $rec.Cand2 -and -not $rec.Checks2.Failures.Count) { $rec.Cand2 }
            elseif ($null -ne $rec.Cand1 -and -not $rec.Checks1.Failures.Count) { $rec.Cand1 }
            else { $null }
        }
    }
    if ($null -eq $rec.Final) {
        # No clean attempt: keep the input. Verified text keeps its typography normalization, which is mechanical.
        $rec.KeptInput = $true
        $rec.Written = if ($rec.Bucket -eq 'verify') { $rec.Cand1 } else { $rec.Input }
        $rec.FinalOrigin = $rec.Origin
        continue
    }
    $rec.Written = $rec.Final
    $rec.FinalOrigin = switch ($rec.Bucket) {
        'draft' { 'official, revised' }
        'gap' { if ($rec.PriorDraft) { "$($draftSet.Origin), revised" } else { 'agent' } }
        default { if ($rec.Origin -eq 'official' -and $rec.Final -cne $rec.Cand1) { 'official, revised' } else { $rec.Origin } }
    }
}

# --- Write -------------------------------------------------------------------------------------
if ($scope.Kind -eq 'restext') {
    $main = New-KeyMap; $over = New-KeyMap
    foreach ($k in $scope.Preserved.Keys) {
        $p = $scope.Preserved[$k]
        $target = if ($p.File -eq 'overrides') { $over } else { $main }
        $target[$k] = $p
    }
    foreach ($rec in $strings.Values) {
        if ($null -eq $rec.Written) { continue }
        $target = if ($rec.File -eq 'overrides') { $over } else { $main }
        $target[$rec.Key] = @{ Value = $rec.Written; Origin = $rec.FinalOrigin }
    }
    $header = @("# Masterwork locale file — $Locale", '# Format: Key=Value  (one string per line)',
        '# Each key''s "# origin:" says where its string came from (docs/mws-format-latest.md in Masterwork);',
        '# draft marks text still awaiting revision. Verified by tools/translate-verify.')
    [IO.File]::WriteAllText((Join-Path $Module "$Locale.restext"), (Format-Restext $scope.MainLayout $main $header), $Utf8)
    if ($over.Count -or $scope.HasOverrides) {
        [IO.File]::WriteAllText((Join-Path $Module "$Locale.overrides.restext"), (Format-Restext $scope.OverridesLayout $over $header), $Utf8)
    }
}
else {
    $values = New-KeyMap
    foreach ($rec in $strings.Values) { if ($null -ne $rec.Written -and $rec.Written -cne $rec.Input) { $values[$rec.Key] = $rec.Written } }
    if (Test-Path $localeResx) {
        $bytes = [IO.File]::ReadAllBytes($localeResx)
        $bom = $bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
        $text = Update-ResxText ([IO.File]::ReadAllText($localeResx)) $values
        [IO.File]::WriteAllText($localeResx, $text, [Text.UTF8Encoding]::new($bom))
    }
    else { [IO.File]::WriteAllText($localeResx, (Format-ResxFile $values), $Utf8) }
}

$cost = ($allAnswers | ForEach-Object { [double]($_.cost ?? 0) } | Measure-Object -Sum).Sum
New-Item -ItemType Directory -Force (Split-Path $Report) | Out-Null
[IO.File]::WriteAllText($Report, (Format-Report -Records @($strings.Values) -Title $title -Locale $Locale -Calls $allAnswers.Count -Cost $cost -Kind $scope.Kind), $Utf8)

$statusCounts = $strings.Values | Group-Object Status | ForEach-Object { "$($_.Count) $($_.Name)" }
Write-Host "Done: $($statusCounts -join ', '). Report: $Report"
