import bpy
import numpy as np

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=r"C:\Users\ashka\Downloads\home.glb")
obj = next(o for o in bpy.data.objects if o.type == "MESH")
bpy.context.view_layer.objects.active = obj
obj.select_set(True)
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
n = len(obj.data.vertices)
co = np.empty(n * 3, dtype=np.float64)
obj.data.vertices.foreach_get("co", co)
verts = co.reshape(-1, 3)
print("BMIN", np.round(verts.min(0), 3), flush=True)
print("BMAX", np.round(verts.max(0), 3), flush=True)
print("SIZE", np.round(verts.max(0) - verts.min(0), 3), flush=True)
no = np.empty(n * 3, dtype=np.float64)
obj.data.vertices.foreach_get("normal", no)
normals = no.reshape(-1, 3)
up = normals[:, 2] > 0.7
down = normals[:, 2] < -0.7
print("UP", int(up.sum()), "DOWN", int(down.sum()), "SIDE", int((~up & ~down).sum()), flush=True)
mat = obj.data.materials[0]
print("MAT", mat.name, mat.use_nodes, flush=True)
if mat.node_tree:
    for node in mat.node_tree.nodes:
        print("NODE", node.type, node.name, flush=True)
uv = obj.data.uv_layers.active.data
print("UV_COUNT", len(uv), flush=True)
