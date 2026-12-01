"""Room props: bed, pipe, coupling, valve, panel, basin, table, package, letter, bundle, coins, plate.

Blender size (X, Y, Z) becomes Godot (X, Z, Y). Origin is the bounding-box center,
matching the layout positions. The valve and plate are flat in XZ after export
so the valve's existing 90-degree turn stands the wheel up.
"""

import os
import struct
import zlib

import bpy
import numpy as np
from math import pi
from mathutils import Matrix, Vector

ROOT = r"D:\english\game-v2\game-src-r1\assets\props"
PREVIEW = r"D:\english\game-v2\_prop_preview"

CLAY = np.array([0.788235, 0.482353, 0.290196], np.float32)
IRON = np.array([0.349020, 0.384314, 0.435294], np.float32)
COPPER = np.array([0.721569, 0.450980, 0.200000], np.float32)
PLASTER = np.array([0.913725, 0.721569, 0.447059], np.float32)
INK = np.array([0.117647, 0.176471, 0.301961], np.float32)
CORD = np.array([0.420000, 0.250000, 0.140000], np.float32)
MATTRESS = np.array([0.960000, 0.820000, 0.620000], np.float32)


def log(msg):
    print(msg, flush=True)


def write_png(path, rgba):
    height, width, _ = rgba.shape
    raw = b"".join(b"\x00" + rgba[y].tobytes() for y in range(height))

    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as handle:
        handle.write(png)


def to_u8(rgb):
    rgb = np.clip(rgb, 0.0, 1.0)
    rgba = np.empty((rgb.shape[0], rgb.shape[1], 4), np.uint8)
    rgba[..., :3] = np.round(rgb * 255.0).astype(np.uint8)
    rgba[..., 3] = 255
    return rgba


def gray_u8(value):
    value = np.clip(value, 0.0, 1.0)
    rgba = np.empty((value.shape[0], value.shape[1], 4), np.uint8)
    channel = np.round(value * 255.0).astype(np.uint8)
    rgba[..., 0] = channel
    rgba[..., 1] = channel
    rgba[..., 2] = channel
    rgba[..., 3] = 255
    return rgba


def tile_noise(size, seed, octaves=5):
    rng = np.random.default_rng(seed)
    acc = np.zeros((size, size), np.float32)
    weight = 0.0
    cells = 4
    amplitude = 1.0
    for _ in range(octaves):
        grid = rng.random((cells, cells)).astype(np.float32)
        ys = np.linspace(0.0, cells, size, endpoint=False)
        xs = np.linspace(0.0, cells, size, endpoint=False)
        y0 = np.floor(ys).astype(np.int32) % cells
        x0 = np.floor(xs).astype(np.int32) % cells
        fy = (ys - np.floor(ys)).astype(np.float32)
        fx = (xs - np.floor(xs)).astype(np.float32)
        fy = fy * fy * (3.0 - 2.0 * fy)
        fx = fx * fx * (3.0 - 2.0 * fx)
        y1 = (y0 + 1) % cells
        x1 = (x0 + 1) % cells
        n00 = grid[np.ix_(y0, x0)]
        n10 = grid[np.ix_(y1, x0)]
        n01 = grid[np.ix_(y0, x1)]
        n11 = grid[np.ix_(y1, x1)]
        fy = fy[:, None]
        fx = fx[None, :]
        sample = n00 * (1.0 - fy) * (1.0 - fx) + n10 * fy * (1.0 - fx) + n01 * (1.0 - fy) * fx + n11 * fy * fx
        acc += amplitude * sample
        weight += amplitude
        amplitude *= 0.55
        cells *= 2
    return acc / weight


def paint(base, seed, amount=0.12):
    noise = tile_noise(1024, seed)
    color = base[None, None, :] * (1.0 + amount * (noise - 0.5) * 2.0)[..., None]
    rough = np.clip(0.84 + 0.1 * noise, 0.2, 0.95)
    return color, rough


