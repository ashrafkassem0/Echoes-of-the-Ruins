# أوامر التصميم الناقص

كل قسم أمر كامل. انسخ الصندوق كله مرة واحدة: يصنع الصورة أولاً، ثم يحوّلها إلى مجسم بالأمتار نفسها.

عند اكتمال المجسم ودخوله اللعبة، غيّر `- [ ]` إلى `- [x]` واكتب مسار الملف بجانب **الملف**.

الشخصيات الخمسة (نادر، مها، ليان، عمار، باسل) مكتملة وليست في هذه القائمة.

المقاسات بالأمتار كما هي في ملفات `data/layout`. لا يُضاف شيء غير المذكور في الأمر.

---

## البيت

### غرفة البيت فارغة

- [x] مكتمل
- الملف: assets/buildings/home/home.glb

```text
First make one reference image, then turn that exact image into one 3D mesh.

Empty one-room house interior, 14 m wide, 10 m deep, walls 3 m tall. North and west walls are full plaster walls #E9B872, 0.3 m thick. East wall is only a 0.6 m plaster parapet. South side is two 0.6 m plaster parapets with one 2 m doorway between them. One clay partition #C97B4A, 0.3 m thick, 3 m tall, 6 m long, splitting the room. One north window, 1.6 m by 1 m, warm glass #FFC987. Clay floor #C97B4A.

Use only these walls, the floor, the partition, the doorway, and the one window. Do not add people, animals, plants, furniture, tools, pipes, signs, text, logos, a nameplate, ground outside, sky, or a display base. Stylized hand-painted game architecture. Real meters. Underside at height 0. Front of the doorway facing the camera.

Then convert the approved image into one mesh of this room only. Keep every measurement. Do not add any part that is not in the image.
```

### الدكة

- [x] ناقص
- الملف: `res://assets/props/bench/bench.glb`
- المقاس: 3 × 1 × 1

```text
First make one reference image, then turn that exact image into one 3D mesh.

One clay bench, 3 m long, 1 m high, 1 m deep, color #C97B4A. Solid seat and legs of the same clay. No cushions.

Use only this bench. Do not add people, tools, walls, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Front facing the camera.

Then convert the approved image into one mesh. Keep 3 m by 1 m by 1 m. Do not add any part that is not in the image.
```

### الراديو

- [x] ناقص
- الملف: `res://assets/props/radio/radio.glb`
- المقاس: 0.6 × 0.5 × 0.4

```text
First make one reference image, then turn that exact image into one 3D mesh.

One old tabletop receiver, 0.6 m wide, 0.5 m high, 0.4 m deep. Dark iron #59626F and copper #B87333. One speaker grille and one worn dial.

Use only this box. Do not add wires leaving it, a table, people, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Front facing the camera.

Then convert the approved image into one mesh. Keep 0.6 m by 0.5 m by 0.4 m. Do not add any part that is not in the image.
```

### الدفتر

- [x] ناقص
- الملف: `res://assets/props/notebook/notebook.glb`
- المقاس: 0.4 × 0.06 × 0.3

```text
First make one reference image, then turn that exact image into one 3D mesh.

One closed notebook lying flat, 0.4 m by 0.3 m, 6 cm thick, plaster color #E9B872. Blank cover.

Use only this notebook. Do not add a title, a pen, text, a table, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0.

Then convert the approved image into one mesh. Keep 0.4 m by 0.06 m by 0.3 m. Do not add any part that is not in the image.
```

### السرير

- [x] ناقص
- الملف: `res://assets/props/bed/bed.glb`
- المقاس: 2 × 0.6 × 1.1

```text
First make one reference image, then turn that exact image into one 3D mesh.

One simple bed, 2 m long, 0.6 m high, 1.1 m wide, plaster color #E9B872. Plain mattress.

Use only this bed. Do not add pillows, a patterned blanket, a person, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Long side facing the camera.

Then convert the approved image into one mesh. Keep 2 m by 0.6 m by 1.1 m. Do not add any part that is not in the image.
```

