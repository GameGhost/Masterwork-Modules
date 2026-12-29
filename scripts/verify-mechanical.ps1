<#
.SYNOPSIS
    Checks that a mechanical change really is one: every module plays exactly as it did at a base
    commit.

.DESCRIPTION
    Records a trace of each module as it was at the base commit, checked out in a temporary git
    worktree, then replays the traces on the working tree, uncommitted changes included. The rename
    maps added to renames/ since the base commit are passed to the replay, so renamed things print as
    their old names and deleted ones are left out. Both halves use the same build of
    Masterwork.ModulePacker, since an engine change would show up as a difference too.

    Run it before committing a mechanical change, and quote its summary in the pull request. See
    "Mechanical changes" in this repo's CLAUDE.md, and docs/renames.md in the code repo for what a
    trace holds and how to read a difference.

    Exit code: 0 every module replays identically, 1 something differs or a module is gone. Anything else that goes wrong
    (no such commit, a failed build, a module that can't be recorded) is an error and also exits 1.

.PARAMETER Base
    The commit to compare with. Defaults to HEAD: the uncommitted changes are what is checked. Use
    'origin/main' for a whole branch: the comparison is with the commit it branched from, so later
    changes on main don't count.

.PARAMETER Module
    Check only these modules (directory names at the repo root). Defaults to every module.

.PARAMETER CodeRepoPath
    Path to the Masterwork code repo. Defaults to the sibling-repo layout ('..\Masterwork').

.EXAMPLE
    .\scripts\verify-mechanical.ps1
    Checks the uncommitted changes against HEAD.

.EXAMPLE
    .\scripts\verify-mechanical.ps1 origin/main -Module cost-of-disease
    Checks everything this branch did to one module.
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$Base = 'HEAD',

    [string[]]$Module,

    [string]$CodeRepoPath = (Join-Path $PSScriptRoot '..' '..' 'Masterwork')
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$packerProject = Join-Path $CodeRepoPath 'src' 'Masterwork.ModulePacker'
if (-not (Test-Path $packerProject)) {
    throw "Masterwork.ModulePacker project not found at '$packerProject'. Pass -CodeRepoPath if the code repo isn't a sibling of this one."
}

function Invoke-Git {
    $output = & git -C $repoRoot @args
    if ($LASTEXITCODE -ne 0) { throw "git $args failed." }
    $output
}

# The directories under $Root whose manifest is of $Type. As in repack.ps1, no type means a module.
function Get-ContentDirectories([string]$Root, [string]$Type) {
    Get-ChildItem $Root -Directory | Where-Object {
        $manifest = Join-Path $_.FullName 'manifest.yaml'
        (Test-Path $manifest) -and
            ((Get-Content -Raw $manifest) -match "(?m)^type:\s*['`"]([^'`"]+)" ? $Matches[1] : 'module') -eq $Type
    } | ForEach-Object Name
}

$baseCommit = Invoke-Git rev-parse --verify "$Base^{commit}"
$commit = Invoke-Git rev-parse --short (Invoke-Git merge-base $baseCommit HEAD)
$modules = @(Get-ContentDirectories $repoRoot 'module')
if ($Module) {
    $unknown = @($Module | Where-Object { $_ -notin $modules })
    if ($unknown) { throw "No such module: $($unknown -join ', '). The modules are $($modules -join ', ')." }
    $modules = $Module
}

# Maps added since the base, committed or not, in the order they are applied.
$maps = @(@(Invoke-Git diff --name-only --diff-filter=A $commit '--' renames) +
    @(Invoke-Git ls-files --others --exclude-standard '--' renames) |
        Where-Object { $_ -like '*.yaml' } | Sort-Object -Unique)

$work = Join-Path ([IO.Path]::GetTempPath()) "verify-mechanical-$([guid]::NewGuid().ToString('N').Substring(0, 8))"
$baseTree = Join-Path $work 'base'
New-Item -ItemType Directory $work | Out-Null
try {
    # A trace never reads an image or a sound, so the LFS files stay pointers.
    $skipSmudge = $env:GIT_LFS_SKIP_SMUDGE
    $env:GIT_LFS_SKIP_SMUDGE = '1'
    try { Invoke-Git worktree add --quiet --detach $baseTree $commit }
    finally { $env:GIT_LFS_SKIP_SMUDGE = $skipSmudge }

    $tools = Join-Path $work 'tools'
    $build = & dotnet build $packerProject -c Release -o $tools --nologo -v quiet
    if ($LASTEXITCODE -ne 0) { throw "Building Masterwork.ModulePacker failed:`n$($build -join "`n")" }

    $gone = @(if (-not $Module) { Get-ContentDirectories $baseTree 'module' | Where-Object { $_ -notin $modules } })
    $new = @($modules | Where-Object { -not (Test-Path (Join-Path $baseTree $_ 'manifest.yaml')) })
    $modules = @($modules | Where-Object { $_ -notin $new })
    $basePacks = @(Get-ContentDirectories $baseTree 'assets' | ForEach-Object { Join-Path $baseTree $_ })
    $packs = @(Get-ContentDirectories $repoRoot 'assets' | ForEach-Object { Join-Path $repoRoot $_ })
    $mapArguments = @($maps | ForEach-Object { '--map'; Join-Path $repoRoot $_ })

    $results = $modules | ForEach-Object -ThrottleLimit 4 -Parallel {
        $packer = Join-Path $using:tools 'Masterwork.ModulePacker.dll'
        $trace = Join-Path $using:work "$_.trace.gz"
        $basePacks = $using:basePacks; $packs = $using:packs; $mapArguments = $using:mapArguments
        $output = & dotnet $packer record (Join-Path $using:baseTree $_) @basePacks --out $trace 2>&1
        $step = 'record'
        if ($LASTEXITCODE -eq 0) {
            $output = & dotnet $packer replay $trace (Join-Path $using:repoRoot $_) @packs @mapArguments 2>&1
            $step = 'replay'
        }
        [pscustomobject]@{ Module = $_; Step = $step; ExitCode = $LASTEXITCODE; Output = @($output | ForEach-Object { "$_" }) }
    } | Sort-Object Module
}
finally {
    if (Test-Path $baseTree) { & git -C $repoRoot worktree remove --force $baseTree }
    Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
}

"Replay against $commit, maps added since: $($maps ? (($maps | Split-Path -Leaf) -join ', ') : 'none')"
foreach ($result in $results) {
    ''
    "$($result.Module): $($result.ExitCode -eq 0 ? 'identical' : $result.ExitCode -eq 1 -and $result.Step -eq 'replay' ? 'DIFFERS' : "$($result.Step) FAILED")"
    $result.Output | ForEach-Object { "  $_" }
}
foreach ($name in $new) { ''; "${name}: new since $commit, nothing to compare" }
foreach ($name in $gone) { ''; "${name}: GONE since $commit" }

exit ($gone.Count + @($results | Where-Object ExitCode -NE 0).Count ? 1 : 0)