def save_pair(folder, name, color, rough):
    os.makedirs(folder, exist_ok=True)
    color_path = os.path.join(folder, name + "_color.png")
    rough_path = os.path.join(folder, name + "_rough.png")
    write_png(color_path, to_u8(color))
    write_png(rough_path, gray_u8(rough))
    return color_path, rough_path


def load_image(path, data):
    image = bpy.data.images.load(path)
    image.colorspace_settings.name = "Non-Color" if data else "sRGB"
    image.pack()
    return image


def material(name, color_path, rough_path, metallic, bump):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    links = mat.node_tree.links
    bsdf = nodes.get("Principled BSDF")
    color = nodes.new("ShaderNodeTexImage")
    color.image = load_image(color_path, False)
    links.new(color.outputs["Color"], bsdf.inputs["Base Color"])
    rough = nodes.new("ShaderNodeTexImage")
    rough.image = load_image(rough_path, True)
    links.new(rough.outputs["Color"], bsdf.inputs["Roughness"])
    bsdf.inputs["Metallic"].default_value = metallic
    height = nodes.new("ShaderNodeBump")
    height.inputs["Strength"].default_value = bump
    links.new(rough.outputs["Color"], height.inputs["Height"])
    links.new(height.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


def activate(obj):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj


def apply_transform(obj):
    activate(obj)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)


def cube(name, center, size, mat):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=center)
    obj = bpy.context.active_object
    obj.name = name
    obj.dimensions = size
    apply_transform(obj)
    obj.data.materials.append(mat)
    return obj


def cylinder(name, center, radius, depth, mat, rotation=(0.0, 0.0, 0.0), vertices=40):
    bpy.ops.mesh.primitive_cylinder_add(
        vertices=vertices,
        radius=radius,
        depth=depth,
        location=center,
        rotation=rotation,
    )
    obj = bpy.context.active_object
    obj.name = name
    apply_transform(obj)
    obj.data.materials.append(mat)
    return obj


def torus(name, center, major, minor, mat, rotation=(0.0, 0.0, 0.0)):
    bpy.ops.mesh.primitive_torus_add(
        major_radius=major,
        minor_radius=minor,
        major_segments=40,
        minor_segments=12,
        location=center,
        rotation=rotation,
    )
    obj = bpy.context.active_object
    obj.name = name
    apply_transform(obj)
    obj.data.materials.append(mat)
    return obj


def bevel(obj, width):
    activate(obj)
    mod = obj.modifiers.new("Bevel", "BEVEL")
    mod.width = width
    mod.segments = 1
    mod.limit_method = "ANGLE"
    mod.angle_limit = pi * 40.0 / 180.0
    bpy.ops.object.modifier_apply(modifier=mod.name)


def smooth(obj):
    activate(obj)
    try:
        bpy.ops.object.shade_auto_smooth(angle=pi * 50.0 / 180.0)
    except Exception:
        bpy.ops.object.shade_smooth()


def join(parts, name):
    bpy.ops.object.select_all(action="DESELECT")
    for part in parts:
        part.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    obj = bpy.context.active_object
    obj.name = name
    activate(obj)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode="OBJECT")
    return obj


def vertex_bounds(obj):
    count = len(obj.data.vertices)
    raw = np.empty(count * 3, dtype=np.float64)
    obj.data.vertices.foreach_get("co", raw)
    verts = raw.reshape(-1, 3)
    return verts.min(axis=0), verts.max(axis=0)


def fit(obj, target):
    apply_transform(obj)
    low, high = vertex_bounds(obj)
    size = np.maximum(high - low, 1e-8)
    obj.scale = tuple(np.asarray(target, np.float64) / size)
    apply_transform(obj)
    low, high = vertex_bounds(obj)
    center = (low + high) * 0.5
    obj.location = (-float(center[0]), -float(center[1]), -float(center[2]))
    apply_transform(obj)
    low, high = vertex_bounds(obj)
    size = high - low
    log("SIZE %s %0.4f %0.4f %0.4f" % (obj.name, size[0], size[1], size[2]))
    if np.max(np.abs(size - np.asarray(target))) > 0.003:
        raise SystemExit("size mismatch for %s" % obj.name)
    if np.max(np.abs(low + high)) > 0.003:
        raise SystemExit("origin not centered for %s" % obj.name)
    return size


