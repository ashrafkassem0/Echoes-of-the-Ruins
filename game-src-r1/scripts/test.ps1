$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$godot = (Get-Content "$root/scripts/godot_exe.txt" -Raw).Trim()
& $godot --headless --path $root res://tests/run_tests.tscn
exit $LASTEXITCODE