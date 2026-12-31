<#
.SYNOPSIS
    Repacks Masterwork content modules, asset packs and voice packs into .mwm/.mwassets/.mwvoices
    bundles, with optional semver version bumping.

.DESCRIPTION
    Wraps Masterwork.ModulePacker (in the Masterwork code repo) to rebuild bundles at this repo's
    root from each source directory's current contents. Run this any time content changes and you
    want the packaged bundle to reflect it. A scenario is packed only while its copies of the
    template's passages match the template (scripts/sync-template.ps1 -Check). Packaging never
    re-runs extraction (see this repo's own CLAUDE.md "Bundling" section).

    Four modes, matching Masterwork.ModulePacker's own packing modes:
    - 'module' (default): standard .mwm — a module's own content only, `dependencies:` left as
      declared in its manifest.yaml. This is what a real release ships.
    - 'asset': .mwassets — packs a directory whose manifest.yaml declares `type: 'assets'` (e.g.
      mwf-common-assets) instead of a module.
    - 'standalone': .mwm with every declared asset-pack dependency's own layouts/assets/variables
      merged directly in, and `dependencies:` blanked out in the packaged manifest — loads with
      nothing else installed. Used for manual-install testing, not a real release artifact; each
      dependency is resolved against this repo's own asset-pack directories by matching id, so it
      only works for a dependency this repo actually has the source for.
    - 'voices': .mwvoices — packs a directory whose manifest.yaml declares `type: 'voices'` (e.g.
      cost-of-disease-voices-en-US). The module it names in `for: id:` is found among this repo's
      module directories, so the packer checks the pack's files against that module and reports
      each track's coverage ("9 of 9 narrated passages").

.PARAMETER Mode
    'module' (default), 'asset', 'standalone' or 'voices' — see DESCRIPTION.

.PARAMETER Module
    Repack only this directory (a name at the repo root, e.g. 'cost-of-disease' or
    'mwf-common-assets'). If omitted, every matching directory for the current -Mode is repacked
    ('module'/'standalone': every module directory; 'asset': every asset-pack directory; 'voices':
    every voice-pack directory).

.PARAMETER IncrementVersion
    Bump the target's manifest.yaml 'version' field before repacking, using semver rules: 'patch'
    increments the patch number; 'minor' increments minor and resets patch to 0; 'major' increments
    major and resets minor+patch to 0. Requires -Module — bumping every target's version in one pass
    is never what you want. Not valid with -Mode standalone (it repacks from the module's own
    manifest as-is; bump the module itself in 'module' mode instead).

.PARAMETER SignWith
    Path to a .pfx holding the signing certificate and its private key. When given, every package
    this run produces is signed in place after packing. Omitted by default: an unsigned package
    still installs, behind a one-time "unsigned content" prompt, which is the right trade for
    ordinary dev repacks — no key needed, nothing extra to run. Pass it for anything distributed.

.PARAMETER SignPassword
    Password for -SignWith's .pfx. Falls back to the MASTERWORK_SIGNING_PASSWORD environment
    variable, which is preferable — a password passed here lands in PowerShell's command history.

.PARAMETER CodeRepoPath
    Path to the Masterwork code repo (holds Masterwork.ModulePacker). Defaults to the sibling-repo
    layout documented in this repo's CLAUDE.md ('..\Masterwork' relative to this repo's root).

.EXAMPLE
    .\scripts\repack.ps1
    Repacks every module to .mwm (standard mode).

.EXAMPLE
    .\scripts\repack.ps1 -Mode asset
    Repacks every asset pack (e.g. mwf-common-assets) to .mwassets.

.EXAMPLE
    .\scripts\repack.ps1 -Mode standalone -Module cost-of-disease
    Builds cost-of-disease.standalone.mwm with mwf-common-assets merged directly in, for manual
    install testing without installing the asset pack separately.

