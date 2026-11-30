import math
import bpy
import addon_utils
import bmesh
import numpy as np
from mathutils import Vector

SRC = r"D:\english\game-v2\game-src-r1\assets\characters\nader\model.glb"
OUT = r"D:\english\game-v2\game-src-r1\assets\characters\nader\nader_rigged.glb"
SHOTS = r"D:\english\game-v2\game-src-r1\scripts\tools"


def log(msg):
    print(msg, flush=True)


bpy.ops.wm.read_factory_settings(use_empty=True)
addon_utils.enable("io_scene_gltf2", default_set=True)
bpy.ops.import_scene.gltf(filepath=SRC)
obj = max((o for o in bpy.data.objects if o.type == "MESH"), key=lambda o: len(o.data.vertices))
bpy.context.view_layer.objects.active = obj
obj.select_set(True)
if obj.parent:
    bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
log("IMPORTED %d polys %d" % (len(obj.data.vertices), len(obj.data.polygons)))

co = np.empty(len(obj.data.vertices) * 3, dtype=np.float64)
obj.data.vertices.foreach_get("co", co)
zmin = float(co[2::3].min())
co[2::3] -= zmin
obj.data.vertices.foreach_set("co", co)
obj.data.update()
log("LIFTED %0.3f" % zmin)
verts = co.reshape(-1, 3)
# The wooden nameplate sits on the ground in front of the boots.
board = (verts[:, 2] < 0.18) & ((verts[:, 1] < -0.06) | (verts[:, 1] > 0.32) | ((verts[:, 2] < 0.05) & (np.abs(verts[:, 0]) < 0.07)))
if board.any():
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bm.verts.ensure_lookup_table()
    doomed = [bm.verts[int(i)] for i in np.flatnonzero(board)]
    bmesh.ops.delete(bm, geom=doomed, context="VERTS")
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.update()
    co = np.empty(len(obj.data.vertices) * 3, dtype=np.float64)
    obj.data.vertices.foreach_get("co", co)
    verts = co.reshape(-1, 3)
    log("BOARD_DELETED %d" % int(board.sum()))


def band(mask, z0, z1):
    pts = verts[mask]
    if len(pts) == 0:
        return None
    sel = pts[(pts[:, 2] >= z0) & (pts[:, 2] < z1)]
    if len(sel) < 8:
        return None
    return sel.mean(axis=0)


joints = {}
for side, positive in (("L", True), ("R", False)):
    side_x = verts[:, 0] > 0.12 if positive else verts[:, 0] < -0.12
    sign = 1.0 if positive else -1.0
    arm_m = side_x & (verts[:, 2] > 0.75) & (verts[:, 2] < 1.55) & (verts[:, 1] > -0.22) & (verts[:, 1] < 0.30)
    shoulder = band(arm_m, 1.28, 1.50) 
    elbow = band(arm_m, 1.05, 1.28)
    hand = band(arm_m, 0.72, 1.05)
    if shoulder is None:
        shoulder = np.array([0.22 * sign, -0.02, 1.36])
    if elbow is None:
        elbow = shoulder + np.array([0.03 * sign, 0.04, -0.18])
    if hand is None:
        hand = elbow + np.array([0.0, 0.05, -0.16])
    joints["shoulder." + side] = shoulder
    joints["elbow." + side] = elbow
    joints["hand." + side] = hand
    leg_x = (verts[:, 0] > 0.03) if positive else (verts[:, 0] < -0.03)
    leg_m = leg_x & (np.abs(verts[:, 0]) < 0.26) & (verts[:, 1] > -0.15) & (verts[:, 1] < 0.30)
    hip = band(leg_m, 0.90, 1.10)
    knee = band(leg_m, 0.44, 0.64)
    ankle = band(leg_m, 0.06, 0.22)
    if hip is None:
        hip = np.array([0.09 * sign, 0.0, 0.96])
    if knee is None:
        knee = np.array([hip[0], 0.02, 0.52])
    if ankle is None:
        ankle = np.array([hip[0], -0.02, 0.10])
    joints["hip." + side] = hip
    joints["knee." + side] = knee
    joints["ankle." + side] = ankle
    log("JOINTS %s arm %d leg %d" % (side, int(arm_m.sum()), int(leg_m.sum())))

arm_data = bpy.data.armatures.new("Armature")
arm = bpy.data.objects.new("Armature", arm_data)
bpy.context.scene.collection.objects.link(arm)
bpy.context.view_layer.objects.active = arm
bpy.ops.object.mode_set(mode="EDIT")


