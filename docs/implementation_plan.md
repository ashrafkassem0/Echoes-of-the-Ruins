# implementation_plan.md — خطة تنفيذ الـ Vertical Slice (الفصل 1)

**المصدر:** S1. **الحالة:** مقترحة، والمالك يقرر.
**ملاحظة:** هذا المستند خطة بناء. اللعبة **لم تُبنَ** بعد. البناء عبر Claude Code على جهاز المالك (GDD §13).

---

## 1. النطاق

| داخل الـ Slice | خارجه مؤقتاً `[OUT]` |
| --- | --- |
| بيت نادر وقرية صغيرة والجسر | الفصلان 2 و3 |
| مها وليان وعمّار وباسل | حسن وسلمى وراشد وفيلان (صوته فقط من جهاز الجسر إن لزم) `[OPEN:D03]` |
| حركة إيزومترية وسيف ومراوغة وعدو واحد | الأسلحة الأخرى والمهارات المتقدمة |
| حوار مبرمج من JSON بوسم A2/B1 | LLM للحوار |
| قرار الجسر (آمن أو اختصار) | تقييم النطق |
| Beacon واحد وأمر Red Pulse | Green Restrain وبقية الأوامر |
| ساعة المياه وJournal وحفظ وتحميل | Gamepad والموبايل |
| العودة بعالم متغير ومشهد مها | المرصد والنهاية |
| Shadowing بسيط: استمع، كرّر، يُسجَّل بلا تقييم | تقييم النطق وأشجار المهارات |

## 2. القرارات المطلوبة قبل البدء (S1 §6)

1. ترتيب المراحل: الصوت قبل القتال؟ (S1 توصي بذلك) `[OPEN:D02]`
2. حزمة الشخصية وحركاتها: يجب أن تتوافق هياكلها العظمية من البداية.
3. مواصفات جهاز الاختبار الأدنى.
4. مزود STT المحلي: تجربة خيارين على الأقل وقياس الزمن لكل منهما.
5. مستودع Git خاص.
6. مستوى الإنجليزية A2–B1: يحتاج اعتماداً وتحديث GDD §3.1 `[OPEN:D01]`.

## 3. المراحل ومعايير القبول

**الترتيب المقترح (أعلى مخاطرة أولاً):** M0 ← M1 ← **M5 (تجربة مستقلة)** ← M2 ← M3 ← M4 ← M6. السبب: الصوت أكبر مخاطرة (GDD §12.3). هذا يخالف ترتيب MVP في GDD ويقرره المالك `[OPEN:D02]`.

### M0 — الأساس

- مستودع Git ومشروع Godot بالإصدار المتفق عليه وهيكل مجلدات ثابت.
- سكربتات CLI: استيراد، فحص التحليل، Headless Smoke Test، تصدير Windows Debug.
- **القبول:** يفتح ويعمل ويُبنى من جهاز نظيف باتباع README فقط.

### M1 — الحركة والكاميرا

- شخصية جاهزة مع Idle/Walk/Run، كاميرا Isometric بمنظور Orthographic، وInput Actions مستقلة عن أجهزة الإدخال.
- إضاءة اتجاهية واحدة مع ضبط مدى الظلال (لا SDFGI).
- **القبول:** حركة سلسة على جهاز الاختبار الذي يحدده المالك، والمشهد جميل بتقييمه.

### M5 — تجربة الصوت (مستقلة)

- Push-to-Talk على PC.
- واجهة `VoiceProvider` قابلة للاستبدال، وSTT محلي كخدمة خارجية عن المحرك.
- Command Parser لكلمة Red Pulse بلا LLM.
- بديل عند فشل التعرف (مفتاح أو خيار نصي)، بلا عقوبة.
- تسجيل زمن الاستجابة لكل محاولة.
- Shadowing بسيط: استماع، تكرار، تسجيل، حالة Heard/Practiced فقط.
- **مرجع إضافي:** `future/npc_stt_spec.md` (الاستماع المستمر وVAD فيه `[OPEN:N01]`، فلا يدخل M5 قبل اعتماده).
- **القبول:** تفعيل أمر بزمن استجابة يحدده المالك بعد التجربة (**لا يقترح الـ AI رقماً قبل القياس**)، وفشل التعرف لا يستهلك موارد.

### M2 — القتال

- سيف، Light Attack، Dodge، Health وHUD أساسي.
- عدو حراسة آلي بحالات: Idle / Detect / Telegraph / Attack / Recovery / Defeat.
- Red Pulse يوقف العدو مؤقتاً (المدة من ملف إعدادات).
- **القبول:** مواجهة قصيرة متكررة بلا أي خدمة AI، والقتال ممتع بلا ميكروفون.

### M3 — طبقة البيانات

- `DialogueRunner` من JSON، و`QuestState`، و`NpcMemory` (أحداث لا نصوص)، وJournal، وساعة المياه، وSave/Load.
- اختبارات وحدة لكل منها.
- **القبول:** حوار يتغير بعد حدث موثق، ولا يستطيع أحد تغيير أعلام المهمة غير Game Logic.
- حدود: ما يحتويه Journal بالضبط `[OPEN:D10]`، ومن ينفّذ `sets` في ملف الحوار `[OPEN:D05]`.

