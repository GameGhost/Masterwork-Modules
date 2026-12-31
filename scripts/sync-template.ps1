<#
.SYNOPSIS
    Makes the scenarios' copies of the template's setup and scoring passages match the template
    again, or checks that they do.

.DESCRIPTION
    The scenarios hold copies of every passage my-fathers-work-template tags 'template', with the
    text and variables those passages use. They are edited and translated only in the template, then
    synced with this script, in one commit. It makes these parts of each scenario match:

    - Passages: every passage tagged 'template', in passages/. A tagged passage the template no
      longer has is deleted. The restext preview comments are ignored, since their line numbers
      differ per module, and regenerated after a sync.
    - Text: the passages' own keys (Setup_*, FinalScoring_*) with their "# origin:" comments, in
      every locale of the template. A key the template no longer has is deleted.
    - Shared keys the passages and text maps use (Common_Close and the like): added if missing, never overwritten.
      One with a different value has to be settled by hand.
    - Variables: variables/players.yaml and scoring.yaml, as template-players.yaml and
      template-scoring.yaml, types and text maps included. Another declaration of one of their variables is
      removed, so each variable is declared once.

    Intro_Preparations (after setup) and Ending_Start (after the ranking) belong to each scenario.
    Template passages link to them, so their IDs must be the same in every module.

    A sync also fails on what it can't settle: a shared key with a different value, a locale the
    scenario lacks, or an untagged passage with a template passage's ID.

    Exit code: 0 in step, 1 a difference that -Check found or that a sync can't settle.

.PARAMETER Module
    Sync only these scenarios (directory names at the repo root). Defaults to every module but the
    template.

.PARAMETER Check
    Change nothing: list what differs, and fail if anything does. repack.ps1 runs this before it
    packs a scenario.

.PARAMETER CodeRepoPath
    Path to the Masterwork code repo, whose ModulePacker regenerates the previews. Defaults to the
    sibling-repo layout ('..\Masterwork'). Not used by -Check.

.EXAMPLE
    .\scripts\sync-template.ps1
    Syncs every scenario after an edit to the template.

.EXAMPLE
    .\scripts\sync-template.ps1 -Check -Module cost-of-disease
