<#
.SYNOPSIS
    Tests for translate-verify.ps1: each runs the runner on a small fixture module with a scripted
    fake agent (fake-agent.ps1) and the real `checktranslation` from a Masterwork checkout.
.PARAMETER CodeRepoPath
    The Masterwork checkout. Default: the sibling of this repo.
.PARAMETER Filter
    Runs only the tests whose name matches this wildcard.
#>
param(
    [string]$CodeRepoPath = (Join-Path $PSScriptRoot '../../../../Masterwork'),
    [string]$Filter = '*'
)
$ErrorActionPreference = 'Stop'
$runner = Join-Path $PSScriptRoot '../translate-verify.ps1'
$fake = Join-Path $PSScriptRoot 'fake-agent.ps1'
$CodeRepoPath = (Resolve-Path $CodeRepoPath).Path
$NarrowNbsp = [char]0x202F

dotnet build (Join-Path $CodeRepoPath 'src/Masterwork.ModulePacker') -nologo -v q | Out-Null
if ($LASTEXITCODE) { throw 'Building Masterwork.ModulePacker failed.' }

$script:failures = 0
$script:ran = 0
function Test([string]$Name, [scriptblock]$Body) {
    if ($Name -notlike $Filter) { return }
    $script:ran++
    try { & $Body; Write-Host "PASS $Name" -ForegroundColor Green }
    catch { $script:failures++; Write-Host "FAIL $Name`n     $($_.Exception.Message)`n$($_.ScriptStackTrace)" -ForegroundColor Red }
}
function Assert([bool]$Condition, [string]$Message) { if (-not $Condition) { throw $Message } }
function AssertEqual($Expected, $Actual, [string]$What) {
    if ("$Expected" -cne "$Actual") { throw "$What`n       expected: $Expected`n       actual:   $Actual" }
}

# A three-passage scenario: Hall (official, draft and gap keys), a dev note, and an override passage.
function New-Fixture {
    $root = Join-Path ([IO.Path]::GetTempPath()) "tv-test-$([guid]::NewGuid().ToString('N').Substring(0, 8))"
    $mod = Join-Path $root 'mini'
    New-Item -ItemType Directory -Force "$mod/passages", "$mod/passages-override", "$mod/.source" | Out-Null
    Set-Content "$mod/en-US.restext" -Encoding utf8 -Value @'
# MasterWork locale file — en-US
# Format: Key=Value  (one string per line)

# Hall strings
Hall_001=Welcome to the hall!
Hall_002=Gain **3 VP** and one {icon:creepy_icon}.
Hall_003=Continue
Shared_Close=Close
NoteOnly_001=A note for authors.
'@
    Set-Content "$mod/en-US.overrides.restext" -Encoding utf8 -Value @'
# Hand-authored overrides.

Setup_Title=The Village
'@
    Set-Content "$mod/fr.restext" -Encoding utf8 -Value @'
# Masterwork locale file — fr

# Hall strings
# origin: official
Hall_001=Bienvenue dans la salle !
# origin: draft
Hall_002=Gagnez **3 PV** et un {icon:creepy_icon}. Continuer
# origin: official
Shared_Close=Fermer
'@
    Set-Content "$mod/passages/00001-Hall.mws.yaml" -Encoding utf8 -Value @'
format: 'mws/0.6'
passage_id: 'Hall'
nodes:
- type: 'text'
  value: 'restext://Hall_001'
- type: 'text'
  value: 'restext://Hall_002'
- type: 'link'
  label: 'restext://Hall_003'
  target: 'Next'
- type: 'link'
  label: 'restext://Shared_Close'
'@
    Set-Content "$mod/passages/00002-9Note.mws.yaml" -Encoding utf8 -Value @'
format: 'mws/0.6'
passage_id: '9Note'
nodes:
- type: 'text'
  value: 'restext://NoteOnly_001'
- type: 'link'
  label: 'restext://Shared_Close'
'@
    Set-Content "$mod/passages-override/_Setup.mws.yaml" -Encoding utf8 -Value @'
format: 'mws/0.6'
passage_id: 'Setup'
title: 'restext://Setup_Title'
nodes:
- type: 'link'
  label: 'restext://Shared_Close'
'@
    Set-Content "$mod/.source/terms.fr.yaml" -Encoding utf8 -Value @'
terms:
  - en: 'Hall'
    translation: 'salle'
    source: '\bhall\b'
    target: 'salle'
'@
    [pscustomobject]@{ Root = $root; Module = $mod; Work = (Join-Path $root 'work'); Log = (Join-Path $root 'agent-log'); Script = (Join-Path $root 'script.json') }
}

