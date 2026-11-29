# 02_WORLD — المناطق والمواقع والوصلات

**المصدر:** `World Design Document/World Bible/` (Notion). المعرّفات (`id`) من `Map Atlas/data/world-topology.json`.
**قاعدة:** الحالات منقولة كما هي من World Bible. لم تُرفع حالة ولم تُخفض. ما تعارض فيه مصدران مذكور في §7.

## 0. الحالات

| الحالة | المعنى (World Bible) | عند الرسم (Map Atlas) |
| --- | --- | --- |
| **Confirmed** | حقيقة ثابتة في القصة المعتمدة | مسار ثابت |
| **Inferred** | استنتاج من ترتيب السرد، غير مؤكد رسمياً | تسلسل رحلة، بلا ادّعاء تجاور |
| **Proposed** | فكرة جديدة غير معتمدة | افتراض تصميم قابل للتعديل |
| **Unresolved** | سؤال أو تعارض ينتظر قراراً | عقدة منفصلة أو خط متقطع |

**تنبيه أساسي:** World Bible يسمّي «Confirmed» كل ما ورد في `story.md`. لكن `story.md` يصف نفسه بأنه «نسخة قرائية للتقييم» فيها إضافات من كاتبها. فـ Confirmed هنا = مؤكد **بالنسبة إلى story.md**، لا معتمد من المالك. انظر §7 بند C1.

**قواعد جغرافية (World Bible، ملزمة):**

1. لا اتجاهات بوصلة، ولا مسافات، ولا أزمنة سفر، ولا حدود، ولا ارتفاعات، ولا إحداثيات، ما لم تنص عليها القصة أو يعتمدها فريق التصميم.
2. ظهور طريق لاحقاً في الفصل لا يعني أن المكانين متجاوران.
3. الخريطة الحالية «topology draft» لا خريطة مقياس.
4. افصل التجميع الوظيفي عن التجاور الفيزيائي المؤكد.

## 1. الأسماء الثابتة

لا تُترجم ولا تُعاد صياغتها في أي ملف لاحق:

| الاسم | ما هو | الاسم العربي في story.md |
| --- | --- | --- |
| Ain al-Sahl | قرية نادر وعائلته | عين السهل |
| Nader | البطل | نادر |
| Maha | أم نادر | مها |
| Layan | أخت نادر (15 سنة) | ليان |
| Ammar | الشيخ صاحب الدليل التقني | عمّار |
| Basil | ابن الحدّاد، مخترع | باسل |
| Red Pulse | أمر صوتي | (يُقال بالإنجليزية) |
| local unit | الوحدة المحلية في رسالة الأب: “Check the local unit first.” | الوحدة المحلية / صندوق التحكم المحلي |
| lifting bridge | جسر الرفع فوق القناة | جسر رفعٍ |
| Dead City | المدينة الخربة المرئية من القرية | المدينة الميتة |

أسماء أخرى بصيغة لاتينية في المصادر: Hassan (Hassan’s Bakery)، Rashid (Records Town)، Green Restrain (أمر). أسماء **بلا صيغة لاتينية في أي مصدر**: سلمى، فيلان، سليم (اسم الأب في story.md). لا تخترع لها تهجئة.

## 2. المناطق (كلها Proposed)

أسماء المناطق وحدودها **مخترعة** (World Bible يقول ذلك صراحة). المناخ والتضاريس كلها «proposed».