def add_bone(name, head, tail, parent=None):
    bone = arm_data.edit_bones.new(name)
    bone.head = Vector((float(head[0]), float(head[1]), float(head[2])))
    bone.tail = Vector((float(tail[0]), float(tail[1]), float(tail[2])))
    if (bone.tail - bone.head).length < 0.05:
        bone.tail = bone.head + Vector((0.0, -0.02, 0.08))
    bone.align_roll(Vector((0.0, -1.0, 0.0)))
    if parent:
        bone.parent = arm_data.edit_bones[parent]


add_bone("hips", (0, 0, 0.98), (0, 0.01, 1.14))
add_bone("spine", (0, 0.01, 1.14), (0, 0.02, 1.30), "hips")
add_bone("chest", (0, 0.02, 1.30), (0, 0, 1.48), "spine")
add_bone("neck", (0, 0, 1.48), (0, -0.01, 1.58), "chest")
add_bone("head", (0, -0.01, 1.58), (0, -0.02, 1.76), "neck")
for side in ("L", "R"):
    add_bone("upper_arm." + side, joints["shoulder." + side], joints["elbow." + side], "chest")
    add_bone("forearm." + side, joints["elbow." + side], joints["hand." + side], "upper_arm." + side)
    hand = joints["hand." + side]
    elbow = joints["elbow." + side]
    add_bone("hand." + side, hand, hand + (hand - elbow) * 0.45, "forearm." + side)
    add_bone("thigh." + side, joints["hip." + side], joints["knee." + side], "hips")
    add_bone("shin." + side, joints["knee." + side], joints["ankle." + side], "thigh." + side)
    ankle = joints["ankle." + side]
    add_bone("foot." + side, ankle, ankle + np.array([0.0, -0.14, -0.02]), "shin." + side)
bpy.ops.object.mode_set(mode="OBJECT")

bpy.ops.object.select_all(action="DESELECT")
obj.select_set(True)
arm.select_set(True)
bpy.context.view_layer.objects.active = arm
bpy.ops.object.select_all(action="DESELECT")
obj.select_set(True)
arm.select_set(True)
bpy.context.view_layer.objects.active = arm
obj.parent = arm
if not any(m.type == "ARMATURE" for m in obj.modifiers):
    mod = obj.modifiers.new("Armature", "ARMATURE")
    mod.object = arm
for group in list(obj.vertex_groups):
    obj.vertex_groups.remove(group)
bone_specs = []
for bone in arm.data.bones:
    radius = 0.2
    if bone.name.startswith(("upper_arm", "forearm", "hand")):
        radius = 0.1
    elif bone.name.startswith("thigh"):
        radius = 0.14
    elif bone.name.startswith(("shin", "foot")):
        radius = 0.11
    elif bone.name == "head":
        radius = 0.24
    bone_specs.append((bone.name, np.array(bone.head_local), np.array(bone.tail_local), radius))
groups = {name: obj.vertex_groups.new(name=name) for name, *_r in bone_specs}
n = len(obj.data.vertices)
flat = np.empty(n * 3, dtype=np.float64)
obj.data.vertices.foreach_get("co", flat)
points = flat.reshape(-1, 3)
heads = np.array([spec[1] for spec in bone_specs])
tails = np.array([spec[2] for spec in bone_specs])
radii = np.array([spec[3] for spec in bone_specs])
ab = tails - heads
ab_len2 = np.maximum(np.einsum("ij,ij->i", ab, ab), 1e-8)
weights = np.zeros((n, len(bone_specs)), dtype=np.float32)
for start in range(0, n, 20000):
    end = min(n, start + 20000)
    pts = points[start:end]
    rel = pts[:, None, :] - heads[None, :, :]
    t = np.clip(np.einsum("vij,ij->vi", rel, ab) / ab_len2, 0.0, 1.0)
    closest = heads[None, :, :] + t[:, :, None] * ab[None, :, :]
    dist = np.linalg.norm(pts[:, None, :] - closest, axis=2)
    weights[start:end] = np.clip(1.0 - dist / radii, 0.0, 1.0) ** 2
    log("WEIGHT_CHUNK %d" % end)
top = np.argpartition(-weights, 3, axis=1)[:, :4]
mask = np.zeros_like(weights, dtype=bool)
mask[np.arange(n)[:, None], top] = True
weights = np.where(mask, weights, 0.0)
names = [spec[0] for spec in bone_specs]
foot_l = names.index("foot.L")
foot_r = names.index("foot.R")
boot = points[:, 2] < 0.28
left_boot = boot & (points[:, 0] >= 0.0)
right_boot = boot & (points[:, 0] < 0.0)
weights[left_boot] = 0.0
weights[left_boot, foot_l] = 1.0
weights[right_boot] = 0.0
weights[right_boot, foot_r] = 1.0
log("BOOTS_LOCKED %d" % int(boot.sum()))
totals = weights.sum(axis=1, keepdims=True)
empty = totals[:, 0] < 1e-5
totals[empty] = 1.0
weights /= totals
weights[empty, 0] = 1.0
level = np.clip(np.rint(weights * 16.0), 0, 16).astype(np.int32)
for bi, spec in enumerate(bone_specs):
    group = groups[spec[0]]
    for step in range(1, 17):
        idx = np.flatnonzero(level[:, bi] == step)
        if len(idx):
            group.add(idx.tolist(), step / 16.0, "REPLACE")