.EXAMPLE
    .\scripts\repack.ps1 -Mode voices
    Repacks every voice pack to .mwvoices, reporting each track's coverage of its module.

.EXAMPLE
    .\scripts\repack.ps1 -Module cost-of-disease -IncrementVersion patch
    Bumps cost-of-disease's version (e.g. 0.1.0 -> 0.1.1) and repacks it (module mode).

.EXAMPLE
    $env:MASTERWORK_SIGNING_PASSWORD = '...'
    .\scripts\repack.ps1 -SignWith C:\keys\masterwork-signing.pfx
    Repacks every module and signs each resulting .mwm with that certificate.

.EXAMPLE
    .\scripts\repack.ps1 -Module my-fathers-work-template -WhatIf
    Previews what would happen without writing anything.
#>
[CmdletBinding(SupportsShouldProcess)]
# A SecureString would buy nothing here: the packer reads the password from an environment variable, so
# it would be converted straight back. MASTERWORK_SIGNING_PASSWORD is the way to keep it off the command
# line.
[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidUsingPlainTextForPassword', 'SignPassword')]
param(
    [ValidateSet('module', 'asset', 'standalone', 'voices')]
    [string]$Mode = 'module',

    [string]$Module,

    [ValidateSet('major', 'minor', 'patch')]
    [string]$IncrementVersion,

    [string]$SignWith,

    [string]$SignPassword,

    [string]$CodeRepoPath = (Join-Path $PSScriptRoot '..' '..' 'Masterwork')
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$packerProject = Join-Path $CodeRepoPath 'src' 'Masterwork.ModulePacker'

if ($IncrementVersion -and -not $Module) {
    throw "-IncrementVersion requires -Module (bumping every target's version in one pass is not supported)."
}
if ($IncrementVersion -and $Mode -eq 'standalone') {
    throw "-IncrementVersion isn't valid with -Mode standalone — bump the module itself in 'module' mode instead."
}

if (-not (Test-Path $packerProject)) {
    throw "Masterwork.ModulePacker project not found at '$packerProject'. Pass -CodeRepoPath if the code repo isn't a sibling of this one."
}

# Once, so that each call below starts at once. No build process outlives it: one would keep the environment,
# and with it a signing password.
$build = & dotnet build $packerProject --nologo -v quiet --disable-build-servers
if ($LASTEXITCODE -ne 0) { throw "Building Masterwork.ModulePacker failed:`n$($build -join "`n")" }

$signingPfx = $null
$signingPassword = $null
if ($SignWith) {
    if (-not (Test-Path -LiteralPath $SignWith)) {
        throw "Signing certificate not found at '$SignWith'."
    }
    $signingPfx = (Resolve-Path -LiteralPath $SignWith).Path

    $signingPassword = if ($SignPassword) { $SignPassword } else { $env:MASTERWORK_SIGNING_PASSWORD }
    if (-not $signingPassword) {
        throw "-SignWith needs the .pfx password: pass -SignPassword, or set MASTERWORK_SIGNING_PASSWORD."
    }
}

# Signs in place, after packing. The signature covers every other entry in the finished bundle, so
# it can only be added once that bundle exists -- not woven in during packing. No ShouldProcess of
# its own: every caller already sits inside the enclosing pack's, so -WhatIf never reaches here.
function Add-PackageSignature {
    param([string]$PackagePath)

    if (-not $signingPfx) {
        return
    }

    $previous = $env:MASTERWORK_SIGNING_PASSWORD
    $env:MASTERWORK_SIGNING_PASSWORD = $signingPassword
    try { & dotnet run --no-build --project $packerProject -- sign $PackagePath $signingPfx env:MASTERWORK_SIGNING_PASSWORD }
    finally { $env:MASTERWORK_SIGNING_PASSWORD = $previous }
    if ($LASTEXITCODE -ne 0) {
        throw "Signing failed for $PackagePath."
    }
}

# Stops before packing a scenario whose copies of the template's passages have drifted from it, and
# before its version is bumped.
function Assert-InStepWithTemplate {
    param([string]$Name)

    if ($Name -eq 'my-fathers-work-template') {
        return
    }

    # The check changes nothing, and under -WhatIf even its property reads would be skipped.
    $WhatIfPreference = $false
    & (Join-Path $PSScriptRoot 'sync-template.ps1') -Check -Module $Name | Out-Host
    if ($LASTEXITCODE -ne 0) {
        throw "$Name is out of step with the template. Run scripts/sync-template.ps1, review the change, and repack."
    }
}

# Absence of `type:` means a module (ManifestParser.ModuleType's own default, 'module') -- asset and
# voice packs declare `type: 'assets'`/`'voices'` explicitly. Reads the manifest directly rather than inferring
# from directory shape (e.g. a passages/ folder), so a directory's own layout can't misclassify it.
function Get-ManifestType {
    param([string]$ManifestPath)
    $text = Get-Content -Raw -LiteralPath $ManifestPath
    if ($text -match "(?m)^type:\s*['`"](?<type>[^'`"]+)['`"]") {
        return $Matches['type']
    }
    return 'module'
}