def box_uv(obj):
    mesh = obj.data
    if mesh.uv_layers:
        mesh.uv_layers.remove(mesh.uv_layers[0])
    mesh.uv_layers.new(name="UVMap")
    layer = mesh.uv_layers.active.data
    for poly in mesh.polygons:
        normal = poly.normal
        axis = max(range(3), key=lambda i: abs(normal[i]))
        for loop_index in poly.loop_indices:
            co = mesh.vertices[mesh.loops[loop_index].vertex_index].co
            if axis == 0:
                u, v = co.y, co.z
            elif axis == 1:
                u, v = co.x, co.z
            else:
                u, v = co.x, co.y
            layer[loop_index].uv = (u, v)


def export_obj(obj, path):
    activate(obj)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_materials="EXPORT",
        export_image_format="AUTO",
        export_apply=True,
    )
    log("EXPORTED %s" % path)


def look_at(camera, target):
    direction = Vector(target) - camera.location
    camera.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()


def render_preview(obj, filename, place, target):
    scene = bpy.context.scene
    for other in bpy.data.objects:
        if other.type == "MESH":
            other.hide_render = other != obj
    camera = bpy.data.objects.get("PreviewCam")
    if camera is None:
        camera = bpy.data.objects.new("PreviewCam", bpy.data.cameras.new("PreviewCam"))
        scene.collection.objects.link(camera)
        scene.camera = camera
    camera.location = place
    look_at(camera, target)
    scene.render.filepath = os.path.join(PREVIEW, filename)
    bpy.ops.render.render(write_still=True)


def prepare_scene():
    scene = bpy.context.scene
    engines = [item.identifier for item in scene.render.bl_rna.properties["engine"].enum_items]
    for name in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
        if name in engines:
            scene.render.engine = name
            break
    scene.render.resolution_x = 800
    scene.render.resolution_y = 600
    try:
        scene.view_settings.view_transform = "Standard"
    except TypeError:
        pass
    world = bpy.data.worlds.new("Plain")
    scene.world = world
    world.use_nodes = True
    background = world.node_tree.nodes["Background"]
    background.inputs[0].default_value = (0.94, 0.92, 0.88, 1.0)
    background.inputs[1].default_value = 0.85
    sun = bpy.data.lights.new("Sun", "SUN")
    sun.energy = 2.4
    sun_obj = bpy.data.objects.new("Sun", sun)
    scene.collection.objects.link(sun_obj)
    sun_obj.rotation_euler = (0.9, 0.2, -0.4)


def build_bed(mats):
    parts = []
    for x in (-0.86, 0.86):
        for y in (-0.42, 0.42):
            parts.append(cube("leg", (x, y, 0.11), (0.08, 0.08, 0.22), mats["plaster"]))
    parts.append(cube("rail", (0.0, 0.0, 0.24), (1.84, 0.92, 0.06), mats["plaster"]))
    parts.append(cube("board", (-0.92, 0.0, 0.40), (0.06, 1.00, 0.36), mats["plaster"]))
    mattress = cube("mattress", (0.08, 0.0, 0.40), (1.72, 0.96, 0.22), mats["mattress"])
    bevel(mattress, 0.01)
    parts.append(mattress)
    obj = join(parts, "Bed")
    fit(obj, (2.0, 1.1, 0.6))
    box_uv(obj)
    smooth(obj)
    return obj


