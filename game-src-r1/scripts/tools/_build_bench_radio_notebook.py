"""Build the home bench, radio, and notebook as one mesh each.

Blender Z-up. glTF export is Y-up, so a finished mesh of size (X, Y, Z)
becomes Godot (X, Z, Y): length, height, depth. Bottom sits at Z = 0.
The front is -Y, which faces +Z after export.
"""

import os
import struct
import zlib

import bpy
import numpy as np
from math import pi
from mathutils import Vector

ROOT = r"D:\english\game-v2\game-src-r1\assets\props"
PREVIEW = r"D:\english\game-v2\_prop_preview"

CLAY = np.array([0.788235, 0.482353, 0.290196], np.float32)
IRON = np.array([0.349020, 0.384314, 0.435294], np.float32)
COPPER = np.array([0.721569, 0.450980, 0.200000], np.float32)
PLASTER = np.array([0.913725, 0.721569, 0.447059], np.float32)
PAGE = np.array([0.956863, 0.850980, 0.670588], np.float32)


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
        sample = (
            n00 * (1.0 - fy) * (1.0 - fx)
            + n10 * fy * (1.0 - fx)
            + n01 * (1.0 - fy) * fx
            + n11 * fy * fx
        )
        acc += amplitude * sample
        weight += amplitude
        amplitude *= 0.55
        cells *= 2
    return acc / weight