function Test-IsModuleDirectory {
    param([string]$Dir)
    $manifestPath = Join-Path $Dir 'manifest.yaml'
    if (-not (Test-Path $manifestPath)) {
        return $false
    }
    return (Get-ManifestType $manifestPath) -notin 'assets', 'voices'
}

function Test-IsPackDirectory {
    param([string]$Dir, [string]$Type)
    $manifestPath = Join-Path $Dir 'manifest.yaml'
    if (-not (Test-Path $manifestPath)) {
        return $false
    }
    return (Get-ManifestType $manifestPath) -eq $Type
}

function Get-ModuleDirectories {
    # -All ignores -Module — used in 'voices' mode to find each pack's module regardless of which
    # single voice pack -Module is scoping that run to.
    param([switch]$All)

    if ($Module -and -not $All) {
        $dir = Join-Path $repoRoot $Module
        if (-not (Test-IsModuleDirectory $dir)) {
            throw "No module directory (manifest.yaml without type: 'assets' or 'voices') found at '$dir'."
        }
        return , (Get-Item -LiteralPath $dir)
    }

    return Get-ChildItem -Path $repoRoot -Directory | Where-Object { Test-IsModuleDirectory $_.FullName }
}

function Get-AssetPackDirectories {
    # -All ignores -Module — used in 'standalone' mode to build the full id-lookup map regardless of
    # which single module -Module is scoping the *module* side of that run to.
    param([switch]$All)

    if ($Module -and -not $All) {
        $dir = Join-Path $repoRoot $Module
        if (-not (Test-IsPackDirectory $dir -Type assets)) {
            throw "No asset-pack directory (manifest.yaml with type: 'assets') found at '$dir'."
        }
        return , (Get-Item -LiteralPath $dir)
    }

    return Get-ChildItem -Path $repoRoot -Directory | Where-Object { Test-IsPackDirectory $_.FullName -Type assets }
}

function Get-VoicePackDirectories {
    if ($Module) {
        $dir = Join-Path $repoRoot $Module
        if (-not (Test-IsPackDirectory $dir -Type voices)) {
            throw "No voice-pack directory (manifest.yaml with type: 'voices') found at '$dir'."
        }
        return , (Get-Item -LiteralPath $dir)
    }

    return Get-ChildItem -Path $repoRoot -Directory | Where-Object { Test-IsPackDirectory $_.FullName -Type voices }
}