| id | المنطقة | النوع | المواقع | الوصف (مختصر من World Bible) |
| --- | --- | --- | --- | --- |
| `sahl-basin` | The Sahl Basin | Inland Basin | Ain al-Sahl, Nader’s Workshop, Ain al-Sahl Village Square, Hassan’s Bakery, Basil’s Workshop, The Water House, Bridge Control House, The Lifting Bridge and Canal Crossing, Opposite-Bank Local Control Unit | حوض مأهول حول قناة وجسر رفع قديم. التوتر: حياة القرية تعتمد على أنظمة شبكة قديمة. |
| `copper-verge` | The Copper Verge | Ruined Urban Belt | The Dead City | حزام خرائب حضرية حول Dead City أو بجوارها؛ أسلاك نحاس تغنّي مع الريح. |
| `dustroad-expanse` | The Dustroad Expanse | Arid Trade Corridor | Abandoned Industrial Facility, Signal Tower | ممر بري للقوافل، فيه بنية قديمة ما زالت تستجيب لأوامر محلية. موضع المنشأة والبرج فيه Proposed. |
| `archive-reach` | The Archive Reach | Archive Enclave | Records Town | منطقة حول Records Town؛ السجلات والتصاريح والمعلومات المحجوبة قوة. ليست كياناً سياسياً مؤكداً. |
| `hollowback-range` | The Hollowback Range | Mountain Range | The Hollow Pass, North Entrance, South Entrance, Ventilation Maintenance Room | سلسلة جبلية معبرها المعروف Hollow Pass. **غير مربوطة** بسلسلة القافلة. |
| `crown-high-station` | The Crown of the High Station | Highland / Observatory Zone | High Station / Observatory (Unverified Reference) | منطقة مؤقتة محجوزة لعبارتي التسجيل. **خارج الخريطة** حتى يتضح التسجيل. |

المناخ والتضاريس المقترحة لكل منطقة: في CSV الأصلي `World Regions 4244526214d2809d99aeff1996ef06ee.csv` (عمودا Climate وTerrain). لم تُنقل هنا لأنها مقترحات رسم.

## 3. المواقع

