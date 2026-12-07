<#
.SYNOPSIS
    Builds a face for every device of its manifest, plus the .iq package for the Connect IQ Store, into dist/.
    With -Publish, creates the GitHub Release for the tag with those files.

.PARAMETER Tag
    <face>-v<version>, for example wabi-v1.0.0. The version must match the face's manifest.

.PARAMETER Publish
    Create the GitHub Release (needs the gh CLI, signed in). Notes come from docs/releases/<tag>.md.
#>
param(
    [Parameter(Mandatory)][string]$Tag,
    [switch]$Publish
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ConnectIQ.psm1') -Force
$Root = Split-Path -Parent $PSScriptRoot

if ($Tag -notmatch '^(?<face>[a-z0-9-]+)-v(?<version>\d+\.\d+\.\d+)$') { throw "Tag '$Tag' must look like wabi-v1.0.0." }
$name = $Matches.face
$version = $Matches.version
$face = Join-Path $Root "faces/$name"
if (-not (Test-Path $face)) { throw "No face '$name' in faces/." }
$manifestVersion = Get-FaceVersion $face
if ($manifestVersion -ne $version) { throw "The tag says $version but faces/$name/manifest.xml says $manifestVersion." }

$notes = Join-Path $Root "docs/releases/$Tag.md"
if ($Publish -and -not (Test-Path $notes)) { throw "Write the release notes first: docs/releases/$Tag.md" }

$sdk = Get-Sdk
$key = Get-Key $Root
$title = [cultureinfo]::InvariantCulture.TextInfo.ToTitleCase($name)
$dist = Join-Path $Root 'dist'
Remove-Item $dist -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory $dist | Out-Null
$jungle = Join-Path $face 'monkey.jungle'

$files = @()
foreach ($device in Get-Devices $face) {
    $out = Join-Path $dist "$title-$device.prg"
    $log = & (Get-Tool $sdk 'monkeyc') -f $jungle -d $device -o $out -y $key -l 3 -r 2>&1
    if (-not (($log -join "`n") -match 'BUILD SUCCESSFUL')) { throw "Build failed for ${device}:`n$($log -join "`n")" }
    Remove-Item "$out.debug.xml" -ErrorAction SilentlyContinue
    $files += $out
}
$iq = Join-Path $dist "$title.iq"
$log = & (Get-Tool $sdk 'monkeyc') -e -f $jungle -o $iq -y $key -l 3 -r 2>&1
if (-not (($log -join "`n") -match 'BUILD SUCCESSFUL')) { throw "Package failed:`n$($log -join "`n")" }
$files += $iq
$files | ForEach-Object { Write-Host "Built $([IO.Path]::GetRelativePath($Root, $_))" }

if ($Publish) {
    gh release create $Tag @files --title "$title $version" --notes-file $notes --verify-tag
    if ($LASTEXITCODE -ne 0) { throw 'gh release create failed.' }
}
