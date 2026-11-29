# DELETE_MANIFEST — ما يُنقل إلى الأرشيف

**التاريخ:** 2026-11-29
**الحالة:** منقول إلى `docs/_archive/` (المسار النسبي محفوظ). **لا حذف نهائي.**
**الحذف النهائي:** ممنوع حتى يكتب المالك حرفياً: **اعتمد الحذف**.

المسار في الأرشيف = `docs/_archive/` + المسار الأصلي بعد `docs/`.

## 1. ملفات CSV المكررة (`_all`)

طريقة التحقق: قُرئ كل ملف بـ `Import-Csv` وقورن بالأصل بعد توحيد ترتيب الأعمدة والصفوف. النتيجة: **نفس السجلات ونفس القيم** في الأربعة. الفروق الوحيدة: ترتيب الأعمدة، ترتيب الصفوف، وخلية فارغة مقابل خلية غائبة في آخر الصف. `World Regions` متطابق بايتاً ببايت (SHA256 نفسه).

| # | المسار الأصلي | السبب | أين مادته |
| --- | --- | --- | --- |
| 1 | `World Design Document/World Bible/World Locations 4244526214d280a89612fe4209343318_all.csv` | نسخة مكررة من CSV الأصلي (19 صفاً، نفس القيم) | الأصل باقٍ: `World Locations 4244526214d280a89612fe4209343318.csv`؛ ومحتواه في `docs/canon/02_WORLD.md` §3 |
| 2 | `World Design Document/World Bible/World Regions 4244526214d2809d99aeff1996ef06ee_all.csv` | مطابق بايتاً ببايت للأصل | الأصل باقٍ: `World Regions 4244526214d2809d99aeff1996ef06ee.csv`؛ ومحتواه في `02_WORLD.md` §2 |
| 3 | `World Design Document/World Bible/World Geography & Connections/Region Connections 4244526214d2807d8020ff61180d8bc3_all.csv` | نسخة مكررة (5 صفوف، نفس القيم) | الأصل باقٍ: `Region Connections 4244526214d2807d8020ff61180d8bc3.csv`؛ ومحتواه في `02_WORLD.md` §4 |
| 4 | `World Design Document/World Bible/World Geography & Connections/World Connections 4244526214d280c5b8e2f9df8c5bc163_all.csv` | نسخة مكررة (9 صفوف، نفس القيم) | الأصل باقٍ: `World Connections 4244526214d280c5b8e2f9df8c5bc163.csv`؛ ومحتواه في `02_WORLD.md` §5 |

## 2. ملفات Untitled الفارغة

كل منهما 10 بايتات بالضبط، محتواه الوحيد: `# Untitled`. لا حقيقة فيه. لا يشير إليه أي ملف في `docs/`.

| # | المسار الأصلي | السبب | أين مادته |
| --- | --- | --- | --- |
| 5 | `World Design Document/World Bible/World Geography & Connections/World Connections/Untitled 4244526214d280b2999bce0efe1b9216.md` | صفحة Notion فارغة (عنوان فقط) | لا مادة لتُنسخ |
| 6 | `World Design Document/World Bible/World Locations/Untitled 4244526214d280cfb68dfaa18a83959b.md` | صفحة Notion فارغة (عنوان فقط) | لا مادة لتُنسخ |

## 3. فُحص ولم يُؤرشف

| المسار | لماذا بقي |
| --- | --- |
| `World Design Document/Map Atlas/` (كل الملفات) | ليس كل سطر فيه موجوداً في `02_WORLD.md`: فيه مخططات Mermaid، و`map_draw_hint`، وطبقات الرسم، ووصف تضاريس ومناخ بالعربية للرسام. هذه مادة رسم لا كانون، فلم تُنقل إلى `02_WORLD.md` عمداً. الشرط (3) غير متحقق. |
| `World Design Document/Map Atlas/10843745-3c00-4f8e-b0e7-a1bc1831e368.webp` | صورة، ليست من الفئات الثلاث المسموح أرشفتها. فيها أخطاء حالة (انظر التقرير)، ولم تُصحَّح. |
| `story.md`، `ai_rules.md`، `implementation_plan.md` | ممنوع أرشفتها (القاعدة 4). |
| `npc_brain_spec.md`، `npc_stt_spec.md`، `npc_tts_spec.md`، `npc_open_decisions.md` | ممنوع أرشفتها (القاعدة 4). |
| بقية صفحات World Bible (`.md` المفردة و CSV الأصلية) | ليست مكررة ولا فارغة. مادتها في `02_WORLD.md`، لكن القواعد لا تسمح بأرشفتها. |

## 4. سجل التنفيذ

2026-11-29: نُقلت الملفات الستة (#1–#6) بـ `Move-Item` إلى `docs/_archive/World Design Document/...` بنفس المسار النسبي. تُحقّق لكل ملف: المصدر لم يعد موجوداً، وبصمة SHA256 في الأرشيف تطابق بصمته قبل النقل. النتيجة: 6/6 OK.

لا يشير أي ملف في `docs/` إلى الملفات المنقولة (فُحص بالبحث عن `_all` و`Untitled`)، فلا روابط مكسورة.

## 5. الحذف النهائي

2026-11-29: كتب المالك **اعتمد الحذف**. قبل الحذف تُحقّق أن `docs/_archive/` يحوي الملفات الستة فقط (#1–#6). حُذف `docs/_archive/World Design Document/` نهائياً. المجلد `docs/_archive/` باقٍ وفارغ. لم يُحذف شيء غيره.
