$ErrorActionPreference = "Continue"
$root = Split-Path -Parent $PSScriptRoot
$godot = (Get-Content "$root/scripts/godot_exe.txt" -Raw).Trim()
$outDir = Join-Path $root "build/windows"
New-Item -ItemType Directory -Force $outDir | Out-Null
& $godot --headless --path $root --export-debug "Windows Desktop" "$outDir/EchoesOfTheRuins.exe"
$code = $LASTEXITCODE
if ($code -ne 0) { exit $code }
$voice = Get-Content (Join-Path $root "data/config/voice.json") -Raw | ConvertFrom-Json
$rel = $voice.stt_executable
if ($null -ne $rel -and "$rel" -ne "") {
    $norm = ([string]$rel).Replace("\", "/")
    $marker = "tools/stt/"
    $i = $norm.IndexOf($marker)
    if ($i -ge 0) {
        $after = $norm.Substring($i + $marker.Length)
        $name = $after.Split("/")[0]
        if ($name -ne "") {
            $src = Join-Path $root "tools/stt/$name"
            $dst = Join-Path $outDir "tools/stt/$name"
            if (Test-Path $src) {
                New-Item -ItemType Directory -Force $dst | Out-Null
                Copy-Item (Join-Path $src "*") $dst -Recurse -Force
            }
        }
    }
}
exit 0