log("MANUAL_WEIGHTS")

bpy.context.view_layer.objects.active = arm
bpy.ops.object.mode_set(mode="POSE")
for pb in arm.pose.bones:
    pb.rotation_mode = "XYZ"


def clear_pose():
    for pb in arm.pose.bones:
        pb.rotation_euler = (0.0, 0.0, 0.0)
        pb.location = (0.0, 0.0, 0.0)


def key_all(frame):
    for pb in arm.pose.bones:
        pb.keyframe_insert(data_path="rotation_euler", frame=frame)
        if pb.name == "hips":
            pb.keyframe_insert(data_path="location", frame=frame)


def pose_walk(swing, bob):
    clear_pose()
    arm.pose.bones["thigh.L"].rotation_euler.x = -0.32 * swing
    arm.pose.bones["thigh.R"].rotation_euler.x = 0.32 * swing
    arm.pose.bones["shin.L"].rotation_euler.x = 0.55 * max(0.0, -swing)
    arm.pose.bones["shin.R"].rotation_euler.x = 0.55 * max(0.0, swing)
    arm.pose.bones["foot.L"].rotation_euler.x = 0.0
    arm.pose.bones["foot.R"].rotation_euler.x = 0.0
    arm.pose.bones["upper_arm.L"].rotation_euler.x = 0.22 * swing
    arm.pose.bones["upper_arm.R"].rotation_euler.x = -0.22 * swing
    arm.pose.bones["forearm.L"].rotation_euler.x = 0.25 * max(0.0, swing)
    arm.pose.bones["forearm.R"].rotation_euler.x = 0.25 * max(0.0, -swing)
    arm.pose.bones["spine"].rotation_euler.z = 0.05 * swing
    arm.pose.bones["hips"].location.z = bob


walk = bpy.data.actions.new("walk")
walk.use_fake_user = True
idle = bpy.data.actions.new("idle")
idle.use_fake_user = True
arm.animation_data_create()
arm.animation_data.action = walk
for frame in range(1, 22):
    phase = (frame - 1) / 20.0 * math.tau
    pose_walk(math.cos(phase), 0.015 * abs(math.sin(phase)))
    key_all(frame)
arm.animation_data.action = idle
for frame in range(1, 41):
    clear_pose()
    breath = math.sin((frame - 1) / 40.0 * math.tau)
    arm.pose.bones["chest"].rotation_euler.x = 0.02 * breath
    key_all(frame)
log("ACTIONS_READY")
bpy.ops.object.mode_set(mode="OBJECT")
bpy.ops.object.select_all(action="DESELECT")
obj.select_set(True)
bpy.context.view_layer.objects.active = obj
bpy.ops.object.shade_smooth()
scene = bpy.context.scene
scene.render.engine = "BLENDER_WORKBENCH"
scene.render.resolution_x = 640
scene.render.resolution_y = 960
scene.display.shading.light = "STUDIO"
scene.display.shading.color_type = "TEXTURE"
cam_data = bpy.data.cameras.new("Cam")
cam_data.type = "ORTHO"
cam_data.ortho_scale = 2.15
cam = bpy.data.objects.new("Cam", cam_data)
scene.collection.objects.link(cam)
scene.camera = cam
arm.animation_data.action = walk
for frame, view, loc, rot in (
    (1, "f1", (0.0, -3.5, 0.9), (math.radians(90), 0.0, 0.0)),
    (11, "f11", (0.0, -3.5, 0.9), (math.radians(90), 0.0, 0.0)),
    (6, "s6", (3.5, 0.0, 0.9), (math.radians(90), 0.0, math.radians(90))),
):
    scene.frame_set(frame)
    cam.location = loc
    cam.rotation_euler = rot
    scene.render.filepath = SHOTS + "\\_walk_" + view + ".png"
    bpy.ops.render.render(write_still=True)
    log("SHOT " + view)

bpy.ops.object.select_all(action="DESELECT")
arm.select_set(True)
obj.select_set(True)
bpy.context.view_layer.objects.active = arm
try:
    bpy.ops.export_scene.gltf(
        filepath=OUT,
        export_format="GLB",
        use_selection=True,
        export_animations=True,
        export_skins=True,
        export_yup=True,
        export_animation_mode="ACTIONS",
    )
except TypeError as exc:
    log("EXPORT_RETRY %s" % exc)
    bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", use_selection=True, export_animations=True, export_skins=True, export_yup=True)
log("EXPORTED")
