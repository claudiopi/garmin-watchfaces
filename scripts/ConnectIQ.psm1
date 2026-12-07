# Helpers shared by check.ps1 and release.ps1: where the SDK and its tools are, the key, a face's devices.

function Get-Sdk {
    if ($env:CIQ_SDK) { return $env:CIQ_SDK }
    $roots = @("$env:APPDATA/Garmin/ConnectIQ", "$HOME/.Garmin/ConnectIQ", "$HOME/Library/Application Support/Garmin/ConnectIQ")
    foreach ($r in $roots) {
        $cfg = Join-Path $r 'current-sdk.cfg'
        if (Test-Path $cfg) { return (Get-Content $cfg -Raw).Trim() }
    }
    throw 'Connect IQ SDK not found: install it with the SDK Manager or set CIQ_SDK.'
}

function Get-Tool([string]$sdk, [string]$name) {
    $exe = if ($IsWindows) { "$name.bat" } else { $name }
    return Join-Path $sdk "bin/$exe"
}

function Get-Key([string]$root) {
    $key = Join-Path $root 'developer_key.der'
    if (-not (Test-Path $key)) { throw "Missing $key (see CONTRIBUTING.md to create one)." }
    return $key
}

function Get-Devices([string]$face) {
    [xml]$manifest = Get-Content (Join-Path $face 'manifest.xml')
    $ns = @{ iq = 'http://www.garmin.com/xml/connectiq' }
    return (Select-Xml -Xml $manifest -XPath '//iq:product/@id' -Namespace $ns).Node.Value
}

function Get-FaceVersion([string]$face) {
    [xml]$manifest = Get-Content (Join-Path $face 'manifest.xml')
    $ns = @{ iq = 'http://www.garmin.com/xml/connectiq' }
    return (Select-Xml -Xml $manifest -XPath '//iq:application/@version' -Namespace $ns).Node.Value
}

Export-ModuleMember -Function Get-Sdk, Get-Tool, Get-Key, Get-Devices, Get-FaceVersion