function Invoke-Runner($Fixture, [hashtable]$Script = @{}, [hashtable]$Extra = @{}) {
    $Script | ConvertTo-Json -Depth 6 | Set-Content $Fixture.Script -Encoding utf8
    $env:TV_FAKE_SCRIPT = $Fixture.Script
    $env:TV_FAKE_LOG = $Fixture.Log
    $params = @{ Module = $Fixture.Module; Locale = 'fr'; WorkDir = $Fixture.Work; CodeRepoPath = $CodeRepoPath; NoBuild = $true; Parallel = 2
        Agent = @('pwsh', '-NoProfile', '-File', $fake) }
    foreach ($k in $Extra.Keys) { $params[$k] = $Extra[$k] }
    & $runner @params | Out-Null
}

# Runs the runner and returns its host output lines and the error it stopped with, if any.
function Invoke-RunnerOutput($Fixture, [hashtable]$Script = @{}, [hashtable]$Extra = @{}) {
    $lines = [Collections.Generic.List[string]]::new()
    $failure = $null
    try { Invoke-Runner $Fixture $Script $Extra 6>&1 | ForEach-Object { $lines.Add("$_") } }
    catch { $failure = $_.Exception.Message }
    @{ Lines = $lines; Error = $failure }
}

$limitMessage = "You've hit your 5-hour limit · resets 3pm (America/Edmonton)"

function Get-Calls($Fixture) {
    if (-not (Test-Path $Fixture.Log)) { return @() }
    @(Get-ChildItem $Fixture.Log -Filter *.json | Sort-Object Name | ForEach-Object { Get-Content $_.FullName -Raw -Encoding utf8 | ConvertFrom-Json })
}

# key -> @{ Value; Origin } from a written restext file.
function Read-Written([string]$Path) {
    $map = @{}; $origin = $null
    foreach ($line in Get-Content $Path -Encoding utf8) {
        if ($line -match '^# origin: (.*)$') { $origin = $Matches[1]; continue }
        if ($line -match '^([^#=\s][^=]*)=(.*)$') { $map[$Matches[1]] = @{ Value = $Matches[2]; Origin = $origin }; $origin = $null }
    }
    $map
}

$goodForward = @{ forward = @{
        Hall_002 = @{ translation = 'Gagnez **3 PV** et un {icon:creepy_icon}.'; note = 'Cut the button text.' }
        Hall_003 = @{ translation = 'Continuer' }
        Setup_Title = @{ translation = 'Le Village' }
    } }

Test 'a clean run writes every string with its origin' {
    $f = New-Fixture
    Invoke-Runner $f $goodForward
    $fr = Read-Written "$($f.Module)/fr.restext"
    AssertEqual "Bienvenue dans la salle$NarrowNbsp!" $fr.Hall_001.Value 'official string, typography normalized'
    AssertEqual 'official' $fr.Hall_001.Origin 'normalizing typography keeps the origin'
    AssertEqual 'Gagnez **3 PV** et un {icon:creepy_icon}.' $fr.Hall_002.Value 'draft'
    AssertEqual 'official, revised' $fr.Hall_002.Origin 'a draft becomes official, revised'
    AssertEqual 'agent' $fr.Hall_003.Origin 'a gap is agent'
    AssertEqual 'official' $fr.Shared_Close.Origin 'shared official key'
    Assert (-not $fr.ContainsKey('NoteOnly_001')) 'a dev-note-only key is left out'
    Assert (-not $fr.ContainsKey('Setup_Title')) 'an override key goes to the overrides file'
    $ov = Read-Written "$($f.Module)/fr.overrides.restext"
    AssertEqual 'Le Village' $ov.Setup_Title.Value 'override key'
    AssertEqual 'agent' $ov.Setup_Title.Origin 'override gap origin'
    Assert (Test-Path "$($f.Module)/.source/_translate-report.fr.md") 'the report sits beside the reconciliation report'
}