### الأنبوب

- [x] ناقص
- الملف: `res://assets/props/pipe/pipe.glb`
- المقاس: 4 × 0.15 × 0.15

```text
First make one reference image, then turn that exact image into one 3D mesh.

One straight copper pipe, 4 m long, 15 cm thick, color #B87333.

Use only this pipe. Do not add a valve, a leak, a wall, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom of the pipe at height 0. Pipe running left to right.

Then convert the approved image into one mesh. Keep 4 m by 0.15 m by 0.15 m. Do not add any part that is not in the image.
```

### الوصلة

- [x] ناقص
- الملف: `res://assets/props/coupling/coupling.glb`
- المقاس: 0.35 × 0.35 × 0.35

```text
First make one reference image, then turn that exact image into one 3D mesh.

One iron pipe coupling, 35 cm on each side, color #59626F, with one collar joint.

Use only this coupling. Do not add a pipe run, water, a wall, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Front facing the camera.

Then convert the approved image into one mesh. Keep 0.35 m on each side. Do not add any part that is not in the image.
```

### الصمام

- [x] ناقص
- الملف: `res://assets/props/valve/valve.glb`
- المقاس: قطر 0.6 م، سمك 0.08 م

```text
First make one reference image, then turn that exact image into one 3D mesh.

One copper valve wheel, diameter 0.6 m, thickness 8 cm, color #B87333, seen face-on.

Use only this wheel. Do not add a pipe, a wall, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0.

Then convert the approved image into one mesh. Keep diameter 0.6 m and thickness 0.08 m. Do not add any part that is not in the image.
```

### لوحة الصمام

- [x] ناقص
- الملف: `res://assets/props/valve_panel/valve_panel.glb`
- المقاس: 1.2 × 0.5 × 0.05

```text
First make one reference image, then turn that exact image into one 3D mesh.

One blank metal panel, 1.2 m wide, 0.5 m tall, 5 cm thick, ink blue #1E2D4D. Plain recessed face.

Use only this panel. Do not add letters, lamps, extra buttons, a wall, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Face toward the camera.

Then convert the approved image into one mesh. Keep 1.2 m by 0.5 m by 0.05 m. Do not add any part that is not in the image.
```

### الحوض

- [x] ناقص
- الملف: `res://assets/props/basin/basin.glb`
- المقاس: 1.2 × 0.5 × 0.8

```text
First make one reference image, then turn that exact image into one 3D mesh.

One clay wash basin, 1.2 m wide, 0.5 m high, 0.8 m deep, color #C97B4A. Empty.

Use only this basin. Do not add a tap, a jug, water spray, a person, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Front facing the camera.

Then convert the approved image into one mesh. Keep 1.2 m by 0.5 m by 0.8 m. Do not add any part that is not in the image.
```

### الطاولة

- [x] ناقص
- الملف: `res://assets/props/table/table.glb`
- المقاس: 2 × 0.8 × 1.2

```text
First make one reference image, then turn that exact image into one 3D mesh.

One plaster table, 2 m long, 0.8 m high, 1.2 m deep, color #E9B872. Bare top.

Use only this table. Do not add dishes, packages, chairs, people, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Long side facing the camera.

Then convert the approved image into one mesh. Keep 2 m by 0.8 m by 1.2 m. Do not add any part that is not in the image.
```

### الطرد

- [x] ناقص
- الملف: `res://assets/props/package/package.glb`
- المقاس: 0.4 × 0.3 × 0.3

```text
First make one reference image, then turn that exact image into one 3D mesh.

One small wrapped package, 0.4 m by 0.3 m by 0.3 m, clay cloth #C97B4A, tied with one plain cord.

Use only this package. Do not add a label, text, a table, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0.

Then convert the approved image into one mesh. Keep 0.4 m by 0.3 m by 0.3 m. Do not add any part that is not in the image.
```

### الرسالة

- [x] ناقص
- الملف: `res://assets/props/letter/letter.glb`
- المقاس: 0.3 × 0.02 × 0.2