def build_pipe(mats):
    body = cylinder("body", (0.0, 0.0, 0.0), 0.07, 3.9, mats["copper"], (0.0, pi / 2.0, 0.0), 32)
    ends = []
    for x in (-1.95, 1.95):
        cap = cylinder("cap", (x, 0.0, 0.0), 0.05, 0.01, mats["copper_dark"], (0.0, pi / 2.0, 0.0), 24)
        ends.append(cap)
    obj = join([body] + ends, "Pipe")
    fit(obj, (4.0, 0.15, 0.15))
    box_uv(obj)
    smooth(obj)
    return obj


def build_coupling(mats):
    body = cylinder("body", (0.0, 0.0, 0.0), 0.10, 0.32, mats["iron"], (0.0, pi / 2.0, 0.0), 32)
    collar = cylinder("collar", (0.0, 0.0, 0.0), 0.15, 0.09, mats["iron"], (0.0, pi / 2.0, 0.0), 6)
    obj = join([body, collar], "Coupling")
    fit(obj, (0.35, 0.35, 0.35))
    box_uv(obj)
    smooth(obj)
    return obj


def build_valve(mats):
    parts = [torus("rim", (0.0, 0.0, 0.0), 0.24, 0.028, mats["copper"])]
    parts.append(cylinder("hub", (0.0, 0.0, 0.0), 0.055, 0.05, mats["copper"], vertices=24))
    for index in range(4):
        spoke = cube("spoke", (0.12, 0.0, 0.0), (0.16, 0.035, 0.03), mats["copper"])
        spoke.matrix_world = Matrix.Rotation(index * pi / 2.0, 4, "Z") @ spoke.matrix_world
        apply_transform(spoke)
        parts.append(spoke)
    obj = join(parts, "Valve")
    fit(obj, (0.6, 0.6, 0.08))
    box_uv(obj)
    smooth(obj)
    return obj


def build_panel(mats):
    back = cube("back", (0.0, 0.0, 0.0), (1.2, 0.04, 0.5), mats["ink"])
    frame_parts = [back]
    frame_parts.append(cube("top", (0.0, -0.012, 0.22), (1.2, 0.02, 0.06), mats["ink"]))
    frame_parts.append(cube("bottom", (0.0, -0.012, -0.22), (1.2, 0.02, 0.06), mats["ink"]))
    frame_parts.append(cube("left", (-0.55, -0.012, 0.0), (0.08, 0.02, 0.38), mats["ink"]))
    frame_parts.append(cube("right", (0.55, -0.012, 0.0), (0.08, 0.02, 0.38), mats["ink"]))
    obj = join(frame_parts, "ValvePanel")
    fit(obj, (1.2, 0.05, 0.5))
    box_uv(obj)
    smooth(obj)
    return obj


def build_basin(mats):
    parts = [cube("floor", (0.0, 0.0, 0.05), (1.2, 0.8, 0.10), mats["clay"])]
    parts.append(cube("wall_w", (-0.54, 0.0, 0.28), (0.12, 0.8, 0.36), mats["clay"]))
    parts.append(cube("wall_e", (0.54, 0.0, 0.28), (0.12, 0.8, 0.36), mats["clay"]))
    parts.append(cube("wall_n", (0.0, 0.34, 0.28), (0.96, 0.12, 0.36), mats["clay"]))
    parts.append(cube("wall_s", (0.0, -0.34, 0.28), (0.96, 0.12, 0.36), mats["clay"]))
    obj = join(parts, "Basin")
    fit(obj, (1.2, 0.8, 0.5))
    box_uv(obj)
    smooth(obj)
    return obj


def build_table(mats):
    parts = [cube("top", (0.0, 0.0, 0.72), (2.0, 1.2, 0.08), mats["plaster"])]
    bevel(parts[0], 0.01)
    for x in (-0.86, 0.86):
        for y in (-0.46, 0.46):
            parts.append(cube("leg", (x, y, 0.34), (0.09, 0.09, 0.68), mats["plaster"]))
    obj = join(parts, "Table")
    fit(obj, (2.0, 1.2, 0.8))
    box_uv(obj)
    smooth(obj)
    return obj