Test 'a rerun resumes without repeating finished agent calls' {
    $f = New-Fixture
    Invoke-Runner $f $goodForward
    $first = (Get-Calls $f).Count
    Assert ($first -gt 0) 'the first run calls the agent'
    # Restore the input, as if the first run had stopped before writing.
    Copy-Item "$($f.Module)/fr.restext" "$($f.Root)/written.restext"
    Remove-Item "$($f.Module)/fr.overrides.restext"
    $fx = New-Fixture; Copy-Item "$($fx.Module)/fr.restext" "$($f.Module)/fr.restext" -Force
    Invoke-Runner $f $goodForward
    AssertEqual $first (Get-Calls $f).Count 'agent calls after the rerun'
    AssertEqual (Get-Content "$($f.Root)/written.restext" -Raw) (Get-Content "$($f.Module)/fr.restext" -Raw) 'same output'
}

Test 'an edited string reruns only the passage it belongs to' {
    $f = New-Fixture
    Invoke-Runner $f $goodForward
    $before = (Get-Calls $f).Count
    $fx = New-Fixture; Copy-Item "$($fx.Module)/fr.restext" "$($f.Module)/fr.restext" -Force
    Remove-Item "$($f.Module)/fr.overrides.restext"
    (Get-Content "$($f.Module)/en-US.overrides.restext" -Raw) -replace 'The Village', 'The Hamlet' | Set-Content "$($f.Module)/en-US.overrides.restext" -Encoding utf8
    Invoke-Runner $f $goodForward
    $new = @(Get-Calls $f | Select-Object -Skip $before)
    # The translation didn't change, so its back-translation stands; the judge sees the new English.
    AssertEqual 'forward,judge' (($new | ForEach-Object stage) -join ',') 'stages rerun'
    Assert (-not ($new | Where-Object { $_.keys -contains 'Hall_001' })) 'the Hall passage is not rerun'
}

Test 'the back-translator sees only the translation and the reversed term base' {
    $f = New-Fixture
    Invoke-Runner $f $goodForward
    $back = @(Get-Calls $f | Where-Object stage -eq 'back')
    AssertEqual 2 $back.Count 'one back-translation call per passage'
    foreach ($c in $back) {
        foreach ($english in 'Welcome to the hall', 'Gain **3 VP**', 'The Village') {
            Assert (-not $c.prompt.Contains($english)) "the back-translation prompt contains English: $english"
        }
    }
    $hall = @($back | Where-Object { $_.keys -contains 'Hall_001' })[0]
    Assert ($hall.prompt -match '\| salle \| Hall \|') 'scenario terms are reversed (translation | English)'
    Assert ($hall.prompt -match '\| Le Secret de mon père \|') 'shared terms are reversed'
    Assert ($hall.prompt.Contains("Bienvenue dans la salle$NarrowNbsp!")) 'the passage translation is there'
}

Test 'a typo fix is re-checked deterministically only' {
    $f = New-Fixture
    $s = $goodForward.Clone()
    $s.judge = @{ Hall_001 = @{ verdict = 'fail: typo'; reason = 'salle is fine; test fix'; fix = 'Bienvenue dans la grande salle !' } }
    Invoke-Runner $f $s
    Assert (-not (Get-Calls $f | Where-Object round -eq 2)) 'no second back-translation or judge'
    $fr = Read-Written "$($f.Module)/fr.restext"
    AssertEqual "Bienvenue dans la grande salle$NarrowNbsp!" $fr.Hall_001.Value 'the fix ships, typography normalized'
    AssertEqual 'official, revised' $fr.Hall_001.Origin 'a fixed official string'
}