```text
First make one reference image, then turn that exact image into one 3D mesh.

One folded blank letter, 0.3 m by 0.2 m, 2 cm thick, plaster color #E9B872.

Use only this letter. Do not add writing, a seal picture, more envelopes, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0.

Then convert the approved image into one mesh. Keep 0.3 m by 0.02 m by 0.2 m. Do not add any part that is not in the image.
```

### الكيس

- [x] ناقص
- الملف: `res://assets/props/bundle/bundle.glb`
- المقاس: 0.5 × 0.3 × 0.4

```text
First make one reference image, then turn that exact image into one 3D mesh.

One cloth bundle, 0.5 m by 0.3 m by 0.4 m, plaster-colored cloth #E9B872, one tie. Contents hidden.

Use only this bundle. Do not add objects spilling out, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0.

Then convert the approved image into one mesh. Keep 0.5 m by 0.3 m by 0.4 m. Do not add any part that is not in the image.
```

### العملات

- [x] ناقص
- الملف: `res://assets/props/coins/coins.glb`
- المقاس: 0.3 × 0.03 × 0.3

```text
First make one reference image, then turn that exact image into one 3D mesh.

One flat stack of plain copper coins, 0.3 m across and 3 cm tall, color #B87333. No symbols.

Use only this stack. Do not add a purse, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0.

Then convert the approved image into one mesh. Keep 0.3 m by 0.03 m by 0.3 m. Do not add any part that is not in the image.
```

### الصحن

- [x] ناقص
- الملف: `res://assets/props/plate/plate.glb`
- المقاس: قطر 0.4 م، سمك 0.05 م

```text
First make one reference image, then turn that exact image into one 3D mesh.

One plain plate, diameter 0.4 m, 5 cm thick, plaster color #E9B872. Empty.

Use only this plate. Do not add food, text, a nameplate, a table, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0.

Then convert the approved image into one mesh. Keep diameter 0.4 m and thickness 0.05 m. Do not add any part that is not in the image.
```

---

## القرية

### بيت نادر من الخارج

- [ ] ناقص
- الملف:
- المقاس: 10 × 4 × 8
- نافذة واحدة 1.5 × 1 على الواجهة

```text
First make one reference image, then turn that exact image into one 3D mesh.

Exterior of one house, 10 m wide, 4 m tall, 8 m deep, plaster #E9B872. One plain door. One warm window, 1.5 m by 1 m, glass #FFC987.

Use only this building, its door, and that one window. Do not add a yard, people, furniture, plants, signs, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game building. Real meters. Bottom at height 0. Door facing the camera.

Then convert the approved image into one mesh. Keep 10 m by 4 m by 8 m. Do not add any part that is not in the image.
```

### ورشة نادر

- [ ] ناقص
- الملف:
- المقاس: 6 × 3 × 6

```text
First make one reference image, then turn that exact image into one 3D mesh.

One workshop building, 6 m wide, 3 m tall, 6 m deep, baked clay #C97B4A. One plain door.

Use only this building and its door. Do not add tools, benches, signs, people, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game building. Real meters. Bottom at height 0. Door facing the camera.

Then convert the approved image into one mesh. Keep 6 m by 3 m by 6 m. Do not add any part that is not in the image.
```

### بيت الماء

- [ ] ناقص
- الملف:
- المقاس: 6 × 4 × 6

```text
First make one reference image, then turn that exact image into one 3D mesh.

One water house, 6 m wide, 4 m tall, 6 m deep, plaster #E9B872. One plain door.

Use only this building and its door. Do not add a pump, a roof tank, a sign, people, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game building. Real meters. Bottom at height 0. Door facing the camera.

Then convert the approved image into one mesh. Keep 6 m by 4 m by 6 m. Do not add any part that is not in the image.
```

### لوحة الماء

- [ ] ناقص
- الملف:
- المقاس: 2 × 1.2 × 0.1

