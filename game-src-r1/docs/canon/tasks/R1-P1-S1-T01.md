# Task
Release / Phase / Story / Task: R1 / P1 الأساس (M0) / S1 النافذة الأولى / T01 هيكل المشروع ومسار Godot
Goal (سطر واحد): أنشئ `project.godot` وهيكل المجلدات و`README.md`، واحفظ مسار Godot في `scripts/godot_exe.txt`.
Why (سطران من خبرة اللعبة أو Godot أو تعلم اللغة، جاهزان، بلا روابط خارجية):
Godot يقرأ المشروع كله من `project.godot`؛ العارض وواجهة الرسوم إن خطئا الآن فكل قياس بصري لاحق يُقاس على عارض خاطئ.
نسخة Windows العادية من Godot لا تُرجع رمز خروج إلى PowerShell؛ نسخة `_console` تفعل، وكل سكربت لاحق يعتمد على رمز الخروج.

Read only:
- docs/canon/00_SCOPE.md
- docs/canon/NOW.md
Edit only:
- project.godot (جديد)
- README.md (جديد)
- scripts/godot_exe.txt (جديد)
- docs/.gdignore (جديد، فارغ)
- ملفات `.gitkeep` في المجلدات المذكورة في الخطوة 4
Do not open:
- World Design Document
- أي إصدار أو قصة غير هذه
- docs/story.md، docs/canon/06_RELEASES.md، وبقية docs/canon/tasks/

Facts you must not change:
- جذر المشروع هو جذر المستودع: `D:\english\game-v2` (فيه `docs/`).
- المحرك Godot 4 Stable. اللغة GDScript وحدها. الهدف Windows x64. بلا شبكة.
- العارض `forward_plus`. واجهة الرسوم `vulkan`. النافذة `1920×1080`. التمدد `canvas_items`.
- اسم المشروع: `Echoes of the Ruins`.
- الحد الأدنى للنسخة: 4.3 (يحتاجه الأمر `--import`).
- لا إضافات (addons)، ولا C#، ولا GDExtension.

Steps:
1. في PowerShell من جذر المستودع شغّل:
   `Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Recurse -Filter "Godot_v4*_console.exe" -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName`
   إن كان الناتج فارغاً: توقف (Stop if).
2. أنشئ `scripts/godot_exe.txt` وفيه المسار الناتج في سطر واحد بلا مسافات زائدة.
3. شغّل `& (Get-Content scripts/godot_exe.txt -Raw).Trim() --version`. الناتج مثل `4.5.stable.official.xxxxx`. خذ `MAJOR.MINOR` (مثلاً `4.5`). إن كان MAJOR غير 4 أو MINOR أقل من 3: توقف.
4. أنشئ هذه المجلدات، وفي كل واحد ملفاً فارغاً اسمه `.gitkeep`:
   `scripts/tools`، `src/core`، `src/player`، `src/combat`، `src/enemies`، `src/dialogue`، `src/voice`، `src/ui`، `src/world`، `src/story`، `data/dialogue/ch1`، `data/quests`، `data/phrases`، `data/schedules`، `data/config`، `data/layout`، `scenes`، `assets/third_party`، `assets/look/lut`، `assets/look/materials`، `assets/look/shaders`، `tools/stt`، `tests`.
5. أنشئ `docs/.gdignore` فارغاً (يمنع Godot من استيراد صور وCSV في `docs/`).
6. أنشئ `project.godot` بهذا النص حرفياً، مع وضع `MAJOR.MINOR` من الخطوة 3 مكان `<VER>`:
```
; Engine configuration file.
config_version=5

[application]

config/name="Echoes of the Ruins"
config/features=PackedStringArray("<VER>", "Forward Plus")

[display]

window/size/viewport_width=1920
window/size/viewport_height=1080
window/stretch/mode="canvas_items"

[rendering]

renderer/rendering_method="forward_plus"
rendering_device/driver.windows="vulkan"
```
7. أنشئ `README.md` بهذا النص، مع وضع ناتج الخطوة 3 كاملاً مكان `<VERSION>`:
```
# Echoes of the Ruins

## نسخة Godot المجمّدة
<VERSION>
لا ترقية أثناء البناء دون المالك.

## الأوامر (من جذر المستودع)
- استيراد: `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/import.ps1`
- اختبارات: `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/test.ps1`
- فحص القواعد: `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/check.ps1`
- تشغيل: `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run.ps1`
- بناء Windows Debug: `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/export_win.ps1`

## الجهاز المرجعي
(فارغ حتى القياس)
```
8. شغّل: `& (Get-Content scripts/godot_exe.txt -Raw).Trim() --headless --path . --quit` ثم `echo $LASTEXITCODE`.

Done when:
- الأمر: `& (Get-Content scripts/godot_exe.txt -Raw).Trim() --headless --path . --quit; echo $LASTEXITCODE`
- الناتج المتوقع: آخر سطر `0`، ولا سطر يبدأ بـ `ERROR`، وظهر مجلد `.godot/` في الجذر.
- ما يمر: المشروع يُفتح بلا أخطاء، و`README.md` يذكر رقم النسخة.

Stop if:
- ملف مفقود، قرار [OPEN]، أو تعارض. اكتب docs/canon/BLOCKED.md بالمعرّف وتوقف.
- لم يُعثر على `Godot_v4*_console.exe`، أو النسخة أقل من 4.3، أو `project.godot` موجود من قبل.
- لا تصلح التصميم. لا تبدأ التاسك التالي.

Report:
ما نُفّذ، الأمر الذي اشتغل وناتجه، ما لم يُختبر.
اذكر مسار Godot ورقم النسخة كما طُبع.