Test 'a meaning fix is back-translated and judged again, and a second fail ships as unresolved' {
    $f = New-Fixture
    $s = $goodForward.Clone()
    $s.judge = @{ Hall_003 = @{ verdict = 'fail: meaning'; reason = 'wrong'; fix = 'Poursuivre' }; Shared_Close = @{ verdict = 'fail: term'; reason = 'term'; fix = 'Quitter' } }
    $s.judge2 = @{ Hall_003 = @{ verdict = 'fail: meaning'; reason = 'still wrong'; fix = 'Avancer' } }
    Invoke-Runner $f $s
    $round2 = @(Get-Calls $f | Where-Object round -eq 2)
    AssertEqual 'back,judge' (($round2 | ForEach-Object stage | Select-Object -Unique) -join ',') 'second round stages'
    AssertEqual 'Hall_003,Shared_Close' ((@($round2 | Where-Object stage -eq 'judge')[0].keys | Sort-Object) -join ',') 'only the failed strings are judged again'
    $fr = Read-Written "$($f.Module)/fr.restext"
    AssertEqual 'Poursuivre' $fr.Hall_003.Value 'the latest attempt ships'
    AssertEqual 'Quitter' $fr.Shared_Close.Value 'a revision that passes ships'
    AssertEqual 'official, revised' $fr.Shared_Close.Origin 'revised official'
    $report = Get-Content "$($f.Module)/.source/_translate-report.fr.md" -Raw
    Assert ($report.IndexOf('### `Hall_003`: No translation, unresolved') -lt $report.IndexOf('### `Shared_Close`: Official, revised')) 'unresolved strings come first'
    Assert ($report.IndexOf('### `Shared_Close`') -lt $report.IndexOf('## Passed with wording unchanged')) 'changed strings come before passed ones'
    Assert ($report -match '\| No translation \| 2 \| 1 \| 0 \| 1 \| 0 \| 0 \|') 'bucket counts'
}

Test 'a fix that breaks a placeholder falls back to the last clean attempt or the input' {
    $f = New-Fixture
    $s = @{ forward = @{ Hall_002 = @{ translation = 'Gagnez **3 PV** et un.' }; Hall_003 = @{ translation = 'Continuer' }; Setup_Title = @{ translation = 'Le Village' } }
        judge = @{
            Hall_002 = @{ verdict = 'fail: integrity'; reason = 'icon lost'; fix = 'Gagnez **3 PV**.' }
            Hall_001 = @{ verdict = 'fail: integrity'; reason = 'test'; fix = 'Bienvenue {x}!' }
        } }
    Invoke-Runner $f $s
    $fr = Read-Written "$($f.Module)/fr.restext"
    AssertEqual 'Gagnez **3 PV** et un {icon:creepy_icon}. Continuer' $fr.Hall_002.Value 'no clean attempt: the draft input is kept'
    AssertEqual 'draft' $fr.Hall_002.Origin 'and stays a draft'
    AssertEqual "Bienvenue dans la salle$NarrowNbsp!" $fr.Hall_001.Value 'the clean first attempt ships'
    AssertEqual 'official' $fr.Hall_001.Origin 'unchanged official'
}

Test 'a prior draft makes a missing string <origin>, revised' {
    $f = New-Fixture
    '{ "origin": "unity", "description": "the Unity app''s French", "strings": { "Setup_Title": "Le village" } }' | Set-Content "$($f.Module)/.source/drafts.fr.json" -Encoding utf8
    Invoke-Runner $f $goodForward
    $forward = @(Get-Calls $f | Where-Object { $_.stage -eq 'forward' -and $_.keys -contains 'Setup_Title' })[0]
    Assert ($forward.prompt.Contains('"priorDraft": "Le village"')) 'the forward agent gets the prior draft'
    Assert ($forward.prompt.Contains("source (the Unity app's French)")) 'and where it comes from'
    AssertEqual 'unity, revised' (Read-Written "$($f.Module)/fr.overrides.restext").Setup_Title.Origin 'origin'
}

