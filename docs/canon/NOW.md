# Task
Release / Phase / Story / Task: R1 / P9 الدمج والاختبار البشري (M6) / S1 جلسة كاملة بلا ميكروفون / T02 بناء التوزيع
Goal (سطر واحد): أعدّ تصدير Windows Debug ينسخ مجلد STT المختار بجانب الـ exe، وأضف شاشة إسناد في القائمة، ولا تكتب `target_frame_ms` إلا إن ورد رقماً في هذه المهمة.
Why (سطران من خبرة اللعبة أو Godot أو تعلم اللغة، جاهزان، بلا روابط خارجية):
الـ pck لا يُشغَّل منه برنامج خارجي؛ التعرف ملف على القرص بجانب exe وإلا يفشل الصوت في بناء اللاعب.
ترخيص CC-BY يشترط أن يرى اللاعب الإسناد؛ وضعه في القائمة لا في ملف للمطور.

Read only:
- docs/canon/00_SCOPE.md
- docs/canon/NOW.md
- scripts/export_win.ps1
- ASSET_MANIFEST.md
- data/config/voice.json
- data/config/look.json
- src/ui/main_menu.gd
- src/ui/main_menu.tscn
Edit only:
- scripts/export_win.ps1 (يُستبدل كاملاً)
- data/config/credits.json (جديد)
- src/ui/main_menu.gd، src/ui/main_menu.tscn (يُستبدلان)
- data/config/look.json (`target_frame_ms` فقط إن ورد رقماً أدناه)
- tests/test_distribution.gd (جديد)
Do not open:
- World Design Document
- أي إصدار أو قصة غير هذه
- docs/story.md، docs/canon/06_RELEASES.md، وبقية docs/canon/tasks/

Facts you must not change:
- اسم إعداد التصدير `Windows Desktop`، والناتج `build/windows/EchoesOfTheRuins.exe`.
- إن كان `voice.json` فيه `stt_executable` غير `null`، يُنسخ مجلد المزود تحت `tools/stt/<name>/` إلى `build/windows/tools/stt/<name>/`. إن كان `null` لا تُنسخ مجلدات.
- `target_frame_ms` للمالك: `null`. إن بقي `null` لا تلمس المفتاح في `look.json`. إن استبدل المالك هذه الكلمة برقماً قبل التشغيل، اكتبه هناك.
- لا تنزّل حزمة ولا مزوداً. لا تختر رقماً للإطار.

Steps:
1. أنشئ `data/config/credits.json`. اقرأ صفوف البيانات في `ASSET_MANIFEST.md` (كل صف يبدأ بـ `|` بعد صف الفواصل `|---|`). لكل صف خذ الخلايا الست بالترتيب إلى عنصر:
```json
{ "folder": "<Asset folder>", "source": "<Source>", "author": "<Author>", "license": "<License>", "date": "<Date>", "used_in": "<Used in>" }
```
   إن لم يكن إلا رأس الجدول، اكتب الملف بهذا النص حرفياً:
```json
{ "title_ar": "أصول الطرف الثالث", "empty_ar": "لا أصول تحتاج إسناداً في هذا البناء.", "packs": [] }
```
   وإن وُجدت صفوف، نفس المفتاحين `title_ar` و`empty_ar` حرفياً، و`packs` مصفوفة العناصر.
