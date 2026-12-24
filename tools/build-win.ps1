[CmdletBinding()]
param([string]$GodotPath = $env:GODOT_BIN)
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$Project = Join-Path $Root 'game'
$version = (Select-String -LiteralPath (Join-Path $Project 'project.godot') -Pattern '^config/version="([0-9.]+)"').Matches[0].Groups[1].Value
if ($version -notmatch '^0[.]1[.]2$') { throw 'Expected v0.1.2 project' }
$Dist = Join-Path $Root "dist/v$version"
$Id = [Guid]::NewGuid().ToString('N')
$Work = Join-Path $Root ".work/build-$Id"
$Stage = Join-Path $Work 'Windows-x64'
$Exe = Join-Path $Stage 'RiftRiders.exe'
$ZipName = "RiftRiders-v$version-Windows-x64.zip"
$Zip = Join-Path $Work $ZipName
New-Item -ItemType Directory -Path $Stage,$Dist -Force | Out-Null
if (!$GodotPath) {
    $GodotPath = Join-Path $Root '.sdk/Godot_v4.8-stable_win64_console.exe'
    if (!(Test-Path -LiteralPath $GodotPath)) { $GodotPath = (Get-Command godot -ErrorAction Stop).Source }
}
$GodotPath = (Resolve-Path -LiteralPath $GodotPath).Path
$Console = $GodotPath -replace '(?<!_console)\.exe$','_console.exe'
if (Test-Path -LiteralPath $Console -PathType Leaf) { $GodotPath = $Console }

function Invoke-RiftEditor([string]$StepName,[string[]]$Arguments) {
    $log = Join-Path $Work "$StepName.log"
    $output = & $GodotPath @Arguments 2>&1
    $code = $LASTEXITCODE
    $output | Out-File -LiteralPath $log -Encoding utf8
    $output | Select-String 'Godot Engine|T0[1-9]|Failures|ERROR|FAIL |\.gd:' | ForEach-Object { Write-Host $_.Line }
    if ($code -ne 0 -or ($output -match '(?i)(SCRIPT ERROR:|ERROR:|FAIL |failed to load|missing resource|not found at)')) {
        throw "Godot $StepName failed ($code). See $log"
    }
    if ($StepName -eq 'tests' -and !($output -match 'Failures 0')) { throw "Incomplete tests. See $log" }
}
Invoke-RiftEditor 'version' @('--version')
$common = @('--headless','--path',$Project)
Invoke-RiftEditor 'import' ($common + '--import')
$oldAppData = $env:APPDATA
try {
    $env:APPDATA = $Work
    Invoke-RiftEditor 'tests' ($common + @('--script','res://tests/run_all.gd'))
    foreach ($test in 'route_check','trace','pause_011','regression_011','duel','audit_011','stats_011','mount_probe','recovery_check','impact_012','fleet_012') {
        Invoke-RiftEditor $test ($common + @('--script',"res://tests/$test.gd"))
    }
    if (!(Select-String -LiteralPath (Join-Path $Work 'trace.log') -SimpleMatch 'Trace 5453 ticks 91.0507862253773 hits 0 falls 0 rank 3')) { throw 'Trace changed' }
    Invoke-RiftEditor 'scene'  ($common + @('--quit-after','8'))
} finally { $env:APPDATA = $oldAppData }
Invoke-RiftEditor 'export' ($common + @('--export-release','Windows Desktop',$Exe))
if (!(Test-Path -LiteralPath $Exe -PathType Leaf) -or (Get-Item -LiteralPath $Exe).Length -lt 1MB) { throw 'Missing or empty EXE' }
$reader = [IO.BinaryReader]::new([IO.File]::OpenRead($Exe))
try {
    if ($reader.ReadUInt16() -ne 0x5A4D) { throw 'Invalid MZ' }
    $reader.BaseStream.Position = 60
    $pe = $reader.ReadInt32()
    $reader.BaseStream.Position = $pe
    if ($reader.ReadUInt32() -ne 0x4550 -or $reader.ReadUInt16() -ne 0x8664) { throw 'Expected PE AMD64' }
    $reader.BaseStream.Position = $pe + 24
    if ($reader.ReadUInt16() -ne 0x20b) { throw 'Expected PE32+' }
    $reader.BaseStream.Position = $pe + 92
    if ($reader.ReadUInt16() -ne 2) { throw 'Expected Windows GUI subsystem' }
    $reader.BaseStream.Position = $reader.BaseStream.Length - 4
    if ($reader.ReadUInt32() -ne 0x43504447) { throw 'Embedded PCK footer missing' }
} finally { $reader.Dispose() }

$files = @('RiftRiders.exe','README_VI.md','CREDITS.md','GODOT_LICENSES.txt')
foreach ($file in $files[1..3]) { Copy-Item -LiteralPath (Join-Path $Root $file) -Destination $Stage }
Add-Type -AssemblyName System.IO.Compression.FileSystem
[IO.Compression.ZipFile]::CreateFromDirectory($Stage,$Zip)
$archive = [IO.Compression.ZipFile]::OpenRead($Zip)
try {
    if ($archive.Entries.Count -ne $files.Count) { throw 'Unexpected ZIP entries' }
    foreach ($file in $files) {
        $entry = $archive.GetEntry($file)
        if (!$entry -or !$entry.Length) { throw "Missing $file" }
        $stream = $entry.Open()
        try { $hash = (Get-FileHash -InputStream $stream -Algorithm SHA256).Hash } finally { $stream.Dispose() }
        if ($hash -ne (Get-FileHash -LiteralPath (Join-Path $Stage $file)).Hash) { throw "Corrupt ZIP entry $file" }
    }
} finally { $archive.Dispose() }
# Keep every published build intact when rebuilding.
if ((Test-Path -LiteralPath (Join-Path $Dist 'Windows-x64')) -or (Test-Path -LiteralPath (Join-Path $Dist $ZipName))) {
    $Dist = Join-Path $Dist "build-$Id"
    New-Item -ItemType Directory -Path $Dist | Out-Null
}
Copy-Item -LiteralPath $Stage -Destination $Dist -Recurse
Copy-Item -LiteralPath $Zip -Destination $Dist
Write-Host "Release $Dist"
Get-FileHash -LiteralPath (Join-Path $Dist 'Windows-x64/RiftRiders.exe'),(Join-Path $Dist $ZipName) -Algorithm SHA256 | Format-List