#>
[CmdletBinding()]
param(
    [string[]]$Module,

    [switch]$Check,

    [string]$CodeRepoPath = (Join-Path $PSScriptRoot '..' '..' 'Masterwork')
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$templateName = 'my-fathers-work-template'
$template = Join-Path $repoRoot $templateName
$packerProject = Join-Path $CodeRepoPath 'src' 'Masterwork.ModulePacker'
$variableFiles = [ordered]@{ 'players.yaml' = 'template-players.yaml'; 'scoring.yaml' = 'template-scoring.yaml' }

# The keys that belong to the template's passages. Any other key they or the text maps use is shared.
$ownedKey = '^(Setup|FinalScoring)_'

$utf8 = [Text.UTF8Encoding]::new($false)
function Read-Text([string]$Path) { $utf8.GetString([IO.File]::ReadAllBytes($Path)) }
function Write-Text([string]$Path, [string]$Text) { [IO.File]::WriteAllBytes($Path, $utf8.GetBytes($Text)) }

# A file's text without what may differ between modules: line endings, a BOM and preview comments.
function Get-Comparable([string]$Path) {
    $text = (Read-Text $Path).TrimStart([char]0xFEFF).Replace("`r`n", "`n")
    [regex]::Replace($text, '(?m)^[ \t]*# \.\./[\w.-]+\.restext(:\d+)? \|.*\n', '')
}

function Test-TemplateTag([string]$Text) {
    [regex]::IsMatch($Text, "(?m)^tags:[ \t]*\r?\n(?:[ \t]*-.*\r?\n)*?[ \t]*-[ \t]*['`"]?template['`"]?[ \t]*\r?$")
}

function Get-TemplatePassages([string]$Dir) {
    @(Get-ChildItem (Join-Path $Dir 'passages') -Filter '*.mws.yaml' | Where-Object { Test-TemplateTag (Read-Text $_.FullName) })
}

# key -> its value and the "# origin:" comment above it, in file order. Keys are case-sensitive.
function Get-Strings([string[]]$Lines) {
    $strings = [Collections.Specialized.OrderedDictionary]::new([StringComparer]::Ordinal)
    for ($i = 0; $i -lt $Lines.Count; $i++) {
        if ($Lines[$i] -match '^([A-Za-z0-9_]+)=(.*)$') {
            $strings[$Matches[1]] = @{
                Value = $Matches[2]
                Origin = $i -gt 0 -and $Lines[$i - 1] -like '# origin:*' ? $Lines[$i - 1] : $null
            }
        }
    }
    , $strings
}

function Get-PassageId([string]$Text) { [regex]::Match($Text, "(?m)^passage_id:[ \t]*['`"]?([^'`"\r\n]+)").Groups[1].Value }

# The names under variables:, not those of the types beside it.
function Get-DeclaredVariables([string]$Path) {
    $section = ''
    foreach ($line in (Get-Comparable $Path).Split("`n")) {
        if ($line -match '^(\w+):') { $section = $Matches[1] }
        elseif ($section -ceq 'variables' -and $line -match '^  (\w+):') { $Matches[1] }
    }
}

# $Text without the declarations of $Names under variables:, and which of them it had. Everything
# else keeps its bytes: some of these files have mixed line endings.
function Remove-Declarations([string]$Text, [string[]]$Names) {
    $kept = [Text.StringBuilder]::new()
    $removed = [Collections.Generic.List[string]]::new()
    $section = ''; $removing = $false
    foreach ($match in [regex]::Matches($Text, '[^\n]*\n|[^\n]+$')) {
        $line = $match.Value
        if ($line -match '^(\w+):') { $section = $Matches[1] }
        if ($line -match '^  (\w+):') {
            $removing = $section -ceq 'variables' -and $Matches[1] -cin $Names
            if ($removing) { $removed.Add($Matches[1]) }
        }
        elseif ($line -notmatch '^   +\S') { $removing = $false }
        if (-not $removing) { [void]$kept.Append($line) }
    }
    @{ Text = $kept.ToString(); Removed = $removed }
}

# Syncs one scenario, or with -Check only looks. Returns what differed, and what a sync can't settle.
function Sync-Scenario([string]$Name) {
    $dir = Join-Path $repoRoot $Name
    $differences = [Collections.Generic.List[string]]::new()
    $conflicts = [Collections.Generic.List[string]]::new()

    foreach ($file in $passages) {
        $target = Join-Path $dir 'passages' $file.Name
        if ((Test-Path $target) -and (Get-Comparable $target) -ceq (Get-Comparable $file.FullName)) { continue }
        $differences.Add("passages/$($file.Name): $((Test-Path $target) ? 'differs from the template' : 'missing')")
        if (-not $Check) { Copy-Item -LiteralPath $file.FullName $target }
    }
    foreach ($file in Get-TemplatePassages $dir | Where-Object Name -NotIn $passages.Name) {
        $differences.Add("passages/$($file.Name): tagged 'template', but not in the template")
        if (-not $Check) { Remove-Item -LiteralPath $file.FullName }
    }

    foreach ($file in Get-ChildItem (Join-Path $dir 'passages') -Filter '*.mws.yaml' | Where-Object Name -NotIn $passages.Name) {
        $text = Read-Text $file.FullName
        $id = Get-PassageId $text
        if ($id -cin $passageIds -and -not (Test-TemplateTag $text)) {
            $conflicts.Add("passages/$($file.Name): has the ID of the template's passage $id")
        }
    }

    foreach ($locale in $templateStrings.Keys) {
        $path = Join-Path $dir "$locale.restext"
        if (-not (Test-Path $path)) { $conflicts.Add("$locale.restext: missing"); continue }
        $source = $templateStrings[$locale]
        $text = Read-Text $path
        $newline = $text.Contains("`r`n") ? "`r`n" : "`n"
        $lines = $text.Replace("`r`n", "`n").TrimEnd("`n").Split("`n")
        $current = Get-Strings $lines

        foreach ($key in $source.Keys) {
            $wanted = $source[$key]; $have = $current[$key]
            if ($key -match $ownedKey) {
                if ($null -eq $have) { $differences.Add("$locale.restext: $key is missing") }
                elseif ($have.Value -cne $wanted.Value) { $differences.Add("$locale.restext: $key differs from the template") }
                elseif ($have.Origin -cne $wanted.Origin) { $differences.Add("$locale.restext: the origin of $key differs from the template") }
            }
            elseif ($key -cin $sharedKeys) {
                if ($null -eq $have) { $differences.Add("$locale.restext: $key is missing") }
                elseif ($have.Value -cne $wanted.Value) {
                    $conflicts.Add("$locale.restext: the shared key $key is '$($have.Value)', but '$($wanted.Value)' in the template")
                }
            }
        }
        foreach ($key in $current.Keys | Where-Object { $_ -match $ownedKey -and -not $source.Contains($_) }) {
            $differences.Add("$locale.restext: $key isn't in the template")
        }
        $twice = $lines | Where-Object { $_ -match '^([A-Za-z0-9_]+)=' -and $Matches[1] -match $ownedKey } |
            ForEach-Object { $_.Split('=')[0] } | Group-Object -CaseSensitive | Where-Object Count -GT 1
        foreach ($group in $twice) { $differences.Add("$locale.restext: $($group.Name) is there $($group.Count) times") }
        if ($Check) { continue }

        # Rebuild the file: a template key in its place, once, with the template's origin and value.
        $result = [Collections.Generic.List[string]]::new()
        $written = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
        $end = -1
        foreach ($line in $lines) {
            if ($line -match '^([A-Za-z0-9_]+)=' -and $Matches[1] -match $ownedKey) {
                $key = $line.Split('=')[0]
                if ($result.Count -and $result[-1] -like '# origin:*') { $result.RemoveAt($result.Count - 1) }
                if (-not $source.Contains($key) -or -not $written.Add($key)) { continue }
                if ($source[$key].Origin) { $result.Add($source[$key].Origin) }
                $result.Add("$key=$($source[$key].Value)")
                $end = $result.Count
            }
            else { $result.Add($line) }
        }
        $missing = @($source.Keys | Where-Object {
                ($_ -match $ownedKey -and -not $written.Contains($_)) -or ($_ -cin $sharedKeys -and -not $current.Contains($_)) })
        $added = @($missing | ForEach-Object { if ($source[$_].Origin) { $source[$_].Origin }; "$_=$($source[$_].Value)" })
        $result.InsertRange($end -lt 0 ? $result.Count : $end, [string[]]$added)
        $updated = ($result -join $newline) + $newline
        if ($updated -cne $text) { Write-Text $path $updated }
    }

    foreach ($file in $variableFiles.Keys) {
        $source = Join-Path $template 'variables' $file
        $target = Join-Path $dir 'variables' $variableFiles[$file]
        if ((Test-Path $target) -and (Get-Comparable $target) -ceq (Get-Comparable $source)) { continue }
        $differences.Add("variables/$($variableFiles[$file]): $((Test-Path $target) ? 'differs from the template' : 'missing')")
        if (-not $Check) {
            New-Item -ItemType Directory -Force (Split-Path $target) | Out-Null
            Copy-Item -LiteralPath $source $target
        }
    }
    $others = @(Join-Path $dir '_variables.yaml') + @(Get-ChildItem (Join-Path $dir 'variables') -Filter '*.yaml' -ErrorAction Ignore |
            Where-Object Name -NotIn $variableFiles.Values | ForEach-Object FullName)
    foreach ($path in $others | Where-Object { Test-Path $_ }) {
        $result = Remove-Declarations (Read-Text $path) $variables
        if (-not $result.Removed.Count) { continue }
        $differences.Add("$([IO.Path]::GetRelativePath($dir, $path).Replace('\', '/')): also declares $($result.Removed -join ', ')")
        if (-not $Check) { Write-Text $path $result.Text }
    }

    @{ Differences = $differences; Conflicts = $conflicts }
}

# --- What the template says --------------------------------------------------------------------
$passages = Get-TemplatePassages $template
if (-not $passages) { throw "No passage of $templateName is tagged 'template'." }
$passageIds = @($passages | ForEach-Object { Get-PassageId (Read-Text $_.FullName) })
$variables = @($variableFiles.Keys | ForEach-Object { Get-DeclaredVariables (Join-Path $template 'variables' $_) })
# The text maps in the variable files use keys too.
$sharedKeys = @(@($passages.FullName) + @($variableFiles.Keys | ForEach-Object { Join-Path $template 'variables' $_ }) |
        ForEach-Object { [regex]::Matches((Read-Text $_), 'restext://([A-Za-z0-9_]+)') } |
        ForEach-Object { $_.Groups[1].Value } | Where-Object { $_ -notmatch $ownedKey } | Select-Object -Unique)
$templateStrings = [ordered]@{}
foreach ($file in Get-ChildItem $template -Filter '*.restext') {
    $templateStrings[$file.BaseName] = Get-Strings (Read-Text $file.FullName).Replace("`r`n", "`n").Split("`n")
}

$scenarios = @(Get-ChildItem $repoRoot -Directory | Where-Object {
        $manifest = Join-Path $_.FullName 'manifest.yaml'
        $_.Name -ne $templateName -and (Test-Path $manifest) -and (Get-Content -Raw $manifest) -notmatch "(?m)^type:\s*['`"](assets|voices)['`"]"
    } | ForEach-Object Name)
if ($Module) {
    $unknown = @($Module | Where-Object { $_ -notin $scenarios })
    if ($unknown) { throw "No such scenario: $($unknown -join ', '). The scenarios are $($scenarios -join ', ')." }
    $scenarios = $Module
}

# --- Sync or check -----------------------------------------------------------------------------
if (-not $Check -and -not (Test-Path $packerProject)) {
    throw "Masterwork.ModulePacker project not found at '$packerProject'. Pass -CodeRepoPath if the code repo isn't a sibling of this one."
}
$failed = $false
foreach ($name in $scenarios) {
    $result = Sync-Scenario $name
    if ($result.Conflicts.Count -or ($Check -and $result.Differences.Count)) { $failed = $true }

    if ($result.Differences.Count + $result.Conflicts.Count -eq 0) { "${name}: in step with the template"; continue }
    if ($result.Differences.Count) {
        "${name}: $($Check ? 'out of step with the template' : 'synced')"
        $result.Differences | ForEach-Object { "  $_" }
    }
    if ($result.Conflicts.Count) {
        "${name}: settle by hand, a sync can't"
        $result.Conflicts | ForEach-Object { "  $_" }
    }
}

# Always, not only after a change: a run whose previews failed is then repaired by the next one.
if (-not $Check) {
    $directories = @($scenarios | ForEach-Object { Join-Path $repoRoot $_ })
    & dotnet run --project $packerProject -- previews @directories
    if ($LASTEXITCODE -ne 0) { throw 'Regenerating the restext previews failed.' }
}
if ($Check -and $failed) { "Edit these passages only in $templateName, then run scripts/sync-template.ps1." }
exit ($failed ? 1 : 0)