def build_package(mats):
    box = cube("box", (0.0, 0.0, 0.0), (0.38, 0.28, 0.28), mats["clay"])
    bevel(box, 0.008)
    band_a = cube("cord_a", (0.0, 0.0, 0.0), (0.40, 0.03, 0.30), mats["cord"])
    band_b = cube("cord_b", (0.0, 0.0, 0.0), (0.03, 0.30, 0.30), mats["cord"])
    obj = join([box, band_a, band_b], "Package")
    fit(obj, (0.4, 0.3, 0.3))
    box_uv(obj)
    smooth(obj)
    return obj


def build_letter(mats):
    base = cube("sheet", (0.0, 0.0, -0.002), (0.30, 0.20, 0.012), mats["plaster"])
    flap = cube("flap", (0.0, 0.03, 0.004), (0.28, 0.10, 0.008), mats["plaster"])
    obj = join([base, flap], "Letter")
    fit(obj, (0.3, 0.2, 0.02))
    box_uv(obj)
    smooth(obj)
    return obj


def build_bundle(mats):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=32, ring_count=16, radius=1.0, location=(0.0, 0.0, 0.0))
    sack = bpy.context.active_object
    sack.name = "sack"
    sack.scale = (0.24, 0.19, 0.13)
    apply_transform(sack)
    sack.data.materials.append(mats["plaster"])
    tie = torus("tie", (0.0, 0.0, 0.0), 0.22, 0.015, mats["cord"])
    tie.scale = (1.2, 0.95, 1.0)
    apply_transform(tie)
    obj = join([sack, tie], "Bundle")
    fit(obj, (0.5, 0.4, 0.3))
    box_uv(obj)
    smooth(obj)
    return obj


def build_coins(mats):
    parts = []
    for index in range(4):
        coin = cylinder(
            "coin",
            (0.004 * (index - 1.5), 0.003 * ((index % 2) - 0.5), -0.009 + index * 0.006),
            0.145,
            0.0055,
            mats["copper"],
            (0.0, 0.0, index * 0.2),
            32,
        )
        parts.append(coin)
    obj = join(parts, "Coins")
    fit(obj, (0.3, 0.3, 0.03))
    box_uv(obj)
    smooth(obj)
    return obj


def build_plate(mats):
    base = cylinder("base", (0.0, 0.0, -0.008), 0.16, 0.012, mats["plaster"], vertices=40)
    rim = torus("rim", (0.0, 0.0, 0.0), 0.155, 0.018, mats["plaster"])
    obj = join([base, rim], "Plate")
    fit(obj, (0.4, 0.4, 0.05))
    box_uv(obj)
    smooth(obj)
    return obj


def make_textures():
    specs = {
        "bed_plaster": (PLASTER, 71, 0.10, os.path.join(ROOT, "bed")),
        "bed_mattress": (MATTRESS, 72, 0.06, os.path.join(ROOT, "bed")),
        "pipe_copper": (COPPER, 73, 0.16, os.path.join(ROOT, "pipe")),
        "pipe_bore": (COPPER * 0.35, 74, 0.05, os.path.join(ROOT, "pipe")),
        "coupling_iron": (IRON, 75, 0.14, os.path.join(ROOT, "coupling")),
        "valve_copper": (COPPER, 76, 0.16, os.path.join(ROOT, "valve")),
        "panel_ink": (INK, 77, 0.10, os.path.join(ROOT, "valve_panel")),
        "basin_clay": (CLAY, 78, 0.14, os.path.join(ROOT, "basin")),
        "table_plaster": (PLASTER, 79, 0.10, os.path.join(ROOT, "table")),
        "package_clay": (CLAY, 80, 0.12, os.path.join(ROOT, "package")),
        "package_cord": (CORD, 81, 0.08, os.path.join(ROOT, "package")),
        "letter_plaster": (PLASTER, 82, 0.08, os.path.join(ROOT, "letter")),
        "bundle_cloth": (PLASTER, 83, 0.12, os.path.join(ROOT, "bundle")),
        "bundle_cord": (CORD, 84, 0.08, os.path.join(ROOT, "bundle")),
        "coins_copper": (COPPER, 85, 0.14, os.path.join(ROOT, "coins")),
        "plate_plaster": (PLASTER, 86, 0.08, os.path.join(ROOT, "plate")),
    }
    paths = {}
    for name, (color, seed, amount, folder) in specs.items():
        painted, rough = paint(color, seed, amount)
        paths[name] = save_pair(folder, name, painted, rough)
    return paths


