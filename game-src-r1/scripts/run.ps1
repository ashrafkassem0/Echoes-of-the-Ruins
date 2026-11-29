param([string]$Scene = "", [string]$Beat = "", [switch]$Perf)
$root = Split-Path -Parent $PSScriptRoot
$godot = (Get-Content "$root/scripts/godot_exe.txt" -Raw).Trim()
$cmd = @("--path", $root)
if ($Scene -ne "") { $cmd += "res://scenes/$Scene.tscn" }
$user = @()
if ($Beat -ne "") { $user += "--beat=$Beat" }
if ($Perf) { $user += "--perf-probe" }
if ($user.Count -gt 0) { $cmd += "--"; $cmd += $user }
& $godot @cmd
exit $LASTEXITCODE