```text
First make one reference image, then turn that exact image into one 3D mesh.

One blank board, 2 m wide, 1.2 m tall, 10 cm thick, ink blue #1E2D4D.

Use only this board. Do not add writing, a stand, a wall, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Face toward the camera.

Then convert the approved image into one mesh. Keep 2 m by 1.2 m by 0.1 m. Do not add any part that is not in the image.
```

### مخبز حسّان

- [ ] ناقص
- الملف:
- المقاس: 8 × 4 × 6

```text
First make one reference image, then turn that exact image into one 3D mesh.

One bakery building, 8 m wide, 4 m tall, 6 m deep, plaster #E9B872. One plain door.

Use only this building and its door. Do not add bread, an awning, a sign, people, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game building. Real meters. Bottom at height 0. Door facing the camera.

Then convert the approved image into one mesh. Keep 8 m by 4 m by 6 m. Do not add any part that is not in the image.
```

### ورشة باسل

- [ ] ناقص
- الملف:
- المقاس: 6 × 3 × 6

```text
First make one reference image, then turn that exact image into one 3D mesh.

One inventor workshop, 6 m wide, 3 m tall, 6 m deep, baked clay #C97B4A. One plain door.

Use only this building and its door. Do not add machines, tools, signs, people, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game building. Real meters. Bottom at height 0. Door facing the camera.

Then convert the approved image into one mesh. Keep 6 m by 3 m by 6 m. Do not add any part that is not in the image.
```

### ورشة عمار

- [ ] ناقص
- الملف:
- المقاس: 6 × 3 × 6

```text
First make one reference image, then turn that exact image into one 3D mesh.

One workshop building, 6 m wide, 3 m tall, 6 m deep, baked clay #C97B4A. One plain door.

Use only this building and its door. Do not add goods, signs, people, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game building. Real meters. Bottom at height 0. Door facing the camera.

Then convert the approved image into one mesh. Keep 6 m by 3 m by 6 m. Do not add any part that is not in the image.
```

### صف البيوت الأول

- [ ] ناقص
- الملف:
- المقاس: 6 × 4 × 28

```text
First make one reference image, then turn that exact image into one 3D mesh.

One long row of houses, 6 m wide, 4 m tall, 28 m long, plaster #E9B872. Repeat the same plain door along the long side. No other openings.

Use only this row and those doors. Do not add balconies, shops, people, plants, signs, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game building. Real meters. Bottom at height 0. Long side facing the camera.

Then convert the approved image into one mesh. Keep 6 m by 4 m by 28 m. Do not add any part that is not in the image.
```

### صف البيوت الثاني

- [ ] ناقص
- الملف:
- المقاس: 6 × 4 × 20

```text
First make one reference image, then turn that exact image into one 3D mesh.

One row of houses, 6 m wide, 4 m tall, 20 m long, plaster #E9B872. Repeat the same plain door along the long side. No other openings.

Use only this row and those doors. Do not add balconies, shops, people, plants, signs, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game building. Real meters. Bottom at height 0. Long side facing the camera.

Then convert the approved image into one mesh. Keep 6 m by 4 m by 20 m. Do not add any part that is not in the image.
```

### عربة الماء

- [ ] ناقص
- الملف:
- المقاس: 3 × 1.5 × 3.6

```text
First make one reference image, then turn that exact image into one 3D mesh.

One water cart, 3 m wide, 1.5 m high, 3.6 m long, copper #B87333. One tank and two axles.

Use only this cart. Do not add a horse, a driver, cargo, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom of the wheels at height 0. Side facing the camera.

Then convert the approved image into one mesh. Keep 3 m by 1.5 m by 3.6 m. Do not add any part that is not in the image.
```

### ذراع الجسر

- [ ] ناقص
- الملف:
- المقاس: 4.5 × 0.3 × 3
- تُستخدم مرتين: ذراع في القرية وذراع على الجسر. المجسم واحد.

