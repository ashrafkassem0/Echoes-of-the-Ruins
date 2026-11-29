# Map Atlas — Echoes of the Ruins

دليل طوبولوجي جاهز لرسم خريطة اللعبة. مستخرج من World Bible دون إضافة اتجاهات بوصلة أو مسافات أو حدود غير معتمدة.

## قواعد الرسم (إلزامية)

| الحالة | المعنى عند الرسم |
| --- | --- |
| **Confirmed** | ارسم الاتصال كمسار ثابت |
| **Inferred** | ارسم كتسلسل رحلة، بدون ادّعاء تجاور مباشر |
| **Proposed** | ارسم كافتراض تصميم قابل للتعديل |
| **Unresolved** | أظهر العقدة منفصلة أو بخط متقطع؛ لا تربطها بالشبكة الرئيسية |

**ممنوع حالياً:** إحداثيات، مسافات، أزمنة سفر، اتجاهات بوصلة، حدود مناطق نهائية.

## محتويات المجلد

| ملف | الغرض |
| --- | --- |
| [00-Topology-Overview.md](00-Topology-Overview.md) | نظرة طوبولوجية + مخططات Mermaid للخريطة |
| [regions/](regions/) | بطاقة لكل منطقة: مواقع، عناقيد، وصلات |
| [data/world-topology.json](data/world-topology.json) | بيانات قابلة للاستيراد (أدوات خرائط / محررين) |
| [data/connections.csv](data/connections.csv) | جدول وصلات نظيف (مواقع + مناطق) |

## هيكل العالم باختصار

**سلسلة القافلة المقترحة (من اليسار لليمين طوبولوجياً فقط):**

`Sahl Basin` → `Copper Verge` → `Dustroad Expanse` → `Archive Reach`

**عناقيد منفصلة (غير مربوطة بالسلسلة بعد):**

- `Hollowback Range` (نفق Hollow Pass)
- `Crown of the High Station` (مرجع غير مؤكد)

## مصدر الحقيقة

الملفات هنا ملخّص للرسم. التفاصيل السردية تبقى في:

- `World Bible/World Regions/`
- `World Bible/World Locations/`
- `World Bible/World Geography & Connections/`