### M4 — محتوى الفصل 1

محتواه كله في `ch1_spec.md`. **القبول:** يمكن إكمال الفصل من البداية إلى النهاية بدون ميكروفون وبدون اتصال.

### M6 — الدمج والاختبار البشري

Windows Build قابل للتوزيع التجريبي، ثم اختبار لعب (§6).

## 4. هيكل المستودع

```text
echoes/
├─ project.godot
├─ README.md
├─ ASSET_MANIFEST.md
├─ docs/            (GDD v0.6 + ch1_spec.md + بقية ملفات هذه الحزمة)
├─ scripts/         (import, check, test, export_win)
├─ src/
│  ├─ core/         (autoloads: GameState, QuestState, NpcMemory, SaveSystem, EventBus)
│  ├─ player/  combat/  enemies/  dialogue/  voice/  ui/
├─ data/
│  ├─ dialogue/ch1/*.json
│  ├─ quests/ch1.json
│  └─ phrases/ch1.json
├─ scenes/          (home, village, bridge, test_arena)
├─ assets/third_party/<pack>/ (مع LICENSE لكل حزمة)
└─ tests/
```

**ملاحظة:** محتوى `data/phrases/ch1.json` غير محدد في المصادر `[UNSPECIFIED:G15]`. لا تنشئ عبارات.

## 5. مخططات البيانات (أشكال لا محتوى)

**سطر حوار:**

```json
{
  "id": "ch1.ammar.dispute.03",
  "speaker": "ammar",
  "text": "And if you skip one, you'll lose the pump.",
  "level": "B1",
  "translation_ar": "وإن تخطيت خطوة، ستخسر المضخة.",
  "requires": ["flag:bridge_stopped"],
  "sets": [],
  "memory_event": null
}
```

> **تنبيه:** هذا المثال في S1 يكتب `you'll` بفاصلة مستقيمة، بينما `ch1_spec.md` يكتب `you’ll` بالفاصلة المنحنية (كما في S3). **النص المعتمد هو نص `ch1_spec.md`.** وهذا الفرق يُحسم في `open_decisions.md` `[OPEN:D16]`.

**حدث ذاكرة NPC:**

```json
{ "npc": "maha", "event": "player_hid_night_message", "day": 1, "weight": "high" }
```

**قواعد المخطط:** لا حقول إضافية دون موافقة. `level` ∈ {`A2`, `B1`, `null`}. غير الموسوم `null`.

**أعلام الفصل 1 (تُنشأ في QuestState فقط):** `nader_hid_night_message`، `told_maha_about_voice`، `bridge_method`، `water_days_left`، `encouraged_basil`، `read_layan_letter` (+ `bridge_stopped` `[OPEN:D04]`).

## 6. اختبار النجاح (مقترح)

خمسة لاعبين من الفئة المستهدفة، 15 دقيقة، بلا شرح مسبق، ومراقب يدوّن. الأسئلة:

1. هل أرادوا متابعة اللعب بعد انتهاء الوقت؟
2. هل فهموا لماذا غادر نادر البيت؟
3. هل ضحكوا أو تضايقوا من شخصية؟ من هي؟
4. هل فهموا الإنجليزية دون ترجمة؟ متى احتاجوها؟
5. هل استخدموا الميكروفون؟ وهل شعروا بأنه يستحق العناء؟

عتبة النجاح المقترحة: 3 من 5 أرادوا المتابعة. (يعدلها المالك.)

## 7. أول Prompt لـ Claude Code (المرحلة M0)

**التعديل الوحيد عن S1:** أُضيف السطر الأول (قراءة `docs/ai_rules.md`). بقية النص كما هو.

```text
First read docs/ai_rules.md, then docs/open_decisions.md.
You are the main developer of a Godot game. Read docs/GDD (sections 13, 14, 17, 18) before writing anything.

Task: MVP-0 project bootstrap only.
- Verify the latest Stable Godot release first; the GDD baseline is 4.7.2. Use GDScript, Windows x64 target.
- Create the repo structure from the approved layout, a README with the exact CLI commands, and ASSET_MANIFEST.md.
- Create scripts for: headless import, parse/check, a headless smoke test, and a Windows debug export.
- Create a TestArena scene and a placeholder Player scene (no final art).

Rules:
- No AI services, no numeric gameplay values hard-coded: use config files.
- Do not add third-party dependencies without asking.
- Do not claim success without running the commands. Report what you ran, its output, and what you did not test.
- Treat any content marked [proposed] in the GDD as not final.

Acceptance: the project opens, imports without errors, the smoke test passes, and a Windows debug build is produced from a clean checkout by following the README.
```

لأي مرحلة لاحقة: استبدل قسم Task فقط بمرحلة واحدة من §3، وأبقِ القواعد.