```text
First make one reference image, then turn that exact image into one 3D mesh.

One lifting-bridge arm, 4.5 m long, 0.3 m thick, 3 m wide, copper #B87333. A single beam.

Use only this beam. Do not add chains, water, a second arm, a bridge, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Long side facing the camera.

Then convert the approved image into one mesh. Keep 4.5 m by 0.3 m by 3 m. Do not add any part that is not in the image.
```

### صندوق الخردة

- [ ] ناقص
- الملف:
- المقاس: 1 × 0.6 × 1

```text
First make one reference image, then turn that exact image into one 3D mesh.

One open scrap box, 1 m by 0.6 m high by 1 m, baked clay #C97B4A. Empty.

Use only this box. Do not add tools inside, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Open top visible.

Then convert the approved image into one mesh. Keep 1 m by 0.6 m by 1 m. Do not add any part that is not in the image.
```

### قافلة القرية

- [ ] ناقص
- الملف:
- المقاس: 6 × 2 × 2

```text
First make one reference image, then turn that exact image into one 3D mesh.

One covered wagon, 6 m long, 2 m high, 2 m wide. Clay bed #C97B4A and a plain cloth cover #E9B872.

Use only this wagon. Do not add an animal, a driver, extra cargo, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom of the wheels at height 0. Side facing the camera.

Then convert the approved image into one mesh. Keep 6 m by 2 m by 2 m. Do not add any part that is not in the image.
```

### عمود النحاس

- [ ] ناقص
- الملف:
- المقاس: ارتفاع 12 م، قطر 0.6 م
- يتكرر. المجسم واحد.

```text
First make one reference image, then turn that exact image into one 3D mesh.

One plain pole, 12 m tall, diameter 0.6 m, copper #B87333.

Use only this pole. Do not add wires, a lamp, a crossarm, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Standing upright.

Then convert the approved image into one mesh. Keep height 12 m and diameter 0.6 m. Do not add any part that is not in the image.
```

### المخطط

- [ ] ناقص
- الملف:
- المقاس: 1.4 × 1 × 0.05

```text
First make one reference image, then turn that exact image into one 3D mesh.

One blank sheet, 1.4 m by 1 m, 5 cm thick, plaster color #E9B872.

Use only this sheet. Do not add a drawing, a frame, text, a nameplate, a wall, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Face toward the camera.

Then convert the approved image into one mesh. Keep 1.4 m by 1 m by 0.05 m. Do not add any part that is not in the image.
```

---

## الجسر

### غرفة التحكم

- [ ] ناقص
- الملف:
- المقاس: 6 × 4 × 6

```text
First make one reference image, then turn that exact image into one 3D mesh.

One bridge control house, 6 m wide, 4 m tall, 6 m deep, plaster #E9B872. One plain door.

Use only this building and its door. Do not add a person, a sign, machines outside, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game building. Real meters. Bottom at height 0. Door facing the camera.

Then convert the approved image into one mesh. Keep 6 m by 4 m by 6 m. Do not add any part that is not in the image.
```

### الصندوق الأخضر

- [ ] ناقص
- الملف:
- المقاس: 0.4 × 1.2 × 0.8

```text
First make one reference image, then turn that exact image into one 3D mesh.

One metal control box, 0.4 m wide, 1.2 m tall, 0.8 m deep, green #3CCB6A. One plain door.

Use only this box. Do not add screen text, extra lights, cables, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Door facing the camera.

Then convert the approved image into one mesh. Keep 0.4 m by 1.2 m by 0.8 m. Do not add any part that is not in the image.
```

### عربة الكابل

- [ ] ناقص
- الملف:
- المقاس: 1.6 × 1.6 × 1.6

```text
First make one reference image, then turn that exact image into one 3D mesh.

One cable-car cabin, a 1.6 m cube, copper #B87333. Closed box with one opening.

Use only this cabin. Do not add a cable, a tower, a passenger, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Opening facing the camera.

Then convert the approved image into one mesh. Keep 1.6 m on each side. Do not add any part that is not in the image.
```

### الوحدة المحلية

- [ ] ناقص
- الملف:
- المقاس: 1.2 × 1.8 × 0.8

```text
First make one reference image, then turn that exact image into one 3D mesh.

One local control cabinet, 1.2 m wide, 1.8 m tall, 0.8 m deep. Clay body #C97B4A, copper front #B87333.

Use only this cabinet. Do not add a separate hand, a lamp, a person, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Front facing the camera.

Then convert the approved image into one mesh. Keep 1.2 m by 1.8 m by 0.8 m. Do not add any part that is not in the image.
```

### الشبكة النحاسية

- [ ] ناقص
- الملف:
- المقاس: 1 × 1 × 0.05

```text
First make one reference image, then turn that exact image into one 3D mesh.

One grid plate, 1 m by 1 m, 5 cm thick, copper #B87333. A plain lattice.

Use only this plate. Do not add a frame scene, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Face toward the camera.

Then convert the approved image into one mesh. Keep 1 m by 1 m by 0.05 m. Do not add any part that is not in the image.
```

### يد الدفع

- [ ] ناقص
- الملف:
- المقاس: 0.25 × 1.2 × 0.25

```text
First make one reference image, then turn that exact image into one 3D mesh.

One push lever shaped as a single mechanical hand on a post, 0.25 m wide, 1.2 m tall, 0.25 m deep, copper #B87333.

Use only this lever. Do not add a body, a surrounding machine, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Front facing the camera.

Then convert the approved image into one mesh. Keep 0.25 m by 1.2 m by 0.25 m. Do not add any part that is not in the image.
```

### المكبس

- [ ] ناقص
- الملف:
- المقاس: 0.35 × 0.35 × 0.35

```text
First make one reference image, then turn that exact image into one 3D mesh.

One plunger, 35 cm on each side, copper #B87333, with one round press top.

Use only this plunger. Do not add a machine around it, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Front facing the camera.

Then convert the approved image into one mesh. Keep 0.35 m on each side. Do not add any part that is not in the image.
```

### حامل الدليل

- [ ] ناقص
- الملف:
- المقاس: 0.6 × 1 × 0.4

```text
First make one reference image, then turn that exact image into one 3D mesh.

One reading stand, 0.6 m wide, 1 m tall, 0.4 m deep, baked clay #C97B4A. Empty top.

Use only this stand. Do not add a book, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Front facing the camera.

Then convert the approved image into one mesh. Keep 0.6 m by 1 m by 0.4 m. Do not add any part that is not in the image.
```

### ورقة الدليل

- [ ] ناقص
- الملف:
- المقاس: 0.4 × 0.05 × 0.3

```text
First make one reference image, then turn that exact image into one 3D mesh.

One blank manual lying flat, 0.4 m by 0.3 m, 5 cm thick, plaster color #E9B872.

Use only this manual. Do not add words, diagrams, a stand, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0.

Then convert the approved image into one mesh. Keep 0.4 m by 0.05 m by 0.3 m. Do not add any part that is not in the image.
```

### عربة القافلة

- [ ] ناقص
- الملف:
- المقاس: 3 × 2 × 2
- تتكرر ثلاث مرات على الجسر. المجسم واحد، لا تغيّره.

```text
First make one reference image, then turn that exact image into one 3D mesh.

One caravan wagon, 3 m long, 2 m high, 2 m wide. Clay bed #C97B4A and a plain cloth cover #E9B872.

Use only this wagon. Do not add an animal, a driver, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom of the wheels at height 0. Side facing the camera.

Then convert the approved image into one mesh. Keep 3 m by 2 m by 2 m. Do not add any part that is not in the image.
```

---

## المدينة الميتة

برج واحد في كل أمر. اللون `#59626F` فقط. من دون نوافذ مضاءة.

### برج 12 × 30 × 12

- [ ] ناقص
- الملف:

```text
First make one reference image, then turn that exact image into one 3D mesh.

One distant tower block, 12 m wide, 30 m tall, 12 m deep, solid iron gray #59626F. A few flat setbacks. No lit windows.

Use only this tower. Do not add red lights, people, streets, a ground plane, text, a nameplate, or a display base. Plain background. Stylized silhouette. Real meters. Bottom at height 0.

Then convert the approved image into one mesh. Keep 12 m by 30 m by 12 m. Do not add any part that is not in the image.
```

