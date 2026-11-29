param([Parameter(Mandatory = $true)][string]$Scene)
$ErrorActionPreference = "Continue"
$root = Split-Path -Parent $PSScriptRoot
$godot = (Get-Content "$root/scripts/godot_exe.txt" -Raw).Trim()
& $godot --headless --path $root --script res://scripts/tools/build_scene.gd -- $Scene
exit $LASTEXITCODE