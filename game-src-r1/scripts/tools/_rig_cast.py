import math
import bpy
import addon_utils
import bmesh
import numpy as np
from mathutils import Vector

ROOT = r"D:\english\game-v2\game-src-r1"
SRC_DIR = r"C:\Users\ashka\Downloads\models"
SHOTS = ROOT + r"\scripts\tools"
NAMES = ("maha", "layan", "ammar", "basil")


def log(msg):
    print(msg, flush=True)


def sign_mask(verts):
    sign = np.zeros(len(verts), dtype=bool)
    region = (verts[:, 2] < 0.24) & (np.abs(verts[:, 0]) < 0.55) & (verts[:, 1] < 0.05) & (verts[:, 1] > -0.55)
    idx = np.flatnonzero(region)
    if len(idx) < 50:
        return sign
    ys = verts[idx, 1]
    y0 = float(ys.min())
    bins = np.floor((ys - y0) / 0.015).astype(np.int32)
    groups = []
    current = []
    last_b = None
    for b in range(int(bins.max()) + 1):
        chosen = idx[bins == b]
        ok = False
        if len(chosen) > 150:
            slab = verts[chosen]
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
        log("SIGN n %d x %0.2f y %0.2f" % (len(chosen), xspan, yspan))
    return sign


def band(verts, mask, z0, z1):
    pts = verts[mask]
    if len(pts) == 0:
        return None
    sel = pts[(pts[:, 2] >= z0) & (pts[:, 2] < z1)]
    if len(sel) < 8:
        return None
    return sel.mean(axis=0)


