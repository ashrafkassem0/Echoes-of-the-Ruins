import bpy
import addon_utils
from math import radians

bpy.ops.wm.read_factory_settings(use_empty=True)
addon_utils.enable("io_scene_gltf2", default_set=True)
bpy.ops.import_scene.gltf(filepath=r"D:\english\game-v2\game-src-r1\assets\characters\nader\model.glb")
obj = next(o for o in bpy.data.objects if o.type == "MESH")
coords = [(obj.matrix_world @ v.co) for v in obj.data.vertices]

z_lo, z_hi = -0.90, 0.90
bands = 18
span = (z_hi - z_lo) / bands
slices = [[] for _ in range(bands)]
for co in coords:
    i = min(bands - 1, max(0, int((co.z - z_lo) / span)))
    slices[i].append(co)

print("SLICE z0 z1 count xmin xmax ymin ymax")
for i, pts in enumerate(slices):
    z0 = z_lo + i * span
    if not pts:
        print(f"{i} {z0:.2f} empty")
        continue
    xs = [p.x for p in pts]
    ys = [p.y for p in pts]
    print(f"{i} {z0:.2f} {z0+span:.2f} {len(pts)} {min(xs):.3f} {max(xs):.3f} {min(ys):.3f} {max(ys):.3f}")

scene = bpy.context.scene
scene.render.engine = "BLENDER_WORKBENCH"
scene.render.resolution_x = 720
scene.render.resolution_y = 1080
scene.render.film_transparent = False
scene.display.shading.light = "STUDIO"
scene.display.shading.color_type = "TEXTURE"
scene.display.shading.show_shadows = False

cam_data = bpy.data.cameras.new("Cam")
cam_data.type = "ORTHO"
cam_data.ortho_scale = 2.15
cam = bpy.data.objects.new("Cam", cam_data)
scene.collection.objects.link(cam)
scene.camera = cam

views = {
    "front": ((0, -3.2, 0.05), (radians(90), 0, 0)),
    "back": ((0, 3.2, 0.05), (radians(90), 0, radians(180))),
    "side": ((3.2, 0, 0.05), (radians(90), 0, radians(90))),
}
out_dir = r"D:\english\game-v2\game-src-r1\scripts\tools"
for name, (loc, rot) in views.items():
    cam.location = loc
    cam.rotation_euler = rot
    scene.render.filepath = out_dir + "\\_nader_" + name + ".png"
    bpy.ops.render.render(write_still=True)
    print("WROTE", scene.render.filepath)
print("DONE")