| id | الموقع | الحالة | النوع | داخل | المنطقة | الحقيقة المعروفة | مصدر القصة |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `ain-al-sahl` | Ain al-Sahl | Confirmed | Village | — | sahl-basin | قرية نادر. حياتها تعتمد على جسر القناة ومضخة الماء. فيها بيت العائلة والورشة، ساحة، مخبز، ورشة باسل، Water House، منطقة الجسر. الماء يُحسب بالأيام المتبقية. | Ch1 The Bridge Stops؛ Ch2 Dawn |
| `naders-workshop` | Nader’s Workshop | Confirmed | Workshop | Ain al-Sahl | sahl-basin | ورشة صغيرة بجوار بيت العائلة: مناضد، أسلاك، مفاتيح، أدوات، وجهاز استقبال قديم يشغّل تسجيلاً تالفاً للأب. | Opening؛ Ch1 Three Minutes |
| `ain-al-sahl-village-square` | Ain al-Sahl Village Square | Confirmed | Public Area | Ain al-Sahl | sahl-basin | يجتمع فيها الناس أثناء تعطل الجسر؛ يُرى منها الجسر والقافلة على الضفة المقابلة. | Ch1 The Bridge Stops |
| `hassans-bakery` | Hassan’s Bakery | Confirmed | Shop | Ain al-Sahl | sahl-basin | حسن يبيع الخبز ويتحدث عن الأسعار وحال الطريق. | Ch1 Bread and News |
| `basils-workshop` | Basil’s Workshop | Confirmed | Workshop | Ain al-Sahl | sahl-basin | مكان حدادة؛ باسل يصنع أداة معدنية ملتوية تساعد لاحقاً على إيقاف عربة. | Ch1 Bread and News؛ Ch2 Dawn؛ Ch2 The Climax |
| `the-water-house` | The Water House | Confirmed | Water Facility | Ain al-Sahl | sahl-basin | لوح أسود على جداره يعرض الماء المتبقي بعدد الأيام. | Ch1 The Safe Method؛ Ch2 Dawn |
| `bridge-control-house` | Bridge Control House | Confirmed | Control Facility | Ain al-Sahl | sahl-basin | نقطة التحكم عند الجسر؛ عمّار هناك أثناء العطل ومعه دليل تقني قديم. | Ch1 The Safe Method |
| `lifting-bridge-canal-crossing` | The Lifting Bridge and Canal Crossing | Confirmed | Infrastructure | Ain al-Sahl | sahl-basin | جسر رفع قديم يعبر القناة: ذراعان حديديتان، سلاسل، مضخة. تعطله يوقف القوافل ويهدد الماء. | Ch1 The Bridge Stops؛ Ch1 What Changed |
| `opposite-bank-local-control-unit` | Opposite-Bank Local Control Unit | Confirmed | Control Facility | The Lifting Bridge and Canal Crossing | sahl-basin | على الضفة البعيدة: شبكة نحاسية أمامية، يد دفع كبيرة، مكبس. نادر يشغّلها بـ “Red Pulse”. وحدة حراسة قريبة تتفاعل مع التشغيل. | Ch1 First Echo؛ Ch1 The Guard Unit |
| `the-dead-city` | The Dead City | Confirmed | Ruins | — | copper-verge | مدينة خربة تُرى من بعيد حول Ain al-Sahl وعلى طريق القافلة. أسلاك نحاس قديمة بين أعمدتها تصدر صوتاً مع الريح. القافلة تمر بين بقاياها. | Ch1 Three Minutes؛ Ch2 The Lies |
| `abandoned-industrial-facility` | Abandoned Industrial Facility | Confirmed | Industrial Facility | Caravan Route — Exact Region Unknown | dustroad-expanse | مبنى نصف مدفون بجانب طريق القافلة؛ خزائن ملفات، وبطاقة تقول إن الملفات نُقلت إلى Records Town. | Ch2 Should We Risk It? |
| `signal-tower` | Signal Tower | Confirmed | Infrastructure | Caravan Route — Exact Region Unknown | dustroad-expanse | برج قديم على تل بجانب الطريق؛ لوحة مفاتيح مغبرة؛ يخاطب “Operator”؛ يرد على “Red Pulse” بأن أمراً محلياً اكتُشف. | Ch2 Signal Tower |
| `records-town` | Records Town | Confirmed | Town | — | archive-reach | بلدة قاعات طويلة منخفضة للسجلات. راشد أمين السجلات. نادر يجد صندوقاً بأوراق أبيه وتقريراً ناقصاً. | Ch1 (تسليم رسالة ليان)؛ Ch2 Records Town |
| `unnamed-return-road-encounter` | Unnamed Return-Road Encounter Site | Confirmed | Public Area | — | **(غير مسندة)** | موضع بلا اسم على الطريق خارج Records Town؛ وحدة نقل آلية كبيرة هاجمت القافلة في رحلة العودة. | Ch2 The Climax |
| `hollow-pass` | The Hollow Pass | Confirmed | Mountain Pass | — | hollowback-range | نفق طويل في جبل، اختصار للقوافل. فيه قسمان معزولان للعمال على الأقل، ومراوح تهوية تتعطل، ووحدات حراسة قديمة تسد الطريق إلى آلات التهوية الخلفية. | Ch3 Air؛ The Difficult Decision؛ Guard Units |
| `hollow-pass-north-entrance` | The Hollow Pass — North Entrance | Confirmed | Mountain Pass | The Hollow Pass | hollowback-range | رئيس العمال يقول صراحة إن المدخل الشمالي مسدود أثناء الحادثة. | Ch3 The Difficult Decision |
| `hollow-pass-south-entrance` | The Hollow Pass — South Entrance | **Unresolved** | Mountain Pass | The Hollow Pass | hollowback-range | مذكور في كلام العمال؛ حالته وإمكان عبوره غير محددين. | Ch3 The Difficult Decision |
| `hollow-pass-ventilation-maintenance-room` | Hollow Pass Ventilation Maintenance Room | Confirmed | Maintenance Facility | The Hollow Pass | hollowback-range | خلف آلات التهوية؛ فيه جهاز تسجيل قديم برسالة الأب: وقّع المرحلة الأولى وظنها آمنة وكان مخطئاً. | Ch3 The Recording |
| `high-station-observatory` | High Station / Observatory (Unverified Reference) | **Unresolved** | Unconfirmed Landmark | — | crown-high-station | التسجيل التالف يحوي “the high station” و“the observatory” ثم ينقطع. | Ch3 At Night |

**أسئلة مفتوحة لكل موقع:** في عمود `Unresolved Questions` في CSV الأصلي `World Locations 4244526214d280a89612fe4209343318.csv`. أهمها مجمّعة في §6.

## 4. وصلات المناطق