# The `id:` nested under a voice pack's `for:` block: the module it voices.
function Get-VoicePackModuleId {
    param([string]$ManifestPath)
    $text = Get-Content -Raw -LiteralPath $ManifestPath
    if ($text -match "(?m)^for:[ \t]*\r?\n(?:^[ \t]+.*\r?\n)*?^[ \t]+id:\s*['`"](?<id>[^'`"]+)['`"]") {
        return $Matches['id']
    }
    throw "Could not find a quoted 'id:' under 'for:' in $ManifestPath."
}

function Get-ManifestId {
    param([string]$ManifestPath)
    $text = Get-Content -Raw -LiteralPath $ManifestPath
    if ($text -match "(?m)^id:\s*['`"](?<id>[^'`"]+)['`"]") {
        return $Matches['id']
    }
    throw "Could not find a quoted 'id:' line in $ManifestPath."
}

function Get-ManifestDependencyIds {
    param([string]$ManifestPath)
    $text = Get-Content -Raw -LiteralPath $ManifestPath
    $ids = New-Object 'System.Collections.Generic.List[string]'
    $block = [regex]::Match($text, "(?ms)^dependencies:[ \t]*\r?\n(?<entries>(?:^-.*\r?\n(?:^[ \t]+.*\r?\n)*)*)")
    if (-not $block.Success) {
        return $ids
    }
    foreach ($m in [regex]::Matches($block.Groups['entries'].Value, "id:\s*['`"](?<id>[^'`"]+)['`"]")) {
        [void]$ids.Add($m.Groups['id'].Value)
    }
    return $ids
}

function Step-Version {
    param([string]$Version, [string]$Part)

    if ($Version -notmatch '^(\d+)\.(\d+)\.(\d+)$') {
        throw "Version '$Version' is not in major.minor.patch form."
    }
    $majorN = [int]$Matches[1]
    $minorN = [int]$Matches[2]
    $patchN = [int]$Matches[3]

    switch ($Part) {
        'major' { $majorN++; $minorN = 0; $patchN = 0 }
        'minor' { $minorN++; $patchN = 0 }
        'patch' { $patchN++ }
    }

    return "$majorN.$minorN.$patchN"
}

function Update-ManifestVersion {
    param([string]$ManifestPath, [string]$Part)

    $text = Get-Content -Raw -LiteralPath $ManifestPath
    if ($text -notmatch "(?m)^version:\s*(['`"])(?<version>[^'`"]+)\1") {
        throw "Could not find a quoted 'version:' line in $ManifestPath."
    }
    $quote = $Matches[1]
    $oldVersion = $Matches['version']
    $newVersion = Step-Version -Version $oldVersion -Part $Part

    if ($PSCmdlet.ShouldProcess($ManifestPath, "Bump version $oldVersion -> $newVersion")) {
        $pattern = "(?m)^version:\s*$quote[^$quote]+$quote"
        $replacement = "version: $quote$newVersion$quote"
        Set-Content -LiteralPath $ManifestPath -Value ($text -replace $pattern, $replacement) -NoNewline
        Write-Host "  version: $oldVersion -> $newVersion"
    }
}