Test 'a translation without origin comments is verified as an existing one and mined for terms' {
    $f = New-Fixture
    Set-Content "$($f.Module)/fr.restext" -Encoding utf8 -Value "Hall_001=Bienvenue dans la salle !`nShared_Close=Fermer"
    Remove-Item "$($f.Module)/.source/terms.fr.yaml"
    Invoke-Runner $f ($goodForward + @{ 'mine-terms' = @{ '*' = @(@{ en = 'Hall'; translation = 'salle'; note = '' }) } })
    $mine = @(Get-Calls $f | Where-Object stage -eq 'mine-terms')
    AssertEqual 1 $mine.Count 'the existing pairs are mined'
    Assert ($mine[0].prompt.Contains('"translation": "Bienvenue dans la salle !"')) 'with their text'
    $judge = @(Get-Calls $f | Where-Object { $_.stage -eq 'judge' -and $_.keys -contains 'Hall_001' })[0]
    Assert ($judge.prompt -match '"status": "existing"') 'the judge treats it as an existing translation'
    $tr = Read-Written "$($f.Module)/fr.restext"
    AssertEqual "Bienvenue dans la salle$NarrowNbsp!" $tr.Hall_001.Value 'verified string'
    AssertEqual '' "$($tr.Hall_001.Origin)" 'no origin is invented'
    AssertEqual 'agent' $tr.Hall_003.Origin 'a new string is agent'
    Assert ((Get-Content "$($f.Module)/.source/_translate-report.fr.md" -Raw).Contains('### `Hall_001`: Existing, pass')) 'report label'
}

Test 'the scenario term list is mined once and the run can stop to review it' {
    $f = New-Fixture
    Remove-Item "$($f.Module)/.source/terms.fr.yaml"
    $s = @{ 'mine-terms' = @{ '*' = @(
                @{ en = 'Great Hall'; translation = 'Grande salle'; note = '' },
                @{ en = 'Great Hall'; translation = 'grand hall'; note = '' },
                @{ en = 'Great Hall'; translation = 'Grande salle'; note = 'f.' },
                @{ en = 'Round'; translation = 'manche'; note = 'already shared' },
                @{ en = 'Masterworks'; translation = "Chefs-d'œuvre"; note = 'a shared pattern covers it' }) } }
    Invoke-Runner $f $s @{ StopAfter = 'terms' }
    $yaml = Get-Content "$($f.Module)/.source/terms.fr.yaml" -Raw
    Assert ($yaml.Contains("translation: 'Grande salle'")) 'the most frequent translation wins'
    Assert ($yaml.Contains('also seen: grand hall')) 'variants are noted'
    Assert (-not $yaml.Contains("'Round'")) 'shared terms are skipped'
    Assert (-not $yaml.Contains("'Masterworks'")) 'terms a shared pattern covers are skipped'
    AssertEqual 'mine-terms' ((Get-Calls $f | ForEach-Object stage) -join ',') 'the run stopped after mining'
    # The written file is a valid term base for the checks too.
    Invoke-Runner $f $goodForward
    Assert ((Get-Calls $f | Where-Object stage -eq 'mine-terms').Count -eq 1) 'mined once'
    Assert (@(Get-Calls $f | Where-Object stage -eq 'judge')[0].prompt.Contains('| Great Hall | Grande salle |')) 'mined terms reach the judge'
}

Test 'a module with no .source folder gets one for its term list and report' {
    $f = New-Fixture
    Remove-Item "$($f.Module)/.source" -Recurse
    Invoke-Runner $f $goodForward
    Assert (Test-Path "$($f.Module)/.source/terms.fr.yaml") 'the term list is written'
    Assert (Test-Path "$($f.Module)/.source/_translate-report.fr.md") 'the report is written'
    AssertEqual 'agent' (Read-Written "$($f.Module)/fr.restext").Hall_003.Origin 'the run finishes'
}

