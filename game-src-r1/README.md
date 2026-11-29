# Echoes of the Ruins

## نسخة Godot المجمّدة
4.7.2.stable.official.ed1daf0bf
لا ترقية أثناء البناء دون المالك.

## الأوامر (من جذر المستودع)
- استيراد: `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/import.ps1`
- اختبارات: `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/test.ps1`
- فحص القواعد: `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/check.ps1`
- تشغيل: `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/run.ps1`
- بناء Windows Debug: `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/export_win.ps1`

## الجهاز المرجعي
GPU: NVIDIA GeForce RTX 5050 Laptop GPU
المشهد: village، الفتحة: night، المدة: 60 ث

| الحالة | msaa_3d | screen_space_aa | use_taa | avg_ms | max_ms | avg_draw_calls | video_mem_mb |
|---|---|---|---|---|---|---|---|
| 1 | off | off | false | 6.14 | 100.00 | 19.0 | 140.7 |
| 2 | 4x | off | false | 6.09 | 116.67 | 19.0 | 242.2 |
| 3 | off | fxaa | false | 6.09 | 100.00 | 19.0 | 140.7 |
| 4 | off | off | true | 6.10 | 139.11 | 19.0 | 191.3 |

الاختيار: [MEASURE] يكتبه المالك بعد النظر.
target_frame_ms: null حتى المرحلة الأخيرة.