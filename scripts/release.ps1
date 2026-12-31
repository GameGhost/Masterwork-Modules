<#
.SYNOPSIS
    Packs, signs and checks everything a content release publishes: every package and the catalog.
    Publishes nothing.

.DESCRIPTION
    Runs the play check on every module, then packs every module, asset pack and voice pack with
    scripts/repack.ps1, signed, and builds and signs the catalog that lists them. Everything lands in one
    folder:

        <Out>\*.mwm, *.mwassets, *.mwvoices   the release's files
        <Out>\SHA256SUMS.txt                  their checksums
        <Out>\catalog\                        what replaces .catalog\ to publish

    Each package and the catalog must verify as signed by the publisher the app pins, or the script
    fails. The catalog is kept out of .catalog\ because pushing that folder publishes it: publish as
    docs/release.md in the Masterwork repo describes, packages first.

    Run it yourself, in a terminal no agent shares: it asks for the signing password. The Masterwork
    repo's scripts/release.ps1 runs this one along with the app builds, and asks for every password at
    once.

.PARAMETER Tag
    The release tag, such as v1.0.0. It becomes part of every download address in the catalog, so the
    GitHub release has to use exactly this tag.

.PARAMETER Out
    Where to write. Defaults to artifacts\modules-<Tag> in the Masterwork repo, which git ignores.

.PARAMETER SignWith
    The signing certificate. Defaults to masterwork-signing.pfx at this repo's root. The password comes
    from MASTERWORK_SIGNING_PASSWORD, or is asked for.

.PARAMETER Thumbprint
    The signer every file must verify as. Defaults to the one the My Father's Work app pins.

.PARAMETER CodeRepoPath
    Path to the Masterwork code repo. Defaults to the sibling-repo layout ('..\Masterwork').

.EXAMPLE
    .\scripts\release.ps1 v1.0.0
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0)]
    [ValidatePattern('^v\d+\.\d+\.\d+$')]
    [string]$Tag,

    [string]$Out,

    [string]$SignWith = (Join-Path $PSScriptRoot '..' 'masterwork-signing.pfx'),

    [string]$Thumbprint,

    [string]$CodeRepoPath = (Join-Path $PSScriptRoot '..' '..' 'Masterwork')
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$CodeRepoPath = (Resolve-Path $CodeRepoPath).Path
$SignWith = (Resolve-Path $SignWith).Path
$packerProject = Join-Path $CodeRepoPath 'src' 'Masterwork.ModulePacker'
if (-not $Out) { $Out = Join-Path $CodeRepoPath 'artifacts' "modules-$Tag" }

# The order players see the scenarios in. The rest are never listed on their own.
$scenarios = 'cost-of-disease', 'fear-of-the-unknown', 'a-time-of-war'
$catalogTitle = "My Father's Work — Official Content"

if (-not $Thumbprint) {
    $theme = Get-Content -Raw (Join-Path $CodeRepoPath 'src' 'Masterwork.App.Theme.MyFathersWork' 'MyFathersWorkTheme.cs')
    if ($theme -notmatch 'PublisherThumbprint = "([0-9A-F]{64})"') { throw 'PublisherThumbprint not found in MyFathersWorkTheme.cs.' }
    $Thumbprint = $Matches[1]
}