Test 'an id that only starts with Example is a played passage, one ending in Example a dev note' {
    $f = New-Fixture
    Add-Content "$($f.Module)/en-US.restext" -Encoding utf8 -Value "Menu_Title=Showcase`nHubNote_Text=Draft hub."
    Set-Content "$($f.Module)/passages/00003-Example_Entry.mws.yaml" -Encoding utf8 -Value "format: 'mws/0.6'`npassage_id: 'Example_Entry'`ntitle: 'restext://Menu_Title'`nnodes: []"
    Set-Content "$($f.Module)/passages/00004-HUBExample.mws.yaml" -Encoding utf8 -Value "format: 'mws/0.6'`npassage_id: 'HUBExample'`ntitle: 'restext://HubNote_Text'`nnodes: []"
    $s = $goodForward.Clone(); $s.forward = $goodForward.forward + @{ Menu_Title = @{ translation = 'Vitrine' } }
    Invoke-Runner $f $s
    $fr = Read-Written "$($f.Module)/fr.restext"
    AssertEqual 'Vitrine' $fr.Menu_Title.Value 'Example_Entry is translated'
    Assert (-not $fr.ContainsKey('HubNote_Text')) 'HUBExample stays a dev note'
}

Test 'a localized-list manifest title names the scenario by its English entry' {
    $f = New-Fixture
    Set-Content "$($f.Module)/manifest.yaml" -Encoding utf8 -Value @'
type: 'module'
title:
  - fr: 'Le Petit Manoir'
  - en-US: 'The Little Manor''s Hall'
description: 'A test.'
'@
    Invoke-Runner $f $goodForward
    $forward = @(Get-Calls $f | Where-Object stage -eq 'forward')[0]
    Assert ($forward.prompt.Contains("of the scenario *The Little Manor's Hall*")) "the prompt names the scenario:`n$($forward.prompt.Substring(0, 300))"
}

Test 'the app resx is verified and missing keys are added' {
    $root = Join-Path ([IO.Path]::GetTempPath()) "tv-test-$([guid]::NewGuid().ToString('N').Substring(0, 8))"
    New-Item -ItemType Directory -Force $root | Out-Null
    $enResx = Join-Path $root 'AppStrings.resx'
    Set-Content $enResx -Encoding utf8 -Value @'
<?xml version="1.0" encoding="utf-8"?>
<root>
  <data name="MainMenu_Play" xml:space="preserve"><value>Play</value></data>
  <data name="MainMenu_Help" xml:space="preserve"><value>&lt;b&gt;Help&lt;/b&gt; for {0}</value></data>
  <data name="Help_Title" xml:space="preserve"><value>How to play</value></data>
</root>
'@
    Set-Content (Join-Path $root 'AppStrings.fr.resx') -Encoding utf8 -Value @'
<?xml version="1.0" encoding="utf-8"?>
<root>
  <data name="MainMenu_Play" xml:space="preserve"><value>Jouer</value></data>
  <data name="MainMenu_Help" xml:space="preserve"><value>&lt;b&gt;Aide&lt;/b&gt; pour {0} ?</value></data>
</root>
'@
    $f = [pscustomobject]@{ Root = $root; Work = "$root/work"; Log = "$root/agent-log"; Script = "$root/script.json" }
    @{ forward = @{ Help_Title = @{ translation = 'Comment jouer' } } } | ConvertTo-Json -Depth 5 | Set-Content $f.Script -Encoding utf8
    $env:TV_FAKE_SCRIPT = $f.Script; $env:TV_FAKE_LOG = $f.Log
    & $runner -Resx $enResx -Locale fr -WorkDir $f.Work -CodeRepoPath $CodeRepoPath -NoBuild -Agent pwsh, -NoProfile, -File, $fake | Out-Null
    $text = Get-Content (Join-Path $root 'AppStrings.fr.resx') -Raw
    Assert ($text.Contains("<value>&lt;b&gt;Aide&lt;/b&gt; pour {0}${NarrowNbsp}?</value>")) "typography normalized and markup kept:`n$text"
    Assert ($text.Contains('<data name="Help_Title" xml:space="preserve"><value>Comment jouer</value></data>')) 'missing key added'
    Assert (-not $text.Contains('# origin')) 'no origin comments in resx'
    AssertEqual 'forward' (@(Get-Calls $f)[0].stage) 'forward runs for the missing key'
    Assert (Test-Path "$($f.Work)/report.md") 'the app report goes to the work directory'
}