| id | الوصلة | الحالة | النوع | من → إلى | حدود الدليل |
| --- | --- | --- | --- | --- | --- |
| `sahl-basin--copper-verge` | Sahl Basin — Copper Verge Interface | **Proposed** | Proposed Regional Proximity | sahl-basin ↔ copper-verge | Dead City مرئية من محيط Ain al-Sahl وطريق القافلة يمر ببقاياها. لا حدود مشتركة ولا اتجاه في النص. |
| `copper-verge--dustroad-expanse` | Copper Verge — Dustroad Corridor | **Proposed** | Proposed Route Corridor | copper-verge ↔ dustroad-expanse | Dead City والمنشأة والبرج في رحلة قافلة واحدة. القصة لا تسمّي المناطق ولا حدودها. |
| `dustroad-expanse--archive-reach` | Dustroad Expanse — Archive Reach Route | **Proposed** | Proposed Route Corridor | dustroad-expanse ↔ archive-reach | Records Town يأتي بعد البرج في السرد. لا حدود ولا اتجاه ولا مسافة. |
| `hollowback-range--external` | Hollowback Range — External Links Not Mapped | **Unresolved** | Unresolved Regional Connection | hollowback-range → ? | القصة لا تحدد موقع السلسلة من Ain al-Sahl أو Records Town أو غيرهما. |
| `crown-high-station--external` | Crown of the High Station — No Confirmed Regional Link | **Unresolved** | Unresolved / Not Yet Mapped | crown-high-station → ? | التسجيل لا يحدد هوية المكانين ولا موقعهما ولا علاقتهما. |

## 5. وصلات المواقع

| id | الوصلة | الحالة | النوع | من → إلى (عبر) | الدليل | السياق |
| --- | --- | --- | --- | --- | --- | --- |
| `canal-crossing` | Ain al-Sahl Canal Crossing | **Confirmed** | Bridge Crossing | Ain al-Sahl ↔ Opposite-Bank Local Control Unit (عبر lifting bridge) | Ch1 The Bridge Stops؛ The Safe Method؛ First Echo | قوافل؛ عربة حبل (cable car) للطوارئ أثناء تعطل الجسر |
| `ain-al-sahl--dead-city` | Ain al-Sahl to the Dead City | **Inferred** | Caravan Route Segment | Ain al-Sahl → The Dead City | Ch2 The Lies | رحلة القافلة نحو Records Town |
| `dead-city--facility` | Dead City to the Abandoned Industrial Facility | **Inferred** | Caravan Route Segment | The Dead City → Abandoned Industrial Facility | Ch2 Should We Risk It? | نفس الرحلة. النص لا يقول إن المنشأة تجاور Dead City |
| `facility--signal-tower` | Abandoned Industrial Facility to the Signal Tower | **Inferred** | Caravan Route Segment | Abandoned Industrial Facility → Signal Tower | Ch2 Should We Risk It?؛ Signal Tower | البرج يظهر في اليوم الثالث سردياً: ترتيب لا تجاور |
| `signal-tower--records-town` | Signal Tower to Records Town | **Inferred** | Caravan Route Segment | Signal Tower → Records Town | Ch2 Signal Tower؛ Records Town | Records Town هي الوجهة |
| `records-town--return-encounter` | Records Town Return Road — Unmapped Encounter Area | **Unresolved** | Return Route / Roadside Encounter | Records Town → Unnamed Return-Road Encounter Site | Ch2 The Climax | رحلة العودة؛ لا تثبّت الموضع |
| `hollow-pass-through` | Hollow Pass Through-Route | **Confirmed** | Mountain Tunnel Route | North Entrance ↔ South Entrance (عبر The Hollow Pass) | Ch3 Air؛ The Difficult Decision | اختصار يوفر ثلاثة أيام؛ الشمالي مسدود أثناء الحادثة |
| `hollow-pass--maintenance` | Hollow Pass to Ventilation Maintenance Room | **Confirmed** | Internal Access | The Hollow Pass → Ventilation Maintenance Room | Ch3 Guard Units؛ The Recording | وصول صيانة داخل النفق |

**وصلات داخل The Sahl Basin** (من `World Map & Spatial Layout`، تجميع وظيفي لا تجاور مؤكد):