2. استبدل `src/ui/main_menu.gd` كله بـ:
```gdscript
extends Control


func _ready() -> void:
	$Box/Continue.disabled = not SaveSystem.has_save()
	$Box/Start.pressed.connect(SaveSystem.new_game)
	$Box/Continue.pressed.connect(SaveSystem.resume)
	$Box/Credits.pressed.connect(_show_credits)
	$CreditsPanel/Body/Close.pressed.connect(_hide_credits)
	_fill_credits()
	$Box/Start.grab_focus()


func _fill_credits() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/config/credits.json"))
	var lines: PackedStringArray = []
	for p in data.get("packs", []):
		lines.append("%s — %s — %s" % [p.get("folder", ""), p.get("author", ""), p.get("license", "")])
	if lines.is_empty():
		$CreditsPanel/Body/CreditsText.text = data.get("empty_ar", "")
	else:
		$CreditsPanel/Body/CreditsText.text = "\n".join(lines)
	$CreditsPanel/Body/CreditsTitle.text = data.get("title_ar", "")


func _show_credits() -> void:
	$CreditsPanel.visible = true
	$CreditsPanel/Body/Close.grab_focus()


func _hide_credits() -> void:
	$CreditsPanel.visible = false
	$Box/Start.grab_focus()
```
3. استبدل `src/ui/main_menu.tscn` كله بهذا النص حرفياً:
```
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://src/ui/main_menu.gd" id="1"]

[node name="MainMenu" type="Control"]
layout_mode = 3
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
grow_horizontal = 2
grow_vertical = 2
script = ExtResource("1")

[node name="Back" type="ColorRect" parent="."]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
color = Color(0.243137, 0.184314, 0.333333, 1)

[node name="Box" type="VBoxContainer" parent="."]
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -360.0
offset_top = -160.0
offset_right = 360.0
offset_bottom = 160.0

[node name="Title" type="Label" parent="Box"]
layout_mode = 2
text = "أصداء الخراب — 1: الجسر الذي توقف"
horizontal_alignment = 1
text_direction = 2

[node name="Start" type="Button" parent="Box"]
layout_mode = 2
text = "ابدأ"

[node name="Continue" type="Button" parent="Box"]
layout_mode = 2
text = "تابِع"

[node name="Credits" type="Button" parent="Box"]
layout_mode = 2
text = "إسناد"

[node name="CreditsPanel" type="Control" parent="."]
visible = false
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0

[node name="Dim" type="ColorRect" parent="CreditsPanel"]
layout_mode = 1
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
color = Color(0, 0, 0, 0.85)

[node name="Body" type="VBoxContainer" parent="CreditsPanel"]
layout_mode = 1
anchors_preset = 8
anchor_left = 0.5
anchor_top = 0.5
anchor_right = 0.5
anchor_bottom = 0.5
offset_left = -420.0
offset_top = -200.0
offset_right = 420.0
offset_bottom = 200.0

[node name="CreditsTitle" type="Label" parent="CreditsPanel/Body"]
layout_mode = 2
horizontal_alignment = 1
text_direction = 2

[node name="CreditsText" type="Label" parent="CreditsPanel/Body"]
layout_mode = 2
autowrap_mode = 3
text_direction = 2

[node name="Close" type="Button" parent="CreditsPanel/Body"]
layout_mode = 2
text = "إغلاق"
```
4. إن كان `target_frame_ms` للمالك في قسم Facts أعلاه رقماً لا كلمة `null`: اكتبه في `data/config/look.json` مكان قيمة `target_frame_ms`. وإلا لا تلمس الملف.
5. استبدل `scripts/export_win.ps1` كله بـ:
```powershell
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
```
6. أنشئ `tests/test_distribution.gd`:
```gdscript
extends Node


func test_menu_has_credits():
	var m: Node = load("res://src/ui/main_menu.tscn").instantiate()
	var ok: bool = m.has_node("Box/Credits") and m.has_node("CreditsPanel/Body/CreditsText") and m.has_node("CreditsPanel/Body/Close")
	m.free()
	return ok


func test_credits_json_readable():
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/config/credits.json"))
	return typeof(data) == TYPE_DICTIONARY and data.has("packs") and data["title_ar"] == "أصول الطرف الثالث"


func test_export_script_copies_stt():
	var t := FileAccess.get_file_as_string("res://scripts/export_win.ps1")
	return t.contains("stt_executable") and t.contains("tools/stt")


func test_main_scene_still_menu():
	return str(ProjectSettings.get_setting("application/run/main_scene")) == "res://src/ui/main_menu.tscn"
```
7. شغّل `scripts/import.ps1`، `scripts/test.ps1`، `scripts/check.ps1`، ثم `scripts/export_win.ps1`.
8. إن وُجد `build/windows/EchoesOfTheRuins.exe` شغّله مرة واحدة حتى تظهر القائمة، ثم أغلقه. لا تلعب الفصل.

Done when:
- الأمر: `scripts/test.ps1` ثم `scripts/check.ps1` ثم `scripts/export_win.ps1`؛ `echo $LASTEXITCODE` بعد التصدير.
- الناتج المتوقع: أربعة `PASS test_distribution.gd...`، وكل `test_chapter_flow.gd` ما زالت `PASS`، `FAILED 0`، و`CHECK OK`، ورمز التصدير `0`، ووُجد `build/windows/EchoesOfTheRuins.exe` و`EchoesOfTheRuins.pck`.
- ما يراه اللاعب: تشغيل الـ exe يفتح القائمة. زر «إسناد» يعرض قائمة الحزم أو جملة «لا أصول تحتاج إسناداً في هذا البناء.» ثم «إغلاق».

Stop if:
- ملف مفقود، قرار [OPEN]، أو تعارض. اكتب docs/canon/BLOCKED.md بالمعرّف وتوقف.
- التصدير يطبع `No export template found`: اكتب في BLOCKED.md «قوالب التصدير غير مثبتة لهذه النسخة» وتوقف (المالك يثبّتها).
- لا تكتب `target_frame_ms` من عندك. لا تصلح التصميم. لا تبدأ التاسك التالي.

Report:
ما نُفّذ، الأمر الذي اشتغل وناتجه، ما لم يُختبر.
اذكر هل نُسخ مجلد STT (والاسم) أم كان `stt_executable` = `null`. اذكر قيمة `target_frame_ms` كما بقيت في `look.json`.
