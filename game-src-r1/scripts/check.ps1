$ErrorActionPreference = "Continue"
$root = Split-Path -Parent $PSScriptRoot
$godot = (Get-Content "$root/scripts/godot_exe.txt" -Raw).Trim()
$fail = New-Object System.Collections.Generic.List[string]

function RelPath([string]$p) { return ($p.Substring($root.Length + 1) -replace '\\', '/') }
function ReadText([string]$p) { $t = Get-Content $p -Raw -Encoding UTF8; if ($null -eq $t) { return "" }; return $t }

$gdFiles = @(Get-ChildItem "$root/src" -Recurse -Filter *.gd -ErrorAction SilentlyContinue)

if ($gdFiles.Count -gt 0) {
    $runner = Join-Path $root "scripts/tools/zz_parse_check.gd"
    $items = ($gdFiles | ForEach-Object { '        "res://' + (RelPath $_.FullName) + '",' }) -join "`n"
    $gd = @"
extends SceneTree

func _initialize() -> void:
    var paths := [
$items
    ]
    for p in paths:
        var s = load(p)
        if s == null or not s.can_instantiate():
            print("PARSE " + p.trim_prefix("res://"))
    print("PARSE RUNNER DONE")
    quit(0)
"@
    $utf8 = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText($runner, $gd, $utf8)
    try {
        $out = & $godot --headless --path $root --script "res://scripts/tools/zz_parse_check.gd" 2>&1
        $done = $false
        foreach ($line in @($out)) {
            $text = "$line".Trim()
            if ($text -eq "PARSE RUNNER DONE") { $done = $true }
            elseif ($text.StartsWith("PARSE ")) { $fail.Add($text) }
        }
        if (-not $done) { $fail.Add("PARSE runner") }
    } finally {
        Remove-Item -LiteralPath $runner -Force -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath ($runner + ".uid") -Force -ErrorAction SilentlyContinue
    }
}

$allowed = @("0", "1", "0.0", "1.0")
foreach ($f in $gdFiles) {
    $lines = @(Get-Content $f.FullName -Encoding UTF8)
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $code = [regex]::Replace([string]$lines[$i], '"[^"]*"', '""')
        $code = [regex]::Replace($code, "'[^']*'", "''")
        $hash = $code.IndexOf('#')
        if ($hash -ge 0) { $code = $code.Substring(0, $hash) }
        foreach ($m in [regex]::Matches($code, '(?<![\w.])\d+(\.\d+)?(?![\w.])')) {
            if ($allowed -notcontains $m.Value) { $fail.Add("NUMBER " + (RelPath $f.FullName) + ":" + ($i + 1) + " " + $m.Value) }
        }
    }
}

$net = @("HTTPRequest", "HTTPClient", "WebSocketPeer", "StreamPeerTCP", "TCPServer", "PacketPeerUDP", "ENetMultiplayerPeer", "http://", "https://")
foreach ($f in $gdFiles) {
    $rel = RelPath $f.FullName
    $text = ReadText $f.FullName
    foreach ($p in $net) { if ($text.Contains($p)) { $fail.Add("NETWORK " + $rel + " " + $p) } }
    if (-not $rel.StartsWith("src/voice/") -and ($text.Contains("OS.execute") -or $text.Contains("OS.create_process"))) { $fail.Add("PROCESS " + $rel) }
    if (-not $rel.StartsWith("src/core/") -and $text.Contains("set_flag(")) { $fail.Add("FLAG " + $rel) }
}

$maxLocal = (ReadText "$root/data/config/look.json" | ConvertFrom-Json).max_local_lights
$scenes = @(Get-ChildItem "$root/scenes", "$root/src" -Recurse -Filter *.tscn -ErrorAction SilentlyContinue)
foreach ($s in $scenes) {
    $t = ReadText $s.FullName
    $dir = ([regex]::Matches($t, 'type="DirectionalLight3D"')).Count
    $loc = ([regex]::Matches($t, 'type="(OmniLight3D|SpotLight3D)"')).Count
    $lamp = [regex]::Match($t, '\[ext_resource[^\]]*path="res://src/world/status_lamp.tscn"[^\]]*id="([^"]+)"')
    if ($lamp.Success) { $loc += ([regex]::Matches($t, 'instance=ExtResource\("' + [regex]::Escape($lamp.Groups[1].Value) + '"\)')).Count }
    if ($dir -gt 1) { $fail.Add("LIGHTS directional " + $dir + " " + (RelPath $s.FullName)) }
    if ($loc -gt $maxLocal) { $fail.Add("LIGHTS local " + $loc + " " + (RelPath $s.FullName)) }
}

$manifest = ""
if (Test-Path "$root/ASSET_MANIFEST.md") { $manifest = ReadText "$root/ASSET_MANIFEST.md" }
foreach ($d in @(Get-ChildItem "$root/assets/third_party", "$root/tools/stt" -Directory -ErrorAction SilentlyContinue)) {
    if (@(Get-ChildItem $d.FullName -Filter "LICENSE*" -File).Count -eq 0) { $fail.Add("ASSET no LICENSE " + $d.Name) }
    if (-not $manifest.Contains($d.Name)) { $fail.Add("ASSET not in manifest " + $d.Name) }
}

foreach ($j in @(Get-ChildItem "$root/data" -Recurse -Filter *.json -ErrorAction SilentlyContinue)) {
    try { $null = ReadText $j.FullName | ConvertFrom-Json -ErrorAction Stop } catch { $fail.Add("JSON " + (RelPath $j.FullName)) }
}

if ($fail.Count -eq 0) { Write-Output "CHECK OK"; exit 0 }
foreach ($x in $fail) { Write-Output $x }
Write-Output ("CHECK FAILED " + $fail.Count)
exit 1