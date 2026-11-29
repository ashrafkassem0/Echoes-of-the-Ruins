# Topology Overview — للرسم

طوبولوجيا فقط. ترتيب العقد لا يعني اتجاه بوصلة.

## 1) شبكة المناطق (Region Graph)

```mermaid
flowchart LR
  SB["The Sahl Basin<br/>Proposed"]
  CV["The Copper Verge<br/>Proposed"]
  DE["The Dustroad Expanse<br/>Proposed"]
  AR["The Archive Reach<br/>Proposed"]
  HR["The Hollowback Range<br/>Proposed<br/>UNLINKED"]
  CH["Crown of the High Station<br/>Proposed<br/>UNMAPPED"]

  SB -.->|"Proposed proximity"| CV
  CV -.->|"Proposed corridor"| DE
  DE -.->|"Proposed corridor"| AR

  HR -.->|"Unresolved"| X1["? External Region"]
  CH -.->|"Unresolved"| X2["? Unknown Region"]
```

### وصلات المناطق

| من | إلى | النوع | الحالة | ملاحظة للرسام |
| --- | --- | --- | --- | --- |
| Sahl Basin | Copper Verge | Proposed Regional Proximity | Proposed | Dead City على حافة الانتقال من القرية للخرائب |
| Copper Verge | Dustroad Expanse | Proposed Route Corridor | Proposed | طريق القافلة من الخرائب إلى الممر المفتوح |
| Dustroad Expanse | Archive Reach | Proposed Route Corridor | Proposed | استمرار الطريق نحو Records Town |
| Hollowback Range | ? | Unresolved | Unresolved | لا تربط بالجبال بعد |
| Crown of the High Station | ? | Unresolved | Unresolved | أبقِها بعيدة / خارج الخريطة الرئيسية |

---

## 2) مسار القافلة الرئيسي (Location Spine)

تسلسل سردي مؤكد الترتيب فقط — ليس خريطة مقياس.

```mermaid
flowchart LR
  A["Ain al-Sahl"] -->|"Inferred"| B["The Dead City"]
  B -->|"Inferred"| C["Abandoned Industrial Facility"]
  C -->|"Inferred"| D["Signal Tower"]
  D -->|"Inferred"| E["Records Town"]
  E -.->|"Unresolved return road"| F["Unnamed Return-Road Encounter"]
```

| # | من | إلى | الحالة | نوع المسار |
| --- | --- | --- | --- | --- |
| 1 | Ain al-Sahl | The Dead City | Inferred | Caravan Route Segment |
| 2 | The Dead City | Abandoned Industrial Facility | Inferred | Caravan Route Segment |
| 3 | Abandoned Industrial Facility | Signal Tower | Inferred | Caravan Route Segment |
| 4 | Signal Tower | Records Town | Inferred | Caravan Route Segment |
| 5 | Records Town | Unnamed Return-Road Encounter Site | Unresolved | Return Route / Roadside Encounter |

---

## 3) عنقود القناة (Sahl Basin — Confirmed Crossing)

```mermaid
flowchart TB
  subgraph Settlement["Residential / Workshop Cluster — Proposed grouping"]
    V["Ain al-Sahl"]
    SQ["Village Square"]
    HB["Hassan's Bakery"]
    NW["Nader's Workshop"]
    BW["Basil's Workshop"]
    V --- SQ
    V --- HB
    V --- NW
    V --- BW
  end

  subgraph Water["Water & Crossing Cluster"]
    WH["The Water House<br/>link Unresolved"]
    BCH["Bridge Control House"]
    BR["Lifting Bridge & Canal Crossing"]
    OBC["Opposite-Bank Local Control Unit"]
    BCH -.-> BR
    BR -->|"Confirmed bridge"| OBC
  end

  V -->|"Confirmed canal crossing"| BR
  V -.-> WH
```

---

## 4) عنقود Hollow Pass (منفصل)

```mermaid
flowchart LR
  N["North Entrance"] <-->|"Confirmed tunnel"| P["The Hollow Pass"]
  P <-->|"Confirmed tunnel"| S["South Entrance"]
  P -->|"Confirmed internal"| M["Ventilation Maintenance Room"]
```

لا يوجد حالياً مسار معتمد يربط هذا العنقود بسلسلة القافلة.

---

## 5) توزيع المواقع حسب المنطقة (للطبقات على الخريطة)

| المنطقة | المواقع | طبقة مقترحة على الخريطة |
| --- | --- | --- |
| The Sahl Basin | Ain al-Sahl, Village Square, Hassan's Bakery, Nader's Workshop, Basil's Workshop, Water House, Bridge Control House, Lifting Bridge & Canal Crossing, Opposite-Bank Local Control Unit | Settlement + Canal |
| The Copper Verge | The Dead City | Ruins belt |
| The Dustroad Expanse | Abandoned Industrial Facility, Signal Tower | Open road / landmarks |
| The Archive Reach | Records Town | Archive settlement |
| The Hollowback Range | Hollow Pass, North Entrance, South Entrance, Ventilation Maintenance Room | Mountain / tunnel (detached) |
| Crown of the High Station | High Station Observatory (Unverified) | Off-map / fog |
| Unassigned | Unnamed Return-Road Encounter Site | Placeholder near Records Town return |

---

## 6) قائمة انتظار قرارات الخريطة

1. أين يلتقي Hollow Pass بشبكة القافلة؟
2. هل Dead City داخل Copper Verge بالكامل أم على الحافة؟
3. اتجاه ومسار الضفة المقابلة بعد القناة؟
4. موقع Water House نسبة للجسر؟
5. هل High Station و Observatory مكان واحد؟
6. هل طريق العودة نفس طريق الذهاب؟
