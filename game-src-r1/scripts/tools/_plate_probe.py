import math
import bpy
import addon_utils
import bmesh
import numpy as np

NAMES = ("maha", "layan", "ammar", "basil")


def sign_mask(verts):
    sign = np.zeros(len(verts), dtype=bool)
    region = (verts[:, 2] < 0.24) & (np.abs(verts[:, 0]) < 0.55) & (verts[:, 1] < 0.05) & (verts[:, 1] > -0.55)
    idx = np.flatnonzero(region)
    if len(idx) < 50:
        return sign
    ys = verts[idx, 1]
    y0 = float(ys.min())
    step = 0.015
    bins = np.floor((ys - y0) / step).astype(np.int32)
    groups = []
    current = []
    last_b = None
    for b in range(int(bins.max()) + 1):
        chosen = idx[bins == b]
        slab = verts[chosen] if len(chosen) else None
        ok = False
        if slab is not None and len(chosen) > 150:
            zmin = float(slab[:, 2].min())
            zspan = float(slab[:, 2].max() - zmin)
            ok = zmin < 0.05 and 0.08 < zspan < 0.24
        if ok and (last_b is None or b == last_b + 1):
            current.append(chosen)
            last_b = b
        else:
            if current:
                groups.append(current)
            current = [chosen] if ok else []
            last_b = b if ok else None
    if current:
        groups.append(current)
    for group in groups:
        chosen = np.concatenate(group)
        slab = verts[chosen]
        xspan = float(slab[:, 0].max() - slab[:, 0].min())
        yspan = float(slab[:, 1].max() - slab[:, 1].min())
        if xspan < 0.16 or yspan > 0.16 or len(chosen) < 600:
            continue
        sign[chosen] = True
        print("  CHAIN n %d x %0.2f y %0.2f z %0.2f" % (len(chosen), xspan, yspan, float(slab[:, 2].max())), flush=True)
    return sign


def load_character(name):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    addon_utils.enable("io_scene_gltf2", default_set=True)
    bpy.ops.import_scene.gltf(filepath=r"C:\Users\ashka\Downloads\models\%s.glb" % name)
    obj = max((o for o in bpy.data.objects if o.type == "MESH"), key=lambda o: len(o.data.vertices))
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    if obj.parent:
        bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    co = np.empty(len(obj.data.vertices) * 3, dtype=np.float64)
    obj.data.vertices.foreach_get("co", co)
    spun_x = co[0::3].copy()
    co[0::3] = co[1::3]
    co[1::3] = -spun_x
    co[2::3] -= float(co[2::3].min())
    co[0::3] -= (float(co[0::3].min()) + float(co[0::3].max())) * 0.5
    obj.data.vertices.foreach_set("co", co)
    obj.data.update()
    return obj, co.reshape(-1, 3)


for name in NAMES:
    obj, verts = load_character(name)
    print(name, flush=True)
    sign = sign_mask(verts)
    print("  SIGN", int(sign.sum()), flush=True)
    if sign.any():
        bm = bmesh.new()
        bm.from_mesh(obj.data)
        bm.verts.ensure_lookup_table()
        doomed = [bm.verts[int(i)] for i in np.flatnonzero(sign)]
        bmesh.ops.delete(bm, geom=doomed, context="VERTS")
        bm.to_mesh(obj.data)
        bm.free()
    height = float(verts[:, 2].max())
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.render.resolution_x = 420
    scene.render.resolution_y = 640
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "TEXTURE"
    cam_data = bpy.data.cameras.new("Cam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = height * 1.05
    cam = bpy.data.objects.new("Cam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    cam.location = (0.0, -3.2, height * 0.22)
    cam.rotation_euler = (math.radians(78), 0.0, 0.0)
    scene.render.filepath = r"D:\english\game-v2\game-src-r1\scripts\tools\_rest_%s.png" % name
    bpy.ops.render.render(write_still=True)
