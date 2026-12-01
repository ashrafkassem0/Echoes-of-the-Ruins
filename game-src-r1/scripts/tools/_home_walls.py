import bpy

SRC = r"D:\english\game-v2\game-src-r1\assets\buildings\home\home.glb"
OUT = r"D:\english\game-v2\game-src-r1\assets\buildings\home\home_walls.glb"


def log(msg):
    print(msg, flush=True)


bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
meshes = [o for o in bpy.data.objects if o.type == "MESH"]
bpy.ops.object.select_all(action="DESELECT")
for obj in meshes:
    obj.select_set(True)
bpy.context.view_layer.objects.active = meshes[0]
if len(meshes) > 1:
    bpy.ops.object.join()
obj = bpy.context.view_layer.objects.active
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

import bmesh

bm = bmesh.new()
bm.from_mesh(obj.data)
bm.faces.ensure_lookup_table()
flat = [f for f in bm.faces if abs(f.normal.z) >= 0.45]
bmesh.ops.delete(bm, geom=flat, context="FACES")
loose = [v for v in bm.verts if not v.link_faces]
bmesh.ops.delete(bm, geom=loose, context="VERTS")
bm.to_mesh(obj.data)
bm.free()
obj.data.update()
log("WALL_FACES %d" % len(obj.data.polygons))

dissolve = obj.modifiers.new("flat", "DECIMATE")
dissolve.decimate_type = "DISSOLVE"
dissolve.angle_limit = 0.2
bpy.ops.object.modifier_apply(modifier="flat")
log("DISSOLVED %d" % len(obj.data.polygons))

bpy.ops.object.select_all(action="DESELECT")
obj.select_set(True)
bpy.ops.export_scene.gltf(
    filepath=OUT,
    export_format="GLB",
    use_selection=True,
    export_yup=True,
    export_materials="NONE",
)
log("EXPORTED")