Test 'a usage-limit reset time is read in its own time zone' {
    Import-Module (Join-Path $PSScriptRoot '../TranslateVerify.psm1') -Force
    # 18:00 UTC is 11:00 in Edmonton (UTC-7 in December) and 19:00 in Paris (UTC+1).
    $now = [DateTimeOffset]::new(2026, 12, 1, 18, 0, 0, [TimeSpan]::Zero)
    $at = Get-UsageLimitReset "You've hit your 5-hour limit · resets 11:50pm (America/Edmonton)" $now
    AssertEqual '2026-12-01T23:50:00-07:00' $at.ToString('yyyy-MM-ddTHH:mm:sszzz') 'a time later today'
    $at = Get-UsageLimitReset "You've hit your 5-hour limit · resets 9am (America/Edmonton)" $now
    AssertEqual '2026-12-02T09:00:00-07:00' $at.ToString('yyyy-MM-ddTHH:mm:sszzz') 'a time that has passed is tomorrow'
    $at = Get-UsageLimitReset "You've hit your 5-hour limit · resets 11:50pm (Europe/Paris)" $now
    AssertEqual '2026-12-01T23:50:00+01:00' $at.ToString('yyyy-MM-ddTHH:mm:sszzz') 'the zone is honoured'
    $at = Get-UsageLimitReset "You've hit your 5-hour limit · resets 12am (Europe/Paris)" $now
    AssertEqual '2026-12-02T00:00:00+01:00' $at.ToString('yyyy-MM-ddTHH:mm:sszzz') '12am is midnight'
    foreach ($m in "You've hit your weekly limit · resets Dec 5, 3pm (America/Edmonton)", 'resets 3pm (Mars/Olympus)', 'resets 13pm (Europe/Paris)', 'Rate limited.', '') {
        Assert ($null -eq (Get-UsageLimitReset $m $now)) "unparseable: $m"
    }
}

Test 'a usage limit stops the run without using up attempts' {
    $f = New-Fixture
    # Two forward calls (Hall and Setup), one at a time: the first hits the limit.
    $s = $goodForward.Clone(); $s.limit = @{ calls = 99; message = $limitMessage }
    $run = Invoke-RunnerOutput $f $s @{ Parallel = 1 }
    Assert ($run.Error -and $run.Error.Contains('resets 3pm (America/Edmonton)')) "the run stops naming the reset: $($run.Error)"
    Assert (-not $run.Error.Contains('{')) "the stop message has no JSON payload: $($run.Error)"
    AssertEqual 1 @(Get-Calls $f).Count 'no call is launched after the limit'
    $limitLines = @($run.Lines | Where-Object { $_ -match 'usage limit' -and $_ -match 'forward' })
    AssertEqual 1 $limitLines.Count "one line per limited call:`n$($run.Lines -join "`n")"
    Assert (-not ($run.Lines | Where-Object { $_.Contains('{') })) 'no JSON payload in the output'
    Assert (-not (Get-ChildItem $f.Work -Recurse -Filter *.err)) 'no .err files'
    Invoke-Runner $f $goodForward
    AssertEqual 'agent' (Read-Written "$($f.Module)/fr.restext").Hall_003.Origin 'a rerun after the reset finishes'
}

Test 'with -WaitForReset the run waits, probes with one call, then resumes' {
    $f = New-Fixture
    # The first three calls hit the limit: both forward calls, then the first probe.
    $s = $goodForward.Clone(); $s.limit = @{ calls = 3; message = $limitMessage; delayMs = 1500 }
    $log = $f.Log
    $sleep = {
        param([TimeSpan]$For)
        New-Item -ItemType Directory -Force $log | Out-Null
        $entry = @{ stage = 'sleep'; minutes = $For.TotalMinutes } | ConvertTo-Json -Compress
        [IO.File]::WriteAllText((Join-Path $log ('{0:d20}-sleep.json' -f [DateTime]::UtcNow.Ticks)), $entry)
    }.GetNewClosure()
    # 11:00 in Edmonton: the reset at 3pm is four hours away.
    $clock = { [DateTimeOffset]::new(2026, 12, 1, 18, 0, 0, [TimeSpan]::Zero) }
    $run = Invoke-RunnerOutput $f $s @{ WaitForReset = $true; Sleep = $sleep; Clock = $clock }
    Assert (-not $run.Error) "the run finishes: $($run.Error)"
    $events = @(Get-Calls $f)
    AssertEqual 'forward,forward,sleep,forward,sleep,forward,forward' (($events | Select-Object -First 7 | ForEach-Object stage) -join ',') 'calls and waits'
    AssertEqual 'True,True,True,False,False' (($events | Select-Object -First 7 | Where-Object stage -ne 'sleep' | ForEach-Object limited) -join ',') 'limited calls'
    AssertEqual '241,241' ((@($events | Where-Object stage -eq 'sleep') | ForEach-Object minutes) -join ',') 'waits until a minute after the reset'
    AssertEqual 2 @($run.Lines | Where-Object { $_ -match 'Waiting' -and $_ -match '15:00' }).Count "each wait names the reset:`n$($run.Lines -join "`n")"
    $fr = Read-Written "$($f.Module)/fr.restext"
    AssertEqual 'agent' $fr.Hall_003.Origin 'the run finishes after the reset'
    AssertEqual 'Le Village' (Read-Written "$($f.Module)/fr.overrides.restext").Setup_Title.Value 'every unit is done'
}