| الوصلة | الحالة |
| --- | --- |
| Ain al-Sahl ↔ Ain al-Sahl Village Square | Proposed |
| Ain al-Sahl ↔ Hassan’s Bakery | Proposed |
| Ain al-Sahl ↔ Nader’s Workshop | Proposed |
| Ain al-Sahl ↔ Basil’s Workshop | Proposed |
| Ain al-Sahl ↔ The Water House | Unresolved |
| Bridge Control House ↔ The Lifting Bridge and Canal Crossing | Proposed |

**وصلات غائبة عمداً (Unresolved):**

| الوصلة | الحالة |
| --- | --- |
| The Hollow Pass ↔ سلسلة القافلة (أي موقع فيها) | Unresolved |
| High Station / Observatory ↔ أي موقع | Unresolved (لا طريق فيزيائي) |

**عمود القافلة (ترتيب سردي فقط):** Ain al-Sahl → The Dead City → Abandoned Industrial Facility → Signal Tower → Records Town → (Unresolved) Unnamed Return-Road Encounter Site.

## 6. أسئلة جغرافية مفتوحة

1. أين يلتقي Hollow Pass بشبكة القافلة؟ أي جانب يحمل المدخلين؟
2. هل Dead City داخل Copper Verge كلها أم على حافتها؟ هل الأسلاك شبكة واحدة؟
3. أي ضفة عليها Ain al-Sahl؟ ماذا وراء الضفة المقابلة؟
4. أين The Water House من القناة والجسر والمضخة؟
5. هل Bridge Control House غير الـ local unit على الضفة المقابلة؟
6. هل High Station وObservatory مكان واحد أم اثنان؟ وهل Crown منطقة حقيقية؟
7. هل طريق العودة هو طريق الذهاب؟
8. هل Ain al-Sahl قرية أم حي أوسع؟ هل الساحة في المركز؟
9. القناة: طبيعية أم محفورة؟ من أين ماؤها؟ ما المستوطنات أعلاها وأسفلها؟

## 7. تعارضات بين المصادر (لا تُحسم هنا)

| رمز | التعارض | المصادر |
| --- | --- | --- |
| C1 | World Bible يعامل `story.md` كـ «approved story»، و`story.md` يصف نفسه بأنه نسخة قرائية فيها اختيارات كاتبها، وقائمة تلك الاختيارات مفقودة. | World Bible؛ `story.md` سطر 5 |
| C2 | South Entrance حالتها **Unresolved** في World Bible، وبطاقة `Map Atlas/regions/05-hollowback-range.md` تقول «Confirmed في مسار النفق». والوصلة `hollow-pass-through` **Confirmed** مع أن أحد طرفيها Unresolved. | World Locations؛ Map Atlas 05 |
| C3 | **مُتجاهَل.** اختلاف حالة موقع طريق العودة بين World Bible والأطلس. الأطلس ليس مصدراً. الموقع يبقى Confirmed ووصلته Unresolved كما في World Bible. | World Locations |
| C4 | **مُتجاهَل.** صورة الأطلس تجربة فاشلة. لا تُستخدم ولا تُصحَّح. | — |
| C5 | مصدر قصة Records Town: World Bible يقول «Chapter 1 — The Bridge Stops (delivery setup)»، والرسالة لراشد تُسلَّم في `story.md` في قسم «ثلاث دقائق» (Three Minutes)، وWorld Regions يقول «Chapter 1 — Three Minutes». | World Locations؛ World Regions؛ `story.md` |
| C6 | **مُتجاهَل.** اختلاف تهجئة اسم المحطة في فهرس الأطلس. الاسم المعتمد هو اسم §8: The High Station and Observatory. | World Locations؛ §8 |

## 8. تحديث 2026-11-29: إضافات إكمال القصة

بتفويض المالك (`05_COMPLETION.md` §1). ما يلي **Confirmed** ويتقدم على ما فوقه عند التعارض. لا اتجاهات بوصلة ولا إحداثيات؛ المسافة الوحيدة المعتمدة مسيرة يوم واحد.

**مواقع:**

