import bpy
import numpy as np

SRC = r"D:\english\game-v2\game-src-r1\assets\buildings\home\home_walls.glb"
OUT = SRC
SX = 2.500625
SY = 0.964817
SZ = 2.191952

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
mesh = obj.data
co = np.empty(len(mesh.vertices) * 3, dtype=np.float64)
mesh.vertices.foreach_get("co", co)
verts = co.reshape(-1, 3)
baked = np.empty_like(verts)
baked[:, 0] = SZ * verts[:, 1]
baked[:, 1] = -SX * verts[:, 0]
baked[:, 2] = SY * verts[:, 2]
print("BAKED", baked.min(axis=0), baked.max(axis=0), flush=True)
mesh.vertices.foreach_set("co", baked.reshape(-1))
mesh.update()
bpy.ops.object.select_all(action="DESELECT")
obj.select_set(True)
bpy.ops.export_scene.gltf(
    filepath=OUT,
    export_format="GLB",
    use_selection=True,
    export_yup=True,
    export_materials="NONE",
)
print("EXPORTED", flush=True)