function Invoke-Packer {
    $output = & dotnet run --no-build --project $packerProject -- @args
    if ($LASTEXITCODE -ne 0) { throw "ModulePacker $($args[0]) failed:`n$($output -join "`n")" }
    $output
}

# 'verify' passes an unsigned file, so the outcome itself is what counts.
function Assert-Signed([string]$Command, [string]$Path) {
    $output = (Invoke-Packer $Command $Path) -join "`n"
    if ($output -notmatch ': Valid\b' -or $output -notmatch "Thumbprint: $Thumbprint\b") {
        throw "$Path isn't validly signed by $Thumbprint.`n$output"
    }
    Write-Host "  signed: $(Split-Path $Path -Leaf)"
}

# Only ever an earlier run's folder is cleared.
if ((Test-Path $Out) -and (Get-ChildItem $Out) -and -not (Test-Path (Join-Path $Out 'catalog'))) {
    throw "$Out holds something else. Pass another -Out."
}

$changes = & git -C $repoRoot status --porcelain
if ($LASTEXITCODE -ne 0) { throw "git status failed in $repoRoot." }
if ($changes) { throw "Uncommitted changes would go into the release:`n$($changes -join "`n")" }

$askedForPassword = -not $env:MASTERWORK_SIGNING_PASSWORD
if ($askedForPassword) {
    $secure = Read-Host -Prompt "Password for $(Split-Path $SignWith -Leaf)" -AsSecureString
    $env:MASTERWORK_SIGNING_PASSWORD = [System.Net.NetworkCredential]::new('', $secure).Password
}

try {
    # Before anything is packed: a wrong password or certificate fails here.
    $certificate = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new($SignWith, $env:MASTERWORK_SIGNING_PASSWORD, 'EphemeralKeySet')
    try { $actual = $certificate.GetCertHashString('SHA256') } finally { $certificate.Dispose() }
    if ($actual -ne $Thumbprint) { throw "$SignWith isn't the certificate the app pins ($Thumbprint)." }

    Write-Host 'Playing every module (passage tests and random walks)...'
    & dotnet run -c Release --disable-build-servers --project $packerProject -- playcheck $repoRoot
    if ($LASTEXITCODE -ne 0) { throw 'The play check failed.' }

    foreach ($mode in 'module', 'asset', 'voices') {
        & (Join-Path $PSScriptRoot 'repack.ps1') -Mode $mode -SignWith $SignWith -CodeRepoPath $CodeRepoPath
    }

    if (Test-Path $Out) { Remove-Item $Out -Recurse -Force }
    $catalog = Join-Path $Out 'catalog' 'catalog.json'
    New-Item -ItemType Directory (Split-Path $catalog) | Out-Null

    $packages = foreach ($manifest in Get-ChildItem $repoRoot -Directory | ForEach-Object { Join-Path $_.FullName 'manifest.yaml' } | Where-Object { Test-Path $_ }) {
        $type = (Get-Content -Raw $manifest) -match "(?m)^type:\s*['`"]([^'`"]+)" ? $Matches[1] : 'module'
        $extension = @{ module = '.mwm'; assets = '.mwassets'; voices = '.mwvoices' }[$type]
        Copy-Item (Join-Path $repoRoot "$(Split-Path (Split-Path $manifest) -Leaf)$extension") $Out -PassThru
    }

    Write-Host 'Checking the packages:'
    foreach ($package in $packages) { Assert-Signed 'verify' $package.FullName }

    # The template is released for authors, but isn't playable, so the app doesn't list it.
    $listed = @($scenarios | ForEach-Object { Join-Path $Out "$_.mwm" }) + @($packages | Where-Object Extension -ne '.mwm' | ForEach-Object FullName)
    Invoke-Packer catalog $catalog $catalogTitle $Tag @listed | Out-Host
    Invoke-Packer signfile $catalog $SignWith env:MASTERWORK_SIGNING_PASSWORD | Out-Null
    Write-Host 'Checking the catalog:'
    Assert-Signed 'verifyfile' $catalog
}
finally {
    if ($askedForPassword) { Remove-Item env:MASTERWORK_SIGNING_PASSWORD -ErrorAction SilentlyContinue }
}

Get-ChildItem $Out -File | Sort-Object Name | ForEach-Object {
    "$((Get-FileHash $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant())  $($_.Name)"
} | Set-Content (Join-Path $Out 'SHA256SUMS.txt') -Encoding ascii

Write-Host "Content $Tag is in $Out. Nothing is published." -ForegroundColor Cyan
