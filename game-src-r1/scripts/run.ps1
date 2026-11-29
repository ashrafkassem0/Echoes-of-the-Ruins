param([string]$Scene = "", [string]$Beat = "")
$root = Split-Path -Parent $PSScriptRoot
$godot = (Get-Content "$root/scripts/godot_exe.txt" -Raw).Trim()
$cmd = @("--path", $root)
if ($Scene -ne "") { $cmd += "res://scenes/$Scene.tscn" }
if ($Beat -ne "") { $cmd += @("--", "--beat=$Beat") }
& $godot @cmd
exit $LASTEXITCODE