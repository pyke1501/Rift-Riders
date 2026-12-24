param([Parameter(Mandatory)][string]$Exe)
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
$dir=Join-Path $root ('.work/key-'+[Guid]::NewGuid().ToString('N'))
$clean=Join-Path $dir 'Đua thử phím'
$profile=Join-Path $dir 'RiftRiders'
New-Item -ItemType Directory -Path $clean,$profile | Out-Null
Copy-Item -LiteralPath $Exe -Destination $clean
$hash=(Get-FileHash -LiteralPath $Exe).Hash
if ((Get-FileHash -LiteralPath (Join-Path $clean 'RiftRiders.exe')).Hash -ne $hash) {throw 'Hash mismatch'}
Write-Host "Confirmed SHA256 $hash in $dir"
# Pause before first queued U reaches a physics tick. Release while paused.
@"
title 40 Enter 1
title 40 Enter 0
run 0 W 1
run 47 U 1
run 47 Escape 1
run 47 Escape 0
pause 5 U 0
pause 7 W 0
pause 60 Enter 1
pause 60 Enter 0
run 0 W 1
run 0 U 1
run 19 F12 1
run 19 F12 0
run 65 U 0
run 66 W 0
run 75 Escape 1
run 75 Escape 0
pause 10 Up 1
pause 10 Up 0
pause 21 Enter 1
pause 21 Enter 0
"@ -replace ' ',"`t" | Set-Content -LiteralPath (Join-Path $profile 'input.tsv') -Encoding ascii
$old=$env:APPDATA
$env:APPDATA=$dir
Push-Location -LiteralPath $clean
try {
    & .\RiftRiders.exe --quit-after 2200 -- --play-input --metrics | Out-Null
    if ($LASTEXITCODE) { throw 'Unexpected exit' }
    $frames=Import-Csv -LiteralPath (Join-Path $profile 'metrics.csv')
    $first=$frames | Where-Object mode -eq 'pause' | Select-Object -First 1
    $last=$frames | Where-Object mode -eq 'pause' | Select-Object -Last 1
    Write-Host "Pause $($first.time) hits=$($first.hits) final $($last.time) hits=$($last.hits)"
    if (!$first -or !$last -or $first.hits -ne '0' -or $last.hits -ne '1') { throw 'First U regression' }
} finally {
    Pop-Location
    $env:APPDATA=$old
}