def rig(name):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    addon_utils.enable("io_scene_gltf2", default_set=True)
    src = SRC_DIR + "\\" + name + ".glb"
    out = ROOT + "\\assets\\characters\\" + name + "\\" + name + "_rigged.glb"
    bpy.ops.import_scene.gltf(filepath=src)
    obj = max((o for o in bpy.data.objects if o.type == "MESH"), key=lambda o: len(o.data.vertices))
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    if obj.parent:
        bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    log("%s IMPORTED %d" % (name, len(obj.data.vertices)))

    co = np.empty(len(obj.data.vertices) * 3, dtype=np.float64)
    obj.data.vertices.foreach_get("co", co)
    spun_x = co[0::3].copy()
    spun_y = co[1::3].copy()
    co[0::3] = spun_y
    co[1::3] = -spun_x
    zmin = float(co[2::3].min())
    co[2::3] -= zmin
    co[0::3] -= (float(co[0::3].min()) + float(co[0::3].max())) * 0.5
    obj.data.vertices.foreach_set("co", co)
    obj.data.update()
    verts = co.reshape(-1, 3)
    height = float(verts[:, 2].max())
    log("%s HEIGHT %0.3f" % (name, height))
    board = sign_mask(verts)
    log("%s BOARD %d" % (name, int(board.sum())))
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
        log("%s BOARD %d" % (name, int(board.sum())))

    half = max(abs(float(verts[:, 0].min())), float(verts[:, 0].max()))
    arm_x = max(0.08, half * 0.34)
    joints = {}
    for side, positive in (("L", True), ("R", False)):
        sign = 1.0 if positive else -1.0
        side_x = verts[:, 0] > arm_x if positive else verts[:, 0] < -arm_x
        arm_m = side_x & (verts[:, 2] > height * 0.42) & (verts[:, 2] < height * 0.87) & (np.abs(verts[:, 1]) < 0.35)
        shoulder = band(verts, arm_m, height * 0.72, height * 0.84)
        elbow = band(verts, arm_m, height * 0.59, height * 0.72)
        hand = band(verts, arm_m, height * 0.40, height * 0.59)
        if shoulder is None:
            shoulder = np.array([half * 0.55 * sign, -0.02, height * 0.76])
        if elbow is None:
            elbow = shoulder + np.array([0.02 * sign, 0.03, -height * 0.10])
        if hand is None:
            hand = elbow + np.array([0.0, 0.04, -height * 0.10])
        joints["shoulder." + side] = shoulder
        joints["elbow." + side] = elbow
        joints["hand." + side] = hand
        leg_x = verts[:, 0] > half * 0.08 if positive else verts[:, 0] < -half * 0.08
        leg_m = leg_x & (np.abs(verts[:, 0]) < half * 0.75) & (np.abs(verts[:, 1]) < 0.35)
        hip = band(verts, leg_m, height * 0.50, height * 0.62)
        knee = band(verts, leg_m, height * 0.25, height * 0.36)
        ankle = band(verts, leg_m, height * 0.03, height * 0.13)
        if hip is None:
            hip = np.array([half * 0.25 * sign, 0.0, height * 0.54])
        if knee is None:
            knee = np.array([hip[0], 0.02, height * 0.30])
        if ankle is None:
            ankle = np.array([hip[0], -0.02, height * 0.08])
        joints["hip." + side] = hip
        joints["knee." + side] = knee
        joints["ankle." + side] = ankle

    arm_data = bpy.data.armatures.new("Armature")
    arm = bpy.data.objects.new("Armature", arm_data)
    bpy.context.scene.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")

    def add_bone(bone_name, head, tail, parent=None):
        bone = arm_data.edit_bones.new(bone_name)
        bone.head = Vector((float(head[0]), float(head[1]), float(head[2])))
        bone.tail = Vector((float(tail[0]), float(tail[1]), float(tail[2])))
        if (bone.tail - bone.head).length < 0.05:
            bone.tail = bone.head + Vector((0.0, -0.02, 0.08))
        bone.align_roll(Vector((0.0, -1.0, 0.0)))
        if parent:
            bone.parent = arm_data.edit_bones[parent]

    h = height
    add_bone("hips", (0, 0, 0.55 * h), (0, 0.01, 0.64 * h))
    add_bone("spine", (0, 0.01, 0.64 * h), (0, 0.02, 0.73 * h), "hips")
    add_bone("chest", (0, 0.02, 0.73 * h), (0, 0, 0.83 * h), "spine")
    add_bone("neck", (0, 0, 0.83 * h), (0, -0.01, 0.89 * h), "chest")
    add_bone("head", (0, -0.01, 0.89 * h), (0, -0.02, 0.99 * h), "neck")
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

    obj.parent = arm
    modifier = obj.modifiers.new("Armature", "ARMATURE")
    modifier.object = arm
    bone_specs = []
    for bone in arm.data.bones:
        radius = 0.20 * (h / 1.78)
        if bone.name.startswith(("upper_arm", "forearm", "hand")):
            radius = 0.10 * (h / 1.78)
        elif bone.name.startswith("thigh"):
            radius = 0.14 * (h / 1.78)
        elif bone.name.startswith(("shin", "foot")):
            radius = 0.11 * (h / 1.78)
        elif bone.name == "head":
            radius = 0.24 * (h / 1.78)
        bone_specs.append((bone.name, np.array(bone.head_local), np.array(bone.tail_local), radius))
    groups = {bone_name: obj.vertex_groups.new(name=bone_name) for bone_name, *_rest in bone_specs}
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
    top = np.argpartition(-weights, 3, axis=1)[:, :4]
    mask = np.zeros_like(weights, dtype=bool)
    mask[np.arange(n)[:, None], top] = True
    weights = np.where(mask, weights, 0.0)
    names = [spec[0] for spec in bone_specs]
    foot_l = names.index("foot.L")
    foot_r = names.index("foot.R")
    ankle_l = heads[foot_l]
    ankle_r = heads[foot_r]
    dist_l = np.hypot(points[:, 0] - ankle_l[0], points[:, 1] - ankle_l[1])
    dist_r = np.hypot(points[:, 0] - ankle_r[0], points[:, 1] - ankle_r[1])
    low_boot = points[:, 2] < height * 0.2
    boot_l = low_boot & (dist_l < 0.085) & (dist_l <= dist_r)
    boot_r = low_boot & (dist_r < 0.085) & (dist_r < dist_l)
    boot = boot_l | boot_r
    weights[boot_l] = 0.0
    weights[boot_l, foot_l] = 1.0
    weights[boot_r] = 0.0
    weights[boot_r, foot_r] = 1.0
    hips_i = names.index("hips")
    leg_ids = [names.index(bone_name) for bone_name in ("thigh.L", "thigh.R", "shin.L", "shin.R", "foot.L", "foot.R")]
    seg_ids = [names.index(bone_name) for bone_name in ("thigh.L", "thigh.R", "shin.L", "shin.R")]
    seg_h = heads[seg_ids]
    seg_ab = tails[seg_ids] - seg_h
    seg_len2 = np.maximum(np.einsum("ij,ij->i", seg_ab, seg_ab), 1e-8)
    dominant = np.argmax(weights, axis=1)
    on_leg = np.isin(dominant, leg_ids)
    garment = np.zeros(n, dtype=bool)
    cloth = (points[:, 2] < height * 0.56) & on_leg & ~boot
    for start in range(0, n, 25000):
        end = min(n, start + 25000)
        sel = cloth[start:end]
        if not np.any(sel):
            continue
        pts = points[start:end][sel]
        rel = pts[:, None, :] - seg_h[None, :, :]
        t = np.clip(np.einsum("vij,ij->vi", rel, seg_ab) / seg_len2, 0.0, 1.0)
        closest = seg_h[None, :, :] + t[:, :, None] * seg_ab[None, :, :]
        dist = np.linalg.norm(pts[:, None, :] - closest, axis=2).min(axis=1)
        picked = np.flatnonzero(sel)
        garment[start + picked[dist > 0.075]] = True
    garment |= cloth & (np.abs(points[:, 0]) < 0.055)
    garment &= ~boot
    weights[garment] = 0.0
    weights[garment, hips_i] = 1.0
    log("%s GARMENT %d" % (name, int(garment.sum())))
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
    log("%s WEIGHTS" % name)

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
        pose_walk(math.cos(phase), 0.015 * abs(math.sin(phase)) * (h / 1.78))
        key_all(frame)
    arm.animation_data.action = idle
    for frame in range(1, 41):
        clear_pose()
        breath = math.sin((frame - 1) / 40.0 * math.tau)
        arm.pose.bones["chest"].rotation_euler.x = 0.02 * breath
        key_all(frame)
    bpy.ops.object.mode_set(mode="OBJECT")

    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.render.resolution_x = 480
    scene.render.resolution_y = 720
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "TEXTURE"
    cam_data = bpy.data.cameras.new("Cam")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = height * 1.25
    cam = bpy.data.objects.new("Cam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    cam.location = (0.0, -3.5, height * 0.45)
    cam.rotation_euler = (math.radians(90), 0.0, 0.0)
    arm.animation_data.action = walk
    scene.frame_set(1)
    scene.render.filepath = SHOTS + "\\_cast_" + name + ".png"
    bpy.ops.render.render(write_still=True)
    log("%s SHOT" % name)

    bpy.ops.object.select_all(action="DESELECT")
    arm.select_set(True)
    obj.select_set(True)
    bpy.context.view_layer.objects.active = arm
    try:
        bpy.ops.export_scene.gltf(
            filepath=out,
            export_format="GLB",
            use_selection=True,
            export_animations=True,
            export_skins=True,
            export_yup=True,
            export_animation_mode="ACTIONS",
        )
    except TypeError:
        bpy.ops.export_scene.gltf(
            filepath=out,
            export_format="GLB",
            use_selection=True,
            export_animations=True,
            export_skins=True,
            export_yup=True,
        )
    log("%s EXPORTED" % name)


for character in NAMES:
    rig(character)
log("ALL_DONE")
