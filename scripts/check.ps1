<#
.SYNOPSIS
    The one check: repo rules, a build for every device of every face, unit tests, the test-count
    ratchet and the tested-functions floor, for common/ and each face in faces/. Run it before every
    pull request; CI runs it too.

.PARAMETER SkipTests
    Skip the unit tests, which need the Connect IQ simulator.

.PARAMETER RulesOnly
    Only the checks that need no SDK: repo rules, the test-count ratchet and the tested-functions floor.
    CI runs this for pull requests from forks: builds and tests need the SDK's device files, behind a Garmin login.

.PARAMETER Raise
    Accept the current test count and tested-functions figure as the new baseline in tests/quality.json.
    Only when every other check passes and a person asks for it; the tested-functions floor never goes down.
#>
param(
    [switch]$SkipTests,
    [switch]$RulesOnly,
    [switch]$Raise
)

$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot 'ConnectIQ.psm1') -Force
$Root = Split-Path -Parent $PSScriptRoot
$MaxFileLines = 300
$MaxFunctionLines = 40
$MaxLineLength = 120
$QualityFile = Join-Path $Root 'tests/quality.json'
$failures = [System.Collections.Generic.List[string]]::new()
$rows = [System.Collections.Generic.List[object]]::new()

# Rules on the Monkey C sources: file size, function size, line length, no TODOs.
function Test-Rules([string]$face) {
    $files = Get-ChildItem -Path (Join-Path $face 'source'), (Join-Path $face 'test') -Filter *.mc -Recurse -ErrorAction SilentlyContinue
    $largest = 0
    foreach ($file in $files) {
        $lines = Get-Content $file.FullName
        $name = [IO.Path]::GetRelativePath($Root, $file.FullName)
        $largest = [Math]::Max($largest, $lines.Count)
        if ($lines.Count -gt $MaxFileLines) { $failures.Add("$name has $($lines.Count) lines (max $MaxFileLines)") }
        for ($i = 0; $i -lt $lines.Count; $i++) {
            if ($lines[$i].Length -gt $MaxLineLength) { $failures.Add("${name}:$($i + 1) is longer than $MaxLineLength characters") }
            if ($lines[$i] -match '\b(TODO|FIXME|XXX)\b') { $failures.Add("${name}:$($i + 1) has a TODO: open an issue instead") }
            if ($lines[$i] -match '^\s*(\([^)]*\)\s*)?((static|private|hidden|public|protected)\s+)*function\s+(\w+)') {
                $fn = $Matches[4]; $depth = 0; $started = $false
                for ($j = $i; $j -lt $lines.Count; $j++) {
                    $depth += ($lines[$j].ToCharArray() | Where-Object { $_ -eq '{' }).Count
                    $depth -= ($lines[$j].ToCharArray() | Where-Object { $_ -eq '}' }).Count
                    if ($lines[$j].Contains('{')) { $started = $true }
                    if ($started -and $depth -le 0) { break }
                }
                $length = $j - $i + 1
                if ($length -gt $MaxFunctionLines) { $failures.Add("${name}:$($i + 1) $fn has $length lines (max $MaxFunctionLines)") }
            }
        }
    }
    return $largest
}

# A part's test sources with their // comments removed, so a comment can't count as a test or a call.
function Get-TestText([string]$face) {
    $lines = Get-ChildItem (Join-Path $face 'test') -Filter *.mc -Recurse -ErrorAction SilentlyContinue | Get-Content
    return (@($lines) | ForEach-Object { $_ -replace '//.*$', '' }) -join "`n"
}

# Every test case is a (:test) function that takes the logger.
function Get-TestCount([string]$face) {
    $pattern = '\(:test\)\s*function\s+\w+\s*\(\s*\w+\s+as\s+(Test\.)?Logger'
    return ([regex]::Matches((Get-TestText $face), $pattern)).Count
}

# Public functions of the pure files listed in tests/quality.json, and how many of them a test calls: a module's
# function as Owner.fn(, a class's constructor as new Owner(, and its methods as .fn( in tests that build one.
function Get-TestedFunctions([string]$face, [string[]]$pureFiles) {
    $tests = Get-TestText $face
    $total = 0; $tested = 0; $untested = @()
    foreach ($rel in $pureFiles) {
        $owner = $null; $isClass = $false
        foreach ($line in Get-Content (Join-Path $face $rel)) {
            if ($line -match '^(module|class)\s+(\w+)') { $owner = $Matches[2]; $isClass = $Matches[1] -eq 'class'; continue }
            if (-not $owner -or $line -notmatch '^\s*(static\s+)?function\s+(\w+)') { continue }
            $fn = $Matches[2]
            $built = $tests -match "new\s+$owner\s*\("
            $hit = if (-not $isClass) { $tests -match "\b$owner\.$fn\s*\(" }
                   elseif ($fn -eq 'initialize') { $built }
                   else { $built -and ($tests -match "\.$fn\s*\(") }
            $total++
            if ($hit) { $tested++ } else { $untested += "$owner.$fn" }
        }
    }
    return @{ Tested = $tested; Total = $total; Untested = $untested }
}