### برج 10 × 44 × 10

- [ ] ناقص
- الملف:

```text
First make one reference image, then turn that exact image into one 3D mesh.

One distant tower block, 10 m wide, 44 m tall, 10 m deep, solid iron gray #59626F. A few flat setbacks. No lit windows.

Use only this tower. Do not add red lights, people, streets, a ground plane, text, a nameplate, or a display base. Plain background. Stylized silhouette. Real meters. Bottom at height 0.

Then convert the approved image into one mesh. Keep 10 m by 44 m by 10 m. Do not add any part that is not in the image.
```

### برج 16 × 24 × 14

- [ ] ناقص
- الملف:

```text
First make one reference image, then turn that exact image into one 3D mesh.

One distant tower block, 16 m wide, 24 m tall, 14 m deep, solid iron gray #59626F. A few flat setbacks. No lit windows.

Use only this tower. Do not add red lights, people, streets, a ground plane, text, a nameplate, or a display base. Plain background. Stylized silhouette. Real meters. Bottom at height 0.

Then convert the approved image into one mesh. Keep 16 m by 24 m by 14 m. Do not add any part that is not in the image.
```

### برج 8 × 36 × 8

- [ ] ناقص
- الملف:

```text
First make one reference image, then turn that exact image into one 3D mesh.

One distant tower block, 8 m wide, 36 m tall, 8 m deep, solid iron gray #59626F. A few flat setbacks. No lit windows.

Use only this tower. Do not add red lights, people, streets, a ground plane, text, a nameplate, or a display base. Plain background. Stylized silhouette. Real meters. Bottom at height 0.

Then convert the approved image into one mesh. Keep 8 m by 36 m by 8 m. Do not add any part that is not in the image.
```

### برج 14 × 20 × 14

- [ ] ناقص
- الملف:

```text
First make one reference image, then turn that exact image into one 3D mesh.

One distant tower block, 14 m wide, 20 m tall, 14 m deep, solid iron gray #59626F. A few flat setbacks. No lit windows.

Use only this tower. Do not add red lights, people, streets, a ground plane, text, a nameplate, or a display base. Plain background. Stylized silhouette. Real meters. Bottom at height 0.

Then convert the approved image into one mesh. Keep 14 m by 20 m by 14 m. Do not add any part that is not in the image.
```

---

## شخص وآلة

### سلمى

- [ ] ناقص
- الملف:
- الطول: 1.7 م
- القصة لا تصف ثيابها. الأمر يبقيها قائدة قافلة بثياب سفر بسيطة فقط.

```text
First make one reference image, then turn that exact image into one 3D mesh.

One adult woman, caravan leader, 1.7 m tall. Practical travel coat in clay #C97B4A and plaster #E9B872, one shoulder bag, boots. Standing neutral, front view.

Use only this woman. Do not add a weapon, an animal, jewelry, a second person, a romance pose, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game character. Real meters. Feet at height 0. Face toward the camera.

Then convert the approved image into one rigged-ready mesh. Keep height 1.7 m. Do not add any part that is not in the image. No nameplate.
```

### وحدة الحراسة

- [ ] ناقص
- الملف:
- المقاس: 1.2 × 1.8 × 0.8

```text
First make one reference image, then turn that exact image into one 3D mesh.

One guard machine, 1.2 m wide, 1.8 m tall, 0.8 m deep. Iron gray body #59626F, copper joints #B87333. No face. It reads as plates that can come apart. One short arm only.

Use only this machine. Do not add blood, a weapon larger than the short arm, a person, text, a nameplate, ground, or a display base. Plain background. Stylized hand-painted game prop. Real meters. Bottom at height 0. Front facing the camera.

Then convert the approved image into one mesh. Keep 1.2 m by 1.8 m by 0.8 m. Do not add any part that is not in the image.
```
