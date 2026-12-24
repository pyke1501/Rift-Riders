[CmdletBinding()]
param([string]$GodotPath=$env:GODOT_BIN)
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
$game=Join-Path $root 'game'
if (!$GodotPath) { $GodotPath=Join-Path $root '.sdk/Godot_v4.8-stable_win64_console.exe' }
$GodotPath=(Resolve-Path -LiteralPath $GodotPath).Path
$work=Join-Path $root ('.work/012/tests-'+[Guid]::NewGuid().ToString('N'))
New-Item -Path $work -ItemType Directory -Force | Out-Null
$old=$env:APPDATA
# Keep this ordering. Trace writes input.tsv for windows_012 in the isolated profile.
$steps=[ordered]@{
    'import'='Godot Engine v4.8.stable'
    'run_all'='Failures 0'
    'regression_011'='Regression checks=1247 failures=0'
    'trace'='Trace 5453 ticks'
    'pause_011'='first new U pending = -2'
    'audit_011'='punches=774 kick_only=250 bad_punch=0'
    'stats_011'='Sector stats'
    'route_check'='Window ends'
    'duel'='Duel failures=0'
    'mount_probe'='hidden ticks: 0'
    'recovery_check'='Recovery failures 0'
    'recovery_demo'='Demo complete, two recoveries'
    'fleet_012'='Fleet failures=0'
    'impact_012'='Impact failures=0'
    'windows_012'='Races 27 delay trials 798 failures 0'
    'crest_012'='Sight samples 288'
    'scene'='Rift Riders 0.1.2 ready'
}
try {
    $env:APPDATA=$work
    foreach ($name in $steps.Keys) {
        $params=@('--headless','--path',$game)
        if ($name -eq 'import') { $params+='--import' }
        elseif ($name -eq 'scene') { $params+=@('--quit-after','8') }
        else { $params+=@('--script',"res://tests/$name.gd",'--','--left-kick') }
        $output=& $GodotPath @params 2>&1
        $code=$LASTEXITCODE
        $file=Join-Path $work "$name.txt"
        $output | Out-File -LiteralPath $file -Encoding utf8
        $result=$output -join [Environment]::NewLine
        if ($code -ne 0 -or $result -match '(?im)ERROR:|^FAIL |SCRIPT ERROR' -or !$result.Contains($steps[$name])) {
            throw "Failure or incomplete output ($code), see $file"
        }
        if ($name -eq 'trace' -and $result -notmatch 'Trace 5453 ticks 91[.]050[0-9]+ hits 0 falls 0 rank 3') { throw 'Unexpected trace' }
        if ($name -eq 'run_all' -and ([regex]::Matches($result,'T08 \d+ done=6')).Count -ne 5) { throw 'Incomplete T08 seeds' }
        Write-Host "$name exit=$code $($steps[$name])"
    }
    Write-Host "All steps passed $work"
} finally { $env:APPDATA=$old }
