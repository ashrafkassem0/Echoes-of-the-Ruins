import os
import bpy
import numpy as np

SRC = r"C:\Users\ashka\Downloads\home.glb"
OUT_DIR = r"D:\english\game-v2\game-src-r1\assets\buildings\home"
OUT = os.path.join(OUT_DIR, "home.glb")
os.makedirs(OUT_DIR, exist_ok=True)

PLASTER = (0.913725, 0.721569, 0.447059, 1.0)
CLAY = (0.788235, 0.482353, 0.290196, 1.0)


def log(msg):
    print(msg, flush=True)


def make_image(name, color):
    size = 1024
    yy, xx = np.mgrid[0:size, 0:size]
    grain = (
        0.86
        + 0.07 * np.sin(xx / 17.0)
        + 0.05 * np.sin(yy / 29.0)
        + 0.04 * np.sin((xx + yy) / 13.0)
    )
    grain = np.clip(grain, 0.72, 1.0).astype(np.float32)
    rgba = np.zeros((size, size, 4), dtype=np.float32)
    rgba[:, :, 0] = grain * color[0]
    rgba[:, :, 1] = grain * color[1]
    rgba[:, :, 2] = grain * color[2]
    rgba[:, :, 3] = 1.0
    image = bpy.data.images.new(name, size, size, alpha=True)
    image.colorspace_settings.name = "sRGB"
    image.pixels.foreach_set(np.flipud(rgba).ravel())
    image.filepath_raw = os.path.join(OUT_DIR, name + ".png")
    image.file_format = "PNG"
    image.save()
    image.pack()
    return image


def textured(name, image):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    links = mat.node_tree.links
    bsdf = nodes.get("Principled BSDF")
    tex = nodes.new("ShaderNodeTexImage")
    tex.image = image
    links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.9
    bsdf.inputs["Metallic"].default_value = 0.0
    return mat


bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
obj = next(o for o in bpy.data.objects if o.type == "MESH")
bpy.context.view_layer.objects.active = obj
obj.select_set(True)
if obj.parent:
    bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

mesh = obj.data
count = len(mesh.vertices)
co = np.empty(count * 3, dtype=np.float64)
mesh.vertices.foreach_get("co", co)
verts = co.reshape(-1, 3)
loops = np.empty(len(mesh.loops), dtype=np.int32)
mesh.loops.foreach_get("vertex_index", loops)
tris = loops.reshape(-1, 3)
centers = verts[tris].mean(axis=1)
edges = np.cross(verts[tris[:, 1]] - verts[tris[:, 0]], verts[tris[:, 2]] - verts[tris[:, 0]])
length = np.linalg.norm(edges, axis=1)
length[length < 1e-8] = 1.0
normals = edges / length[:, None]

xmin, ymin, zmin = verts.min(axis=0)
xmax, ymax, zmax = verts.max(axis=0)
log("SIZE %0.3f %0.3f %0.3f" % (xmax - xmin, ymax - ymin, zmax - zmin))
margin = 0.16
shell = (
    (np.abs(centers[:, 0] - xmin) < margin)
    | (np.abs(centers[:, 0] - xmax) < margin)
    | (np.abs(centers[:, 1] - ymin) < margin)
    | (np.abs(centers[:, 1] - ymax) < margin)
)
vertical = np.abs(normals[:, 2]) < 0.45
for label, mask in (
    ("xmin", vertical & (np.abs(centers[:, 0] - xmin) < margin)),
    ("xmax", vertical & (np.abs(centers[:, 0] - xmax) < margin)),
    ("ymin", vertical & (np.abs(centers[:, 1] - ymin) < margin)),
    ("ymax", vertical & (np.abs(centers[:, 1] - ymax) < margin)),
):
    log("SIDE %s %d" % (label, int(mask.sum())))

floor = (normals[:, 2] > 0.5) & (centers[:, 2] < zmin + 0.4)
partition = vertical & ~shell
clay = floor | partition | (normals[:, 2] < -0.5)
log("CLAY %d PLASTER %d" % (int(clay.sum()), int((~clay).sum())))

plaster_img = make_image("home_plaster", PLASTER)
clay_img = make_image("home_clay", CLAY)
mesh.materials.clear()
mesh.materials.append(textured("plaster", plaster_img))
mesh.materials.append(textured("clay", clay_img))
index = np.where(clay, 1, 0).astype(np.int32)
mesh.polygons.foreach_set("material_index", index)
check = np.empty(len(mesh.polygons), dtype=np.int32)
mesh.polygons.foreach_get("material_index", check)
log("INDEX clay %d plaster %d" % (int((check == 1).sum()), int((check == 0).sum())))

floor_top = float(np.percentile(centers[floor, 2], 90))
log("FLOOR_TOP %0.4f ABOVE %0.4f" % (floor_top - zmin, zmax - floor_top))
verts[:, 2] -= floor_top
mesh.vertices.foreach_set("co", verts.reshape(-1))
mesh.update()

bpy.ops.object.select_all(action="DESELECT")
obj.select_set(True)
bpy.ops.export_scene.gltf(
    filepath=OUT,
    export_format="GLB",
    use_selection=True,
    export_yup=True,
    export_materials="EXPORT",
    export_image_format="AUTO",
)
log("EXPORTED")