switch ($Mode) {
    'asset' {
        foreach ($dir in Get-AssetPackDirectories) {
            Write-Host "$($dir.Name):"

            if ($IncrementVersion) {
                Update-ManifestVersion -ManifestPath (Join-Path $dir.FullName 'manifest.yaml') -Part $IncrementVersion
            }

            $outputPath = Join-Path $repoRoot "$($dir.Name).mwassets"
            if ($PSCmdlet.ShouldProcess($outputPath, "Repack (asset) from $($dir.FullName)")) {
                & dotnet run --no-build --project $packerProject -- asset $dir.FullName $outputPath
                if ($LASTEXITCODE -ne 0) {
                    throw "Packing failed for $($dir.Name)."
                }
                Add-PackageSignature -PackagePath $outputPath
            }
        }
    }

    'voices' {
        $moduleDirById = @{}
        foreach ($dir in Get-ModuleDirectories -All) {
            $moduleDirById[(Get-ManifestId (Join-Path $dir.FullName 'manifest.yaml'))] = $dir.FullName
        }

        foreach ($dir in Get-VoicePackDirectories) {
            Write-Host "$($dir.Name):"

            $manifestPath = Join-Path $dir.FullName 'manifest.yaml'
            if ($IncrementVersion) {
                Update-ManifestVersion -ManifestPath $manifestPath -Part $IncrementVersion
            }

            $moduleId = Get-VoicePackModuleId $manifestPath
            if (-not $moduleDirById.ContainsKey($moduleId)) {
                throw "$($dir.Name) is for '$moduleId', but no local module directory declares that id. Coverage needs the module's source here."
            }

            $outputPath = Join-Path $repoRoot "$($dir.Name).mwvoices"
            if ($PSCmdlet.ShouldProcess($outputPath, "Repack (voices) from $($dir.FullName)")) {
                & dotnet run --no-build --project $packerProject -- voices $dir.FullName $outputPath --module $moduleDirById[$moduleId]
                if ($LASTEXITCODE -ne 0) {
                    throw "Packing failed for $($dir.Name)."
                }
                Add-PackageSignature -PackagePath $outputPath
            }
        }
    }

    'module' {
        foreach ($dir in Get-ModuleDirectories) {
            Write-Host "$($dir.Name):"
            Assert-InStepWithTemplate $dir.Name

            if ($IncrementVersion) {
                Update-ManifestVersion -ManifestPath (Join-Path $dir.FullName 'manifest.yaml') -Part $IncrementVersion
            }

            $outputPath = Join-Path $repoRoot "$($dir.Name).mwm"
            if ($PSCmdlet.ShouldProcess($outputPath, "Repack (module) from $($dir.FullName)")) {
                & dotnet run --no-build --project $packerProject -- module $dir.FullName $outputPath
                if ($LASTEXITCODE -ne 0) {
                    throw "Packing failed for $($dir.Name)."
                }
                Add-PackageSignature -PackagePath $outputPath
            }
        }
    }

    'standalone' {
        $assetPackDirs = Get-AssetPackDirectories -All
        $assetPackById = @{}
        foreach ($dir in $assetPackDirs) {
            $id = Get-ManifestId (Join-Path $dir.FullName 'manifest.yaml')
            $assetPackById[$id] = $dir.FullName
        }

        foreach ($dir in Get-ModuleDirectories) {
            Write-Host "$($dir.Name):"
            Assert-InStepWithTemplate $dir.Name

            $depIds = Get-ManifestDependencyIds (Join-Path $dir.FullName 'manifest.yaml')
            $depDirs = New-Object 'System.Collections.Generic.List[string]'
            foreach ($id in $depIds) {
                if (-not $assetPackById.ContainsKey($id)) {
                    throw "$($dir.Name) depends on '$id', but no local asset-pack directory declares that id. Standalone packing needs the dependency's source here."
                }
                [void]$depDirs.Add($assetPackById[$id])
            }

            if ($depDirs.Count -eq 0) {
                Write-Warning "$($dir.Name) has no asset-pack dependencies — packing standard 'module' mode instead."
                $outputPath = Join-Path $repoRoot "$($dir.Name).mwm"
                if ($PSCmdlet.ShouldProcess($outputPath, "Repack (module) from $($dir.FullName)")) {
                    & dotnet run --no-build --project $packerProject -- module $dir.FullName $outputPath
                    if ($LASTEXITCODE -ne 0) {
                        throw "Packing failed for $($dir.Name)."
                    }
                }
                continue
            }

            $outputPath = Join-Path $repoRoot "$($dir.Name).standalone.mwm"
            if ($PSCmdlet.ShouldProcess($outputPath, "Repack (standalone) from $($dir.FullName) + $($depDirs -join ', ')")) {
                & dotnet run --no-build --project $packerProject -- standalone $dir.FullName $outputPath @depDirs
                if ($LASTEXITCODE -ne 0) {
                    throw "Standalone packing failed for $($dir.Name)."
                }
                Add-PackageSignature -PackagePath $outputPath
            }
        }
    }
}