function Invoke-Build([string]$sdk, [string]$face, [string]$device, [string]$out, [string[]]$extra) {
    $output = & (Get-Tool $sdk 'monkeyc') -f (Join-Path $face 'monkey.jungle') -d $device -o $out -y (Get-Key $Root) -l 3 @extra 2>&1
    $ok = ($output -join "`n") -match 'BUILD SUCCESSFUL'
    if (-not $ok) { $failures.Add("$(Split-Path -Leaf $face) does not build for ${device}:`n$($output -join "`n")") }
    return $ok
}

function Invoke-Tests([string]$sdk, [string]$face, [string]$device, [string]$work, [int]$expected) {
    $prg = Join-Path $work 'test.prg'
    if (-not (Invoke-Build $sdk $face $device $prg @('--unit-test'))) { return 'build failed' }
    if (-not (Get-Process simulator -ErrorAction SilentlyContinue)) {
        if ($IsMacOS) { throw 'Start the Connect IQ simulator (connectiq) first.' }
        Start-Process (Join-Path $sdk $(if ($IsWindows) { 'bin/simulator.exe' } else { 'bin/simulator' })) | Out-Null
        Start-Sleep -Seconds 10
    }
    $testFlag = if ($IsWindows) { '/t' } else { '-t' }
    # A simulator that just started can take a while to accept connections, longer on a CI runner.
    for ($try = 0; $try -lt 12; $try++) {
        $output = (& (Get-Tool $sdk 'monkeydo') $prg $device $testFlag 2>&1) -join "`n"
        if ($output -notmatch 'Unable to connect to simulator') { break }
        Start-Sleep -Seconds 10
    }
    if ($output -match 'PASSED \(passed=(\d+)') {
        $passed = [int]$Matches[1]
        if ($passed -ne $expected) { $failures.Add("The simulator ran $passed tests but the sources declare $expected") }
        return "$passed passed"
    }
    $failures.Add("$(Split-Path -Leaf $face) unit tests failed:`n$output")
    return 'failed'
}

$sdk = if ($RulesOnly) { $null } else { Get-Sdk }
$quality = if (Test-Path $QualityFile) { Get-Content $QualityFile -Raw | ConvertFrom-Json -AsHashtable } else { @{} }
$work = Join-Path ([IO.Path]::GetTempPath()) "garmin-watchfaces-check"
New-Item -ItemType Directory -Force $work | Out-Null

# common/ has no manifest of its own: each face builds it in and runs its tests.
$units = @(Get-Item (Join-Path $Root 'common')) + @(Get-ChildItem (Join-Path $Root 'faces') -Directory)
$commonCount = Get-TestCount (Join-Path $Root 'common')
foreach ($face in $units) {
    $name = $face.Name
    $entry = $quality[$name]
    if (-not $entry) { $failures.Add("tests/quality.json has no entry for $name"); continue }
    $largest = Test-Rules $face.FullName
    $isFace = Test-Path (Join-Path $face.FullName 'manifest.xml')
    $devices = if ($isFace) { @(Get-Devices $face.FullName) } else { @() }
    $built = if ($RulesOnly) { 0 } else {
        @($devices | Where-Object { Invoke-Build $sdk $face.FullName $_ (Join-Path $work "$name-$_.prg") @() }).Count
    }
    $tests = if (-not $isFace) { 'run by each face' }
             elseif ($RulesOnly -or $SkipTests) { 'skipped' }
             else { Invoke-Tests $sdk $face.FullName $devices[0] $work ($commonCount + (Get-TestCount $face.FullName)) }

    $count = Get-TestCount $face.FullName
    $fns = Get-TestedFunctions $face.FullName $entry.pureFiles
    if ($Raise) {
        if ($fns.Tested -lt $entry.testedFunctions) { $failures.Add("$name would lower its tested-functions floor") }
        $entry.testCount = $count
        $entry.testedFunctions = $fns.Tested
    } else {
        if ($count -ne $entry.testCount) {
            $failures.Add("$name has $count test cases but tests/quality.json says $($entry.testCount): " +
                'one behavior, one test; change the baseline with -Raise in a commit of its own')
        }
        if ($fns.Tested -lt $entry.testedFunctions) {
            $failures.Add("$name tests $($fns.Tested) pure functions, below the floor of $($entry.testedFunctions). " +
                "Untested: $($fns.Untested -join ', ')")
        }
    }
    $rows.Add([pscustomobject]@{
        Face = $name; Devices = $(if (-not $isFace) { '-' } elseif ($RulesOnly) { 'skipped' } else { "$built/$($devices.Count)" }); Tests = $tests; Cases = $count
        'Tested functions' = "$($fns.Tested)/$($fns.Total)"; 'Largest file' = "$largest lines"
    })
}

if ($Raise -and $failures.Count -eq 0) {
    $quality | ConvertTo-Json -Depth 5 | Set-Content $QualityFile -Encoding utf8NoBOM
    Write-Host "Baseline written to tests/quality.json"
}

$table = @('| Part | Devices built | Unit tests | Cases | Tested functions | Largest file |', '| --- | --- | --- | --- | --- | --- |')
$table += $rows | ForEach-Object { "| $($_.Face) | $($_.Devices) | $($_.Tests) | $($_.Cases) | $($_.'Tested functions') | $($_.'Largest file') |" }
$table | Write-Host
if ($env:GITHUB_STEP_SUMMARY) { (@('## Check') + $table) | Add-Content $env:GITHUB_STEP_SUMMARY }

if ($failures.Count -gt 0) {
    $failures | ForEach-Object { Write-Host "FAIL: $_" -ForegroundColor Red }
    exit 1
}
Write-Host 'All checks passed.' -ForegroundColor Green
exit 0