def main():
    os.makedirs(PREVIEW, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    paths = make_textures()
    mats = {
        "plaster": material("plaster", *paths["bed_plaster"], 0.0, 0.12),
        "mattress": material("mattress", *paths["bed_mattress"], 0.0, 0.08),
        "copper": material("copper", *paths["pipe_copper"], 0.4, 0.08),
        "copper_dark": material("copper_dark", *paths["pipe_bore"], 0.2, 0.02),
        "iron": material("iron", *paths["coupling_iron"], 0.3, 0.1),
        "valve": material("valve", *paths["valve_copper"], 0.42, 0.08),
        "ink": material("ink", *paths["panel_ink"], 0.05, 0.08),
        "clay": material("clay", *paths["basin_clay"], 0.0, 0.2),
        "table": material("table", *paths["table_plaster"], 0.0, 0.1),
        "cord": material("cord", *paths["package_cord"], 0.0, 0.05),
        "letter": material("letter", *paths["letter_plaster"], 0.0, 0.04),
        "bundle": material("bundle", *paths["bundle_cloth"], 0.0, 0.15),
        "coins": material("coins", *paths["coins_copper"], 0.45, 0.05),
        "plate": material("plate", *paths["plate_plaster"], 0.0, 0.06),
    }
    mats["bed_frame"] = mats["plaster"]
    prepare_scene()
    built = [
        (build_bed({"plaster": mats["plaster"], "mattress": mats["mattress"]}), "bed", (3.2, -2.4, 1.4), (0, 0, 0)),
        (build_pipe(mats), "pipe", (2.2, -1.6, 0.8), (0, 0, 0)),
        (build_coupling(mats), "coupling", (0.7, -0.55, 0.35), (0, 0, 0)),
        (build_valve({"copper": mats["valve"]}), "valve", (0.9, -0.7, 0.55), (0, 0, 0)),
        (build_panel(mats), "valve_panel", (1.6, -1.1, 0.6), (0, 0, 0)),
        (build_basin(mats), "basin", (1.8, -1.5, 0.8), (0, 0, 0)),
        (build_table({"plaster": mats["table"]}), "table", (3.0, -2.2, 1.3), (0, 0, 0)),
        (build_package({"clay": mats["clay"], "cord": mats["cord"]}), "package", (0.7, -0.55, 0.4), (0, 0, 0)),
        (build_letter({"plaster": mats["letter"]}), "letter", (0.5, -0.4, 0.25), (0, 0, 0)),
        (build_bundle({"plaster": mats["bundle"], "cord": mats["cord"]}), "bundle", (0.8, -0.6, 0.4), (0, 0, 0)),
        (build_coins({"copper": mats["coins"]}), "coins", (0.5, -0.4, 0.3), (0, 0, 0)),
        (build_plate({"plaster": mats["plate"]}), "plate", (0.6, -0.5, 0.35), (0, 0, 0)),
    ]
    for obj, folder, _place, _target in built:
        export_obj(obj, os.path.join(ROOT, folder, folder + ".glb"))
    for obj, folder, place, target in built:
        render_preview(obj, folder + ".png", place, target)
        log("RENDERED %s" % folder)
    log("DONE")


if __name__ == "__main__":
    main()
