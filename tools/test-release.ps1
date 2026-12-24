param([string]$GodotPath=$env:GODOT_BIN,[string]$Exe,[switch]$Capture,[string]$TestProfile)
$ErrorActionPreference='Stop'
$Root=Split-Path -Parent $PSScriptRoot
if (!$GodotPath) { $GodotPath=Join-Path $Root '.sdk/Godot_v4.8-stable_win64_console.exe' }
$version=(Select-String -LiteralPath (Join-Path $Root 'game/project.godot') -Pattern '^config/version="([0-9.]+)"').Matches[0].Groups[1].Value
if (!$Exe) { throw 'Pass -Exe with the newly exported executable' }
$work=Join-Path $Root ('.work/qa-'+[Guid]::NewGuid().ToString('N'))
$dir=Join-Path $work 'Kiểm tra bản sạch'
New-Item -Path $dir -ItemType Directory | Out-Null
Copy-Item -LiteralPath $Exe -Destination $dir
$sourceHash=(Get-FileHash -LiteralPath $Exe -Algorithm SHA256).Hash
$copyHash=(Get-FileHash -LiteralPath (Join-Path $dir 'RiftRiders.exe') -Algorithm SHA256).Hash
if ($sourceHash -ne $copyHash) { throw 'Incorrect test binary' }
Write-Host "SHA256 source=$sourceHash copy=$copyHash"
Write-Host "QA folder $work Capture=$Capture"
$old=$env:APPDATA
$env:APPDATA=$work
$profile=Join-Path $work 'RiftRiders'
try {
    & $GodotPath --headless --path (Join-Path $Root game) --script res://tests/trace.gd
    if ($LASTEXITCODE) { throw 'Invalid trace' }
    $trace=Join-Path $profile 'input.tsv'
    if (!$Capture) {
        $lines=Get-Content -LiteralPath $trace | Where-Object { $_ -notmatch '\sF12\s' }
        $lines | Set-Content -LiteralPath $trace -Encoding ascii
    }
    Copy-Item -LiteralPath $trace -Destination (Join-Path $work 'race.tsv')
    if ($TestProfile) { Copy-Item -LiteralPath $TestProfile -Destination (Join-Path $profile 'profile.cfg') }
    Push-Location -LiteralPath $dir
    try {
        & .\RiftRiders.exe --quit-after 33000 -- --play-input --metrics | Out-File -LiteralPath (Join-Path $work 'runtime.txt') -Encoding utf8
        if ($LASTEXITCODE) { throw 'Game crashed' }
        $csv=Join-Path $profile 'metrics.csv'
        Copy-Item -LiteralPath $csv -Destination (Join-Path $work race.csv)
        if ($Capture -and @(Get-ChildItem -LiteralPath $profile -Filter '*.png').Count -ne 10) { throw 'Expected 10 captures' }
        $frames=Import-Csv -LiteralPath $csv
        $result=$frames | Where-Object mode -eq 'results' | Select-Object -First 1
        if (!(Select-String -LiteralPath (Join-Path $profile 'logs/godot.log') -SimpleMatch "Rift Riders $version ready")) { throw 'Wrong runtime version' }
        if (!$Capture -and (Get-ChildItem -LiteralPath $profile -Filter '*.png')) { throw 'Unwanted screenshot' }
        if ($Capture -and !(Get-ChildItem -LiteralPath $profile -Filter 'results-*.png')) { throw 'Missing result screenshot' }
        if ($TestProfile -and [double]$frames[0].record -ne 98.125) { throw 'Old profile not read' }
        if (!$result -or [double]$result.record -le 0) { throw 'No result' }
        if (!($frames | Where-Object { $_.mode -eq 'pause' -and [double]$_.time -gt 0 })) { throw 'Pause not observed' }
        if (!($frames | Where-Object { $_.mode -eq 'count' -and [int]$_.frame_id -gt [int]$result.frame_id -and [double]$_.time -eq 0 })) { throw 'Restart failed' }
        Write-Host "Finished $($result.record) rank $($result.rank) falls $($result.falls)"
        $keys=Join-Path $profile 'input.tsv'
        @("title`t35`tF11`t1","title`t35`tF11`t0","title`t70`tF11`t1","title`t70`tF11`t0","title`t120`tEscape`t1","title`t120`tEscape`t0","title`t130`tEnter`t1","title`t130`tEnter`t0") | Set-Content -Encoding ascii -LiteralPath $keys
        & .\RiftRiders.exe --quit-after 1000 -- --play-input --metrics | Out-Null
        $reloaded=Import-Csv -LiteralPath $csv | Select-Object -First 1
        if ([math]::Abs([double]$reloaded.record-[double]$result.record) -gt 0.001) { throw 'Record not restored' }
        if ($LASTEXITCODE) { throw 'Reopen failed' }
        if ($TestProfile) {
            $cfg=Get-Content -LiteralPath (Join-Path $profile 'profile.cfg') -Raw
            if ($cfg -notmatch '"kick_l": 75' -or $cfg -notmatch 'volume=4') { throw 'Profile settings changed' }
        }
        Write-Host "Record $($reloaded.record) restored, test folder $work"
        if ((Get-ChildItem -LiteralPath $dir).Count -ne 1) { throw 'Unexpected runtime files' }
        if (Select-String -Path "$profile/logs/*.log" -Pattern 'ERROR:|SCRIPT ERROR:') { throw 'Runtime error' }
    } finally { Pop-Location }
} finally { $env:APPDATA=$old }
