# Task
Release / Phase / Story / Task: R1 / P1 الأساس (M0) / S1 النافذة الأولى / T04 فاحص القواعد check.ps1
Goal (سطر واحد): اكتب `scripts/check.ps1` الذي يفشل عند أي خرق للقواعد الثمانية، وأثبت أنه يفشل على `var x = 42`.
Why (سطران من خبرة اللعبة أو Godot أو تعلم اللغة، جاهزان، بلا روابط خارجية):
النموذج الضعيف يُقيَّد بالآلة لا بالوعظ؛ فاحص يرفض رقماً سحرياً أو طلب شبكة يوقف الخطأ قبل أن يصير عادة.
فاحص لم يُرَ يفشل مرة لا يُوثق به؛ لذلك يُختبر على ملف مخالف عمداً ثم يُحذف الملف.

Read only:
- docs/canon/00_SCOPE.md
- docs/canon/NOW.md
Edit only:
- scripts/check.ps1 (جديد)
- src/core/zz_check_probe.gd (مؤقت، يُحذف في الخطوة 5)
Do not open:
- World Design Document
- أي إصدار أو قصة غير هذه
- docs/story.md، docs/canon/06_RELEASES.md، وبقية docs/canon/tasks/

Facts you must not change:
- الفحوص الثمانية: تحليل GDScript؛ أرقام في `src/**/*.gd` غير `0` `1` `-1` `0.0` `1.0` `-1.0`؛ الشبكة (`HTTPRequest` `HTTPClient` `WebSocketPeer` `StreamPeerTCP` `TCPServer` `PacketPeerUDP` `ENetMultiplayerPeer` `http://` `https://`)؛ `OS.execute` أو `OS.create_process` خارج `src/voice/`؛ `set_flag(` خارج `src/core/`؛ أكثر من `DirectionalLight3D` واحد في مشهد، أو أكثر من `max_local_lights` من `OmniLight3D`/`SpotLight3D`/نسخ `status_lamp.tscn`؛ مجلد في `assets/third_party/` أو `tools/stt/` بلا `LICENSE` أو بلا ذكر في `ASSET_MANIFEST.md`؛ JSON غير صالح في `data/`.
- الناتج عند النجاح سطر واحد: `CHECK OK`، ورمز خروج 0. عند الفشل: سطر لكل مخالفة ثم `CHECK FAILED <n>`، ورمز خروج 1.

Steps:
1. أنشئ `scripts/check.ps1` بهذا النص حرفياً:
```powershell
$ErrorActionPreference = "Continue"
$root = Split-Path -Parent $PSScriptRoot
$godot = (Get-Content "$root/scripts/godot_exe.txt" -Raw).Trim()
$fail = New-Object System.Collections.Generic.List[string]

function RelPath([string]$p) { return ($p.Substring($root.Length + 1) -replace '\\', '/') }
function ReadText([string]$p) { $t = Get-Content $p -Raw -Encoding UTF8; if ($null -eq $t) { return "" }; return $t }

$gdFiles = @(Get-ChildItem "$root/src" -Recurse -Filter *.gd -ErrorAction SilentlyContinue)

foreach ($f in $gdFiles) {
    $null = & $godot --headless --path $root --check-only --script ("res://" + (RelPath $f.FullName)) 2>&1
    if ($LASTEXITCODE -ne 0) { $fail.Add("PARSE " + (RelPath $f.FullName)) }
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
```
2. شغّل `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/check.ps1`. يجب أن يطبع `CHECK OK`.
3. أنشئ `src/core/zz_check_probe.gd` بسطرين: `extends Node` ثم `var x = 42`.
4. شغّل `check.ps1` مرة أخرى. يجب أن يطبع سطراً فيه `NUMBER src/core/zz_check_probe.gd:2 42` ثم `CHECK FAILED 1`، ورمز خروج 1.
5. احذف `src/core/zz_check_probe.gd`. شغّل `check.ps1` ثالثة: `CHECK OK`.

Done when:
- الأمر: `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/check.ps1; echo $LASTEXITCODE`
- الناتج المتوقع: `CHECK OK` ثم `0`، بعد أن شوهد `CHECK FAILED 1` في الخطوة 4.
- ما يمر: `scripts/test.ps1` ما زال يطبع `FAILED 0`.

Stop if:
- ملف مفقود، قرار [OPEN]، أو تعارض. اكتب docs/canon/BLOCKED.md بالمعرّف وتوقف.
- الخطوة 2 تطبع مخالفة في ملف لم تكتبه أنت (أبلغ بها، لا تصلح الملف).
- الخطوة 4 لا تفشل.
- لا تصلح التصميم. لا تبدأ التاسك التالي.

Report:
ما نُفّذ، الأمر الذي اشتغل وناتجه، ما لم يُختبر.
انسخ ناتج الخطوات 2 و4 و5 حرفياً.
