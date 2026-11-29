# 03_INDEX — المسار القديم ← ملف الكانون

**الغرض:** لا حاجة لفتح تصدير Notion. ابحث عن المسار هنا واقرأ ملف الكانون المقابل.
**الاختصارات:** `WDD/` = `docs/World Design Document/`. `WB/` = `WDD/World Bible/`. `GEO/` = `WB/World Geography & Connections/`. التجزئة (hash) في أسماء الملفات محذوفة من الجدول للاختصار؛ الأسماء الكاملة في `DELETE_MANIFEST.md` حيث يلزم.

## 1. ملفات المشروع الرئيسية (باقية في مكانها)

| المسار القديم | الحالة | في الكانون |
| --- | --- | --- |
| `docs/story.md` | باقٍ (مصدر) | الأحداث والشخصيات والجمل: `01_STORY.md` §2–§4. النص الروائي الكامل لا يُنسخ. |
| `docs/ai_rules.md` | باقٍ (مصدر، عقد العمل) | المحظورات الأساسية: `00_SCOPE.md` §4. سياسة المحتوى: `01_STORY.md` §2. |
| `docs/implementation_plan.md` | باقٍ (مصدر) | نطاق الفصل 1 وحالات العدو والأعلام والسطر `ch1.ammar.dispute.03`: `01_STORY.md` §3–§4.1. المراحل والبنية التقنية: لا تُنسخ؛ تُقرأ من الأصل عند البناء فقط. |
| `docs/npc_brain_spec.md` | باقٍ، `[OUT]` | لا شيء. `00_SCOPE.md` §3 يمنع فتحه. |
| `docs/npc_stt_spec.md` | باقٍ، مرتبط بـ M5 و`[OPEN:N01]` | لا شيء. |
| `docs/npc_tts_spec.md` | باقٍ، `[OUT]` | لا شيء. |
| `docs/npc_open_decisions.md` | باقٍ | لا شيء (قرارات N01–N20 وفجوات NG01–NG09 تبقى في الأصل). |

## 2. World Bible (Notion)

| المسار القديم | في الكانون |
| --- | --- |
| `WDD/World Bible 4244526214d280339395c970539c76e0.md` | صفحة روابط فقط. لا مادة. |
| `WB/Echoes of the Ruins — World Bible ….md` | تعريف الحالات الأربع: `02_WORLD.md` §0. رؤية العالم: `00_SCOPE.md` §1. |
| `WB/World Geography & Connections ….md` | قواعد الجغرافيا: `02_WORLD.md` §0. هيكل المسارات: §5. |
| `GEO/World Map & Spatial Layout ….md` | وصلات Sahl Basin الداخلية: `02_WORLD.md` §5. أسئلتها: §6. |
| `WB/World Regions ….csv` | `02_WORLD.md` §2 (المناخ والتضاريس المقترحة تبقى في الـ CSV فقط). |
| `WB/World Regions/*.md` (6 صفحات) | نفس محتوى الـ CSV: `02_WORLD.md` §2. |
| `WB/World Locations ….csv` | `02_WORLD.md` §3. |
| `WB/World Locations/*.md` (19 صفحة) | نفس محتوى الـ CSV: `02_WORLD.md` §3. |
| `GEO/Region Connections ….csv` و`GEO/Region Connections/*.md` (5) | `02_WORLD.md` §4. |
| `GEO/World Connections ….csv` و`GEO/World Connections/*.md` (8) | `02_WORLD.md` §5. |
| `*_all.csv` (4 ملفات) | **محذوفة** (مكررة؛ الأصل باقٍ). انظر `DELETE_MANIFEST.md` §1 و§5. |
| `WB/World Locations/Untitled ….md` | **محذوف**. كان فارغاً. |
| `GEO/World Connections/Untitled ….md` | **محذوف**. كان فارغاً. |

## 3. Map Atlas (ليس مصدراً — تجربة رسم فاشلة)

صورة الأطلس ومفاتيح الرسم وتلميحاتها لا تُصحَّح ولا تُعاد قراءتها. ما نُقل من معرّفات ووصلات إلى `02_WORLD.md` يبقى هناك.

| المسار القديم | في الكانون |
| --- | --- |
| `WDD/Map Atlas/README.md` | قواعد الرسم حسب الحالة: `02_WORLD.md` §0. |
| `WDD/Map Atlas/00-Topology-Overview.md` | الوصلات والحالات: `02_WORLD.md` §4–§5. أسئلة الخريطة: §6. مخططات Mermaid: **غير منسوخة**. |
| `WDD/Map Atlas/locations-index.md` | المعرّفات والمناطق: `02_WORLD.md` §3. «طبقة الرسم»: **غير منسوخة**. |
| `WDD/Map Atlas/regions/01…06-*.md` | الحقائق: `02_WORLD.md` §2–§5. وصف الرسم والتضاريس بالعربية: **غير منسوخ**. تعارض South Entrance: §7 C2. |
| `WDD/Map Atlas/data/connections.csv` | `02_WORLD.md` §4–§5. عمود `map_draw_hint`: **غير منسوخ**. |
| `WDD/Map Atlas/data/world-topology.json` | المعرّفات والحالات: `02_WORLD.md` §2–§5. `map_layer` و`map_drawing_order`: **غير منسوخة**. |
| `WDD/Map Atlas/10843745-….webp` | صورة مرفوضة. لا تُستخدم. |

## 4. ملفات يذكرها ai_rules.md وغير موجودة

| المسار المذكور | أين يُذكر | الوضع |
| --- | --- | --- |
| `docs/open_decisions.md` (D01–D16، G01–G15) | `ai_rules.md` §1، `implementation_plan.md` | **غير موجود**. معرّفات D/G مذكورة في الخطة بلا نصها الكامل. |
| `docs/story_bible.md` | `ai_rules.md` §1، `npc_open_decisions.md` | **غير موجود**. |
| `docs/ch1_spec.md` | `ai_rules.md` §1، §4.7، §7؛ `implementation_plan.md` M4 | **غير موجود**. هو مصدر النص المعتمد للحوار. |
| `docs/ch2_ch3_reference.md` | `ai_rules.md` §1 | **غير موجود**. |
| `docs/future/` | `ai_rules.md` §1، `implementation_plan.md` M5 | **غير موجود**. ملفات NPC في `docs/` مباشرة. |
| `docs/change_requests.md` | `ai_rules.md` §6 | غير موجود (يُنشأ عند أول اقتراح). |
| GDD v0.6 | `ai_rules.md` §2 | «لم تُرفق». |
| `docs/canon/NOW.md` | `00_SCOPE.md` §2 | موجود. نسخة التاسك الحالي (`R1-P1-S1-T01`). الترتيب في `TASK_ORDER.md`. |
