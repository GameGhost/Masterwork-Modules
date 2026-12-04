# Stands in for `claude -p` in the tests. Reads the prompt from stdin, answers every string marked
# "translate": true, and prints a result shaped like `claude -p --output-format json`.
#
# TV_FAKE_SCRIPT: optional JSON file of canned answers, { "<stage>[2]": { "<key>": { field: value } } }.
#   Stages: forward, back, judge, mine-terms (key "*"). A "2" suffix answers the revision round.
#   "limit": { "calls": n, "message": "...", "delayMs": ms } answers the first n calls with a usage
#   limit, as `claude -p` does (exit code 1), after waiting delayMs.
# TV_FAKE_LOG:    optional directory; one JSON file per call: { stage, round, keys, model, prompt, limited }.
[Console]::InputEncoding = [Text.UTF8Encoding]::new($false)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$prompt = [Console]::In.ReadToEnd()
$stage = [regex]::Match($prompt, '<!-- stage: ([\w-]+) -->').Groups[1].Value
$round = if ($prompt -match '<!-- round: 2 -->') { 2 } else { 1 }

# The strings to answer, from every passage block in the call; other blocks may repeat one as context.
$items = @(foreach ($block in [regex]::Matches($prompt, '(?s)<!-- strings -->\s*```json\s*(.*?)```')) { $block.Groups[1].Value | ConvertFrom-Json })
$items = @($items | Where-Object { $_.PSObject.Properties['translate'] -and $_.translate })
$keys = @($items | ForEach-Object key)
$model = $null
for ($a = 0; $a -lt $args.Count - 1; $a++) { if ($args[$a] -eq '--model') { $model = $args[$a + 1] } }

$script = @{}
if ($env:TV_FAKE_SCRIPT -and (Test-Path $env:TV_FAKE_SCRIPT)) {
    $script = Get-Content $env:TV_FAKE_SCRIPT -Raw | ConvertFrom-Json -AsHashtable
}
function Write-Log([bool]$Limited) {
    if (-not $env:TV_FAKE_LOG) { return }
    $line = [ordered]@{ stage = $stage; round = $round; keys = $keys; model = $model; prompt = $prompt; limited = $Limited } | ConvertTo-Json -Compress -Depth 4
    New-Item -ItemType Directory -Force $env:TV_FAKE_LOG | Out-Null
    [IO.File]::WriteAllText((Join-Path $env:TV_FAKE_LOG ('{0:d20}-{1}.json' -f [DateTime]::UtcNow.Ticks, [guid]::NewGuid())), $line)
}

# Counts calls across concurrent processes, in a file beside the script.
function Step-CallCount {
    $path = "$($env:TV_FAKE_SCRIPT).calls"
    while ($true) {
        try { $fs = [IO.File]::Open($path, 'OpenOrCreate', 'ReadWrite', 'None'); break }
        catch [IO.IOException] { Start-Sleep -Milliseconds 20 }
    }
    try {
        $buf = [byte[]]::new(32)
        $len = $fs.Read($buf, 0, $buf.Length)
        $n = 1 + $(if ($len) { [int][Text.Encoding]::ASCII.GetString($buf, 0, $len) } else { 0 })
        $bytes = [Text.Encoding]::ASCII.GetBytes("$n")
        $fs.SetLength(0); $fs.Write($bytes, 0, $bytes.Length)
        $n
    }
    finally { $fs.Dispose() }
}

$limit = $script['limit']
if ($limit -and (Step-CallCount) -le $limit.calls) {
    if ($limit['delayMs']) { Start-Sleep -Milliseconds $limit.delayMs }
    Write-Log $true
    $result = [ordered]@{ type = 'result'; subtype = 'success'; is_error = $true; total_cost_usd = 0; api_error_status = 429
        api_error_type = 'rate_limit_error'; api_error = 'usage_limit_reached'; result = $limit.message; terminal_reason = 'api_error' }
    [Console]::Out.Write(($result | ConvertTo-Json -Compress))
    exit 1
}

$canned = $script[$(if ($round -eq 2) { "${stage}2" } else { $stage })]
if (-not $canned) { $canned = @{} }

function Canned($key, [hashtable]$default) {
    if ($canned.ContainsKey($key)) { foreach ($k in $canned[$key].Keys) { $default[$k] = $canned[$key][$k] } }
    $default
}

$out = switch ($stage) {
    'forward' {
        foreach ($i in $items | Where-Object { $_.key -cin $keys }) { Canned $i.key @{ key = $i.key; translation = "FR $($i.en)"; note = '' } }
    }
    'back' {
        foreach ($i in $items | Where-Object { $_.key -cin $keys }) { Canned $i.key @{ key = $i.key; en = "BACK $($i.translation)"; note = '' } }
    }
    'judge' {
        foreach ($k in $keys) { Canned $k @{ key = $k; verdict = 'pass'; reason = ''; fix = '' } }
    }
    'mine-terms' { if ($canned.ContainsKey('*')) { $canned['*'] } }
}

Write-Log $false

$result = [ordered]@{ type = 'result'; is_error = $false; total_cost_usd = 0.01; structured_output = [ordered]@{ items = @($out) } }
[Console]::Out.Write(($result | ConvertTo-Json -Depth 6 -Compress))