| id | الموقع | النوع | داخل | المنطقة | الحقيقة المعروفة | مصدر القصة |
| --- | --- | --- | --- | --- | --- | --- |
| `high-station-observatory` | The High Station and Observatory | Control Facility | — | crown-high-station | بناء واحد فوق المدينة الميتة، يُرى من عين السهل. الأسفل: المحطة العالية، منخفضة بلا نوافذ، فيها غرفة الشاشات، وهي the main station. الأعلى: المرصد، قبة فيها شق واحد، وعند بابها وحدة محلية. بينهما اثنتا عشرة درجة وباب. | Ch5 السلّم؛ ما لم يُرسل؛ غرفة الشاشات |
| `dead-city-upper-gate` | The Upper Gate | Infrastructure | The Dead City | copper-verge | درفتان من حديد على القناة القديمة، وذراع قفل، ووحدة تحكم محلية أخت لوحدة الضفة البعيدة. خلفها الماء. يحرسها هيكل بذراعين. | Ch5 البوابة العليا |
| `dead-city-old-canal` | The Old Canal Bed | Infrastructure | The Dead City | copper-verge | مجرى حجري عريض جاف يشق المدينة من البوابة العليا نحو قناة عين السهل. | Ch5 البوابة العليا؛ ثلاثة أصوات |

**وصلات:**

| id | الوصلة | النوع | من → إلى | الدليل |
| --- | --- | --- | --- | --- |
| `ain-al-sahl--high-station` | Under the Wires | Foot Route | Ain al-Sahl → The Dead City → The High Station and Observatory | يوم مشياً تحت الأسلاك؛ ثم درج حديدي حول الجذع الذي تجتمع فيه الأسلاك (Ch4 لهم؛ Ch5 السلّم) |
| `sahl-water-line` | The Sahl Line | Control Line | Opposite-Bank Local Control Unit ↔ The Upper Gate ↔ Observatory | ثلاث وحدات محلية على خط واحد (Ch4 الظرف؛ Ch5 ثلاثة أصوات) |
| `upper-gate--canal-crossing` | Old Canal to the Canal Crossing | Waterway | The Upper Gate → The Lifting Bridge and Canal Crossing | الماء ينحدر من البوابة إلى قناة القرية (Ch5 ثلاثة أصوات) |
| `hollow-pass--sahl-basin` | Hollow Pass to the Sahl Basin | Caravan Route Segment | Hollow Pass, North Entrance → Opposite-Bank Local Control Unit | القافلة تخرج من الممر وتنزل إلى القناة من الضفة البعيدة (Ch4 واحد) |
| `copper-verge--crown-high-station` | Copper Verge — Crown of the High Station | Regional Adjacency | copper-verge ↔ crown-high-station | المحطة فوق المدينة الميتة |

**أجوبة §6:**

1. Hollow Pass يصل طريق Records Town بحوض السهل. South Entrance من جهة الطريق، و North Entrance من جهة الحوض.
2. المدينة الميتة على طرف Copper Verge، لا تملأ المنطقة. سؤال «هل الأسلاك شبكة واحدة؟» لم يُحسم.
3. عين السهل على الضفة التي فيها الساحة وبيت التحكم. القوافل وطريق الممر يأتيان من الضفة البعيدة.
4. Water House على الطريق بين بيت نادر والساحة، ويُرى جداره من بيت التحكم.
5. نعم. Bridge Control House فيه الصندوق الأخضر، وهو طرف the main station. الـ local unit صندوق آخر على الضفة البعيدة.
6. مكان واحد بطابقين. المنطقة `crown-high-station` حقيقية.
7. لا. الذهاب عبر المدينة الميتة والمنشأة والبرج؛ العودة عبر Hollow Pass.
8. Ain al-Sahl حي، والساحة في وسطه.
9. القناة مبنية. ماؤها يأتي من خلف البوابة العليا في المدينة الميتة.

**رسم الأطلس:** قرار المالك في 2026-11-29. صورة الأطلس ومفاتيحها وتعارضاتها (C3 وC4 وC6، وكل إشارة رسم في Map Atlas) تجربة فاشلة لإنشاء صورة خريطة. ليست مصدراً. لا تُصحَّح ولا تُفتح لمهمة رسم. المعرّفات المنقولة سابقاً إلى هذا الملف تبقى.