def strokes(size, seed, count, along_x=True):
    rng = np.random.default_rng(seed)
    paint = np.zeros((size, size), np.float32)
    for _ in range(count):
        band = int(rng.integers(1, 3))
        start = int(rng.integers(0, size))
        length = int(rng.integers(size // 18, size // 7))
        strength = float(rng.uniform(0.03, 0.09))
        if along_x:
            x0 = int(rng.integers(0, size))
            x1 = x0 + length
            paint[start : start + band, x0:min(x1, size)] += strength
            if x1 > size:
                paint[start : start + band, : x1 % size] += strength
            if start + band > size:
                paint[: (start + band) % size, x0:min(x1, size)] += strength
        else:
            paint[start : min(start + length, size), start : start + band] += strength
    return paint


def save_pair(folder, name, color, rough):
    os.makedirs(folder, exist_ok=True)
    color_path = os.path.join(folder, name + "_color.png")
    rough_path = os.path.join(folder, name + "_rough.png")
    write_png(color_path, to_u8(color))
    write_png(rough_path, gray_u8(rough))
    return color_path, rough_path


def make_textures():
    size = 1024
    clay_n = tile_noise(size, 11)
    clay_pits = tile_noise(size, 12, 6)
    clay = CLAY[None, None, :] * (0.90 + 0.18 * (clay_n - 0.5) * 2.0)[..., None]
    clay[..., 0] += 0.035 * (clay_n - 0.5)
    clay[..., 1] -= 0.015 * (clay_pits - 0.5)
    pits = (clay_pits > 0.78) & (clay_pits < 0.84)
    clay *= np.where(pits, 0.78, 1.0)[..., None]
    clay_rough = 0.86 + 0.08 * clay_n - pits.astype(np.float32) * 0.05

    iron_n = tile_noise(size, 21)
    iron = IRON[None, None, :] * (0.94 + 0.10 * (iron_n - 0.5) * 2.0)[..., None]
    scratch = strokes(size, 22, 36, along_x=True)
    iron += scratch[..., None] * np.array([0.28, 0.30, 0.32], np.float32)
    grime = tile_noise(size, 23) > 0.84
    iron *= np.where(grime, 0.86, 1.0)[..., None]
    iron_rough = np.clip(0.58 - scratch * 1.4 + grime.astype(np.float32) * 0.1, 0.32, 0.88)

    copper_n = tile_noise(size, 31)
    copper = COPPER[None, None, :] * (0.88 + 0.20 * (copper_n - 0.5) * 2.0)[..., None]
    tarnish = tile_noise(size, 32, 4)
    tarnish_mask = np.clip((tarnish - 0.62) * 3.0, 0.0, 1.0)
    patina = np.array([0.36, 0.46, 0.32], np.float32)
    copper = copper * (1.0 - tarnish_mask[..., None]) + patina * tarnish_mask[..., None]
    rub = strokes(size, 33, 12, along_x=False)
    copper += rub[..., None] * np.array([0.18, 0.10, 0.04], np.float32)
    copper_rough = np.clip(0.46 + tarnish_mask * 0.25 - rub * 0.5, 0.22, 0.85)

    cloth_n = tile_noise(512, 41, 4)
    weave = 0.92 + 0.08 * np.sin(np.mgrid[0:512, 0:512][1] / 3.5)
    cloth = IRON * 0.28 * (0.85 + 0.3 * cloth_n)[..., None] * weave[..., None]
    cloth_rough = np.full((512, 512), 0.78, np.float32) + 0.08 * cloth_n

    cy, cx = np.mgrid[0:512, 0:512]
    dx = (cx - 255.5) / 256.0
    dy = (cy - 255.5) / 256.0
    radius = np.sqrt(dx ** 2 + dy ** 2)
    angle = np.arctan2(dy, dx)
    wear = 0.5 + 0.5 * np.sin(angle * 3.0 + radius * 18.0)
    dial = IRON * (0.55 + 0.35 * wear)[..., None]
    dial = dial * (1.0 - np.clip((radius - 0.72) * 4.0, 0.0, 1.0))[..., None]
    dial += COPPER * np.clip((radius - 0.72) * 4.0, 0.0, 1.0)[..., None] * 0.85
    scuff = (np.sin(angle * 7.0) > 0.72) & (radius < 0.7) & (radius > 0.15)
    dial = np.where(scuff[..., None], dial * 1.25, dial)
    hub = radius < 0.12
    dial = np.where(hub[..., None], IRON * 0.45, dial)
    dial_rough = np.clip(0.58 - scuff.astype(np.float32) * 0.2 + (radius > 0.72).astype(np.float32) * 0.1, 0.3, 0.9)

    cover_n = tile_noise(size, 51)
    cover = PLASTER[None, None, :] * (0.94 + 0.10 * (cover_n - 0.5) * 2.0)[..., None]
    fiber = strokes(size, 52, 40, along_x=True) * 0.35
    cover *= (1.0 - fiber * 0.25)[..., None]
    cover_rough = 0.90 + 0.05 * cover_n

    spine = cover * 0.78
    spine_rough = np.clip(cover_rough + 0.04, 0.0, 1.0)

    pages = np.tile(PAGE, (512, 512, 1)).astype(np.float32)
    line = (np.arange(512) % 12) < 2
    pages *= np.where(line, 0.72, 1.0)[:, None, None]
    pages *= (0.97 + 0.06 * tile_noise(512, 61))[..., None]
    page_rough = np.full((512, 512), 0.88, np.float32)

    folder = {
        "clay": os.path.join(ROOT, "bench"),
        "iron": os.path.join(ROOT, "radio"),
        "copper": os.path.join(ROOT, "radio"),
        "cloth": os.path.join(ROOT, "radio"),
        "dial": os.path.join(ROOT, "radio"),
        "cover": os.path.join(ROOT, "notebook"),
        "spine": os.path.join(ROOT, "notebook"),
        "pages": os.path.join(ROOT, "notebook"),
    }
    paths = {
        "clay": save_pair(folder["clay"], "bench_clay", clay, clay_rough),
        "iron": save_pair(folder["iron"], "radio_iron", iron, iron_rough),
        "copper": save_pair(folder["copper"], "radio_copper", copper, copper_rough),
        "cloth": save_pair(folder["cloth"], "radio_grille", cloth, cloth_rough),
        "dial": save_pair(folder["dial"], "radio_dial", dial, dial_rough),
        "cover": save_pair(folder["cover"], "notebook_cover", cover, cover_rough),
        "spine": save_pair(folder["spine"], "notebook_spine", spine, spine_rough),
        "pages": save_pair(folder["pages"], "notebook_pages", pages, page_rough),
    }
    return paths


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


def cylinder_y(name, center, radius, depth, mat, vertices=48):
    bpy.ops.mesh.primitive_cylinder_add(
        vertices=vertices,
        radius=radius,
        depth=depth,
        location=center,
        rotation=(pi / 2.0, 0.0, 0.0),
    )
    obj = bpy.context.active_object
    obj.name = name
    apply_transform(obj)
    obj.data.materials.append(mat)
    return obj


def torus_y(name, center, major, minor, mat):
    bpy.ops.mesh.primitive_torus_add(
        major_radius=major,
        minor_radius=minor,
        major_segments=48,
        minor_segments=12,
        location=center,
        rotation=(pi / 2.0, 0.0, 0.0),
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
    mod.segments = 2
    mod.limit_method = "ANGLE"
    mod.angle_limit = pi * 35.0 / 180.0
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
    return size


def project_front(mesh, layer, names, material_name):
    samples = []
    xs = []
    zs = []
    for poly in mesh.polygons:
        if names[poly.material_index] != material_name:
            continue
        for loop_index in poly.loop_indices:
            co = mesh.vertices[mesh.loops[loop_index].vertex_index].co
            samples.append((loop_index, co))
            xs.append(co.x)
            zs.append(co.z)
    if not samples:
        return
    min_x, max_x = min(xs), max(xs)
    min_z, max_z = min(zs), max(zs)
    span_x = max(max_x - min_x, 1e-6)
    span_z = max(max_z - min_z, 1e-6)
    for loop_index, co in samples:
        layer[loop_index].uv = ((co.x - min_x) / span_x, (co.z - min_z) / span_z)


def assign_uv(obj, kind):
    mesh = obj.data
    if mesh.uv_layers:
        mesh.uv_layers.remove(mesh.uv_layers[0])
    mesh.uv_layers.new(name="UVMap")
    layer = mesh.uv_layers.active.data
    names = [slot.name for slot in mesh.materials]
    if kind == "radio":
        project_front(mesh, layer, names, "dial")
        project_front(mesh, layer, names, "grille")
    for poly in mesh.polygons:
        material_name = names[poly.material_index]
        if material_name in ("dial", "grille"):
            continue
        for loop_index in poly.loop_indices:
            co = mesh.vertices[mesh.loops[loop_index].vertex_index].co
            normal = poly.normal
            if material_name == "pages":
                across = co.y if abs(normal.x) >= abs(normal.y) else co.x
                layer[loop_index].uv = (across / 0.3, co.z / 0.06)
                continue
            axis = max(range(3), key=lambda i: abs(normal[i]))
            if axis == 0:
                u, v = co.y, co.z
            elif axis == 1:
                u, v = co.x, co.z
            else:
                u, v = co.x, co.y
            tile = 0.45 if kind == "notebook" else 1.0
            layer[loop_index].uv = (u / tile, v / tile)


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


def build_bench(mats):
    seat = cube("seat", (0.0, 0.0, 0.90), (3.0, 1.0, 0.20), mats["clay"])
    bevel(seat, 0.015)
    parts = [seat]
    for index, x in enumerate((-1.16, 0.0, 1.16)):
        width = 0.28 if index == 1 else 0.36
        leg = cube("leg_%d" % index, (x, 0.0, 0.40), (width, 0.84, 0.80), mats["clay"])
        bevel(leg, 0.012)
        parts.append(leg)
    obj = join(parts, "Bench")
    fit(obj, (3.0, 1.0, 1.0))
    assign_uv(obj, "bench")
    smooth(obj)
    return obj


def paint_front(obj, name, center, radius):
    slot = [item.name for item in obj.data.materials].index(name)
    for poly in obj.data.polygons:
        if poly.normal.y < -0.65:
            point = poly.center
            if (point.x - center[0]) ** 2 + (point.z - center[2]) ** 2 <= radius ** 2:
                poly.material_index = slot


def build_radio(mats):
    body = cube("body", (0.0, 0.02, 0.265), (0.60, 0.36, 0.47), mats["iron"])
    bevel(body, 0.008)
    parts = [body]
    for x in (-0.24, 0.24):
        for y in (-0.10, 0.16):
            parts.append(cube("foot", (x, y, 0.015), (0.07, 0.07, 0.03), mats["iron"]))
    cloth = cylinder_y("cloth", (-0.10, -0.175, 0.31), 0.105, 0.012, mats["iron"])
    cloth.data.materials.append(mats["grille"])
    paint_front(cloth, "grille", (-0.10, -0.175, 0.31), 0.12)
    parts.append(cloth)
    parts.append(torus_y("ring", (-0.10, -0.188, 0.31), 0.112, 0.012, mats["copper"]))
    for row in range(6):
        z = 0.31 - 0.075 + row * 0.030
        parts.append(cube("bar_h", (-0.10, -0.192, z), (0.16, 0.006, 0.008), mats["iron"]))
    knob = cylinder_y("knob", (0.145, -0.186, 0.20), 0.034, 0.016, mats["iron"])
    knob.data.materials.append(mats["dial"])
    paint_front(knob, "dial", (0.145, -0.186, 0.20), 0.05)
    parts.append(knob)
    parts.append(torus_y("bezel", (0.145, -0.192, 0.20), 0.046, 0.008, mats["copper"]))
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0.162, -0.198, 0.214), rotation=(0.0, 0.0, 0.55))
    pointer = bpy.context.active_object
    pointer.name = "pointer"
    pointer.scale = (0.005, 0.004, 0.026)
    apply_transform(pointer)
    pointer.data.materials.append(mats["copper"])
    parts.append(pointer)
    obj = join(parts, "Radio")
    fit(obj, (0.6, 0.4, 0.5))
    assign_uv(obj, "radio")
    smooth(obj)
    return obj


def build_notebook(mats):
    parts = [
        cube("spine", (-0.180, 0.0, 0.030), (0.040, 0.30, 0.060), mats["spine"]),
        cube("cover_bottom", (0.020, 0.0, 0.0035), (0.360, 0.30, 0.007), mats["cover"]),
        cube("cover_top", (0.020, 0.0, 0.0565), (0.360, 0.30, 0.007), mats["cover"]),
        cube("pages", (0.007, 0.0, 0.030), (0.346, 0.296, 0.046), mats["pages"]),
    ]
    obj = join(parts, "Notebook")
    fit(obj, (0.4, 0.3, 0.06))
    assign_uv(obj, "notebook")
    smooth(obj)
    return obj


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
    log("RENDERED %s" % scene.render.filepath)


def prepare_scene():
    scene = bpy.context.scene
    engines = [item.identifier for item in scene.render.bl_rna.properties["engine"].enum_items]
    log("ENGINES %s" % " ".join(engines))
    for name in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
        if name in engines:
            scene.render.engine = name
            break
    else:
        scene.render.engine = "CYCLES"
        scene.cycles.samples = 32
    scene.render.resolution_x = 960
    scene.render.resolution_y = 720
    scene.render.film_transparent = False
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
    sun.energy = 3.2
    sun_obj = bpy.data.objects.new("Sun", sun)
    scene.collection.objects.link(sun_obj)
    sun_obj.rotation_euler = (0.9, 0.2, 0.6)
    fill = bpy.data.lights.new("Fill", "AREA")
    fill.energy = 250
    fill.size = 4.0
    fill_obj = bpy.data.objects.new("Fill", fill)
    scene.collection.objects.link(fill_obj)
    fill_obj.location = (-2.0, -2.0, 2.0)
    look_at(fill_obj, (0.0, 0.0, 0.4))


def main():
    os.makedirs(PREVIEW, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    paths = make_textures()
    mats = {
        "clay": material("clay", *paths["clay"], 0.0, 0.25),
        "iron": material("iron", *paths["iron"], 0.28, 0.12),
        "copper": material("copper", *paths["copper"], 0.38, 0.08),
        "grille": material("grille", *paths["cloth"], 0.12, 0.35),
        "dial": material("dial", *paths["dial"], 0.22, 0.15),
        "cover": material("cover", *paths["cover"], 0.0, 0.12),
        "spine": material("spine", *paths["spine"], 0.0, 0.12),
        "pages": material("pages", *paths["pages"], 0.0, 0.05),
    }
    prepare_scene()
    bench = build_bench(mats)
    radio = build_radio(mats)
    notebook = build_notebook(mats)
    export_obj(bench, os.path.join(ROOT, "bench", "bench.glb"))
    export_obj(radio, os.path.join(ROOT, "radio", "radio.glb"))
    export_obj(notebook, os.path.join(ROOT, "notebook", "notebook.glb"))
    render_preview(bench, "bench.png", (4.4, -3.5, 2.1), (0.0, 0.0, 0.45))
    render_preview(radio, "radio.png", (0.95, -0.85, 0.48), (0.0, 0.0, 0.24))
    render_preview(notebook, "notebook.png", (0.62, -0.48, 0.36), (0.0, 0.0, 0.03))
    log("DONE")


if __name__ == "__main__":
    main()