Test 'a dry run calls no agent and feeds each stage from the stored answers by key' {
    $f = New-Fixture
    $s = $goodForward.Clone(); $s.judge = @{ Hall_003 = @{ verdict = 'fail: meaning'; reason = 'wrong'; fix = 'Poursuivre' } }
    Invoke-Runner $f $s
    $real = @(Get-Calls $f)
    # Back to the input, with an English edit that changes every hash in its passage.
    $fx = New-Fixture; Copy-Item "$($fx.Module)/fr.restext" "$($f.Module)/fr.restext" -Force
    Remove-Item "$($f.Module)/fr.overrides.restext"
    (Get-Content "$($f.Module)/en-US.restext" -Raw) -replace 'Welcome to the hall', 'Welcome to the great hall' | Set-Content "$($f.Module)/en-US.restext" -Encoding utf8
    $inputText = Get-Content "$($f.Module)/fr.restext" -Raw
    $reportTime = (Get-Item "$($f.Module)/.source/_translate-report.fr.md").LastWriteTimeUtc
    $run = Invoke-RunnerOutput $f @{} @{ DryRun = $true; Agent = @('no-such-agent') }
    Assert (-not $run.Error) "the dry run finishes: $($run.Error)"
    AssertEqual $real.Count @(Get-Calls $f).Count 'no agent is called'
    AssertEqual $inputText (Get-Content "$($f.Module)/fr.restext" -Raw) 'the locale file is not written'
    Assert (-not (Test-Path "$($f.Module)/fr.overrides.restext")) 'nor the overrides file'
    AssertEqual $reportTime (Get-Item "$($f.Module)/.source/_translate-report.fr.md").LastWriteTimeUtc 'nor the report'
    $dry = Get-Content "$($f.Work)/dry-run.json" -Raw | ConvertFrom-Json
    AssertEqual 'Hall_001,Hall_002,Hall_003,Setup_Title,Shared_Close' ($dry.stages.judge.keys -join ',') 'every key reaches the judge'
    AssertEqual 0 $dry.stages.judge.uncached 'answers are matched by key, whatever their hash'
    AssertEqual 'Hall_003' ($dry.stages.'judge (revision)'.keys -join ',') 'the stored verdicts decide the revision round'
    foreach ($stage in 'forward', 'back', 'judge') {
        $label = if ($stage -eq 'back') { 'back-translation' } else { $stage }
        AssertEqual @($real | Where-Object { $_.stage -eq $stage -and $_.round -eq 1 }).Count $dry.stages.$label.calls "$label calls"
    }
    Assert ($dry.stages.judge.promptBytes -gt $dry.stages.judge.medianPromptBytes) 'prompt sizes'
    Assert (@($run.Lines | Where-Object { $_ -match '^\| judge \(revision\) \| 1 \|' }).Count -eq 1) "a summary row per stage:`n$($run.Lines -join "`n")"
}

Write-Host "`n$($script:ran - $script:failures)/$($script:ran) passed"
if ($script:failures) { exit 1 }
