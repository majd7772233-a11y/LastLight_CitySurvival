from __future__ import annotations
import bpy, math, os, json
from mathutils import Vector
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets" / "models" / "generated"
OUT.mkdir(parents=True, exist_ok=True)
MANIFEST = []

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.unit_settings.system = "METRIC"
    bpy.context.scene.unit_settings.scale_length = 1.0

def mat(name, color, metallic=0.0, roughness=0.8, emission=None, strength=0.0):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1.0)
    m.use_nodes = True
    bsdf = m.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    if emission is not None:
        bsdf.inputs["Emission Color"].default_value = (*emission, 1.0)
        bsdf.inputs["Emission Strength"].default_value = strength
    return m

def mats():
    return {
        "paint": mat("MAT_PaintedSteel_ColdTeal", (0.075,0.12,0.13), 0.72, 0.58),
        "dark": mat("MAT_Steel_Blackened", (0.025,0.038,0.042), 0.85, 0.48),
        "rust": mat("MAT_Rust_Oxide", (0.28,0.095,0.04), 0.58, 0.82),
        "metal": mat("MAT_Metal_Brushed", (0.29,0.34,0.35), 0.88, 0.4),
        "rubber": mat("MAT_Rubber_Weathered", (0.018,0.023,0.024), 0.0, 0.96),
        "wood": mat("MAT_Wood_StormWorn", (0.19,0.12,0.067), 0.0, 0.91),
        "amber": mat("MAT_Emissive_Amber", (0.8,0.27,0.035), 0.18, 0.35, (1.0,0.31,0.045), 2.7),
        "cyan": mat("MAT_Emissive_RadioCyan", (0.035,0.28,0.34), 0.15, 0.3, (0.08,0.75,0.9), 2.2),
        "glass": mat("MAT_Glass_Dark", (0.022,0.085,0.095), 0.48, 0.2),
        "concrete": mat("MAT_Concrete_Coastal", (0.19,0.22,0.21), 0.0, 0.96),
        "white": mat("MAT_Paint_ReflectiveIvory", (0.64,0.66,0.60), 0.08, 0.72),
        "red": mat("MAT_Emissive_EmergencyRed", (0.38,0.018,0.012), 0.0, 0.38, (0.9,0.025,0.014), 1.6),
    }

def finish_mesh(obj, material, bevel=0.0):
    obj.data.materials.append(material)
    if bevel > 0:
        mod = obj.modifiers.new("BEV_Game_Edges", "BEVEL")
        mod.width = bevel
        mod.segments = 1
        mod.profile = 0.5
        mod.limit_method = "ANGLE"
        mod2 = obj.modifiers.new("NRM_Weighted", "WEIGHTED_NORMAL")
        mod2.keep_sharp = True
    return obj

def cube(name, loc, dims, material, bevel=0.0, rotation=None):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = dims
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if rotation:
        obj.rotation_euler = rotation
    finish_mesh(obj, material, bevel)
    return obj

def cylinder(name, loc, radius, depth, material, vertices=12, rotation=None):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=loc)
    obj = bpy.context.object
    obj.name = name
    if rotation:
        obj.rotation_euler = rotation
    finish_mesh(obj, material, 0.006)
    return obj

def sphere(name, loc, scale, material, segments=12, rings=8):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=rings, radius=1.0, location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    finish_mesh(obj, material)
    return obj

def rod(name, start, end, radius, material, vertices=10):
    a, b = Vector(start), Vector(end)
    delta = b - a
    obj = cylinder(name, (a+b)*0.5, radius, delta.length, material, vertices)
    obj.rotation_euler = delta.to_track_quat("Z", "Y").to_euler()
    return obj

def torus(name, loc, major, minor, material, rotation=None):
    bpy.ops.mesh.primitive_torus_add(major_radius=major, minor_radius=minor, major_segments=16, minor_segments=6, location=loc)
    obj = bpy.context.object
    obj.name = name
    if rotation:
        obj.rotation_euler = rotation
    finish_mesh(obj, material)
    return obj

def export_asset(name, objects, notes, budget):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in objects:
        if obj and obj.name in bpy.context.scene.objects:
            obj.select_set(True)
    if objects:
        bpy.context.view_layer.objects.active = objects[0]
    path = OUT / f"{name}.glb"
    bpy.ops.export_scene.gltf(
        filepath=str(path),
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_yup=True,
        export_animations=False,
        export_cameras=False,
        export_lights=False,
        export_materials="EXPORT",
    )
    triangles = sum(len(p.vertices) - 2 for o in objects if o.type == "MESH" for p in o.data.polygons)
    MANIFEST.append({
        "file": path.name,
        "bytes": path.stat().st_size,
        "mesh_objects": sum(1 for o in objects if o.type == "MESH"),
        "triangles_source_faces_estimate": triangles,
        "target_budget_triangles": budget,
        "notes": notes,
    })
    print("EXPORTED", name, "bytes", path.stat().st_size, "parts", len(objects), "triangles", triangles)

def build_generator():
    reset(); m = mats(); o = []
    o += [cube("SM_Generator_BaseFrame", (0,0,0.18), (2.65,1.48,0.36), m["dark"], 0.045)]
    o += [cube("SM_Generator_MainCowl", (0,0,0.91), (2.35,1.30,1.22), m["paint"], 0.055)]
    o += [cube("SM_Generator_SideDoor", (1.20,0,0.92), (0.08,0.94,0.86), m["rust"], 0.018)]
    o += [cube("SM_Generator_ControlPanel", (1.25,-0.16,1.06), (0.07,0.57,0.57), m["dark"], 0.018)]
    o += [cube("SM_Generator_Screen", (1.30,-0.19,1.20), (0.018,0.25,0.16), m["cyan"])]
    o += [sphere("SM_Generator_Indicator", (1.31,-0.37,0.92), (0.045,0.045,0.045), m["amber"])]
    o += [cube("SM_Generator_FuelTank", (-0.22,0.0,1.65), (1.45,0.98,0.28), m["rust"], 0.045)]
    o += [cylinder("SM_Generator_FuelCap", (-0.65,-0.2,1.82), 0.11, 0.055, m["metal"], 12)]
    o += [cylinder("SM_Generator_Exhaust", (-0.88,0.28,1.98), 0.09, 0.92, m["rust"], 10)]
    o += [cylinder("SM_Generator_Muffler", (-0.88,0.28,2.45), 0.17, 0.18, m["dark"], 12)]
    for x in (-1.05, 1.05):
        for y in (-0.42,0.42):
            o += [cylinder("SM_Generator_RubberMount", (x,y,0.12), 0.12, 0.22, m["rubber"], 12)]
    for index in range(5):
        z = 0.52 + index * 0.16
        o += [cube("SM_Generator_VentSlat", (-1.188,-0.48,z), (0.025,0.68,0.045), m["dark"])]
    export_asset("diesel_generator", o, "Original low-poly diesel generator with separate tank, control panel, exhaust and service grille. 1 Blender unit = 1 metre.", 8000)

def build_relay_console():
    reset(); m = mats(); o = []
    o += [cube("SM_RelayConsole_Plinth", (0,0,0.18), (2.05,1.25,0.36), m["concrete"], 0.04)]
    o += [cube("SM_RelayConsole_Shell", (0,0,0.91), (1.72,0.96,1.15), m["paint"], 0.05)]
    o += [cube("SM_RelayConsole_FrontPanel", (0,-0.50,0.92), (1.42,0.06,0.83), m["dark"], 0.02)]
    o += [cube("SM_RelayConsole_Display", (0, -0.54, 1.22), (0.78,0.025,0.25), m["cyan"], 0.01)]
    o += [cube("SM_RelayConsole_Schematic", (0, -0.56, 1.18), (0.58,0.012,0.035), m["white"])]
    for x in (-0.45,0.0,0.45):
        o += [cylinder("SM_RelayConsole_Dial", (x,-0.565,0.69), 0.095, 0.06, m["metal"], 14, (math.pi/2,0,0))]
    o += [torus("SM_RelayConsole_CoilSocket", (0.0,0.0,1.57), 0.2, 0.055, m["metal"])]
    o += [cube("SM_RelayConsole_ServiceDoor", (0.0,0.505,0.86), (0.85,0.025,0.68), m["rust"], 0.015)]
    o += [sphere("SM_RelayConsole_StatusLamp", (0.63,-0.57,1.38), (0.075,0.075,0.075), m["amber"])]
    export_asset("relay_console", o, "Original radio relay console with display, analog controls and signal coil socket.", 6500)

def build_signal_tower():
    reset(); m = mats(); o = []
    height = 18.0
    base_r = 1.1
    top_r = 0.22
    legs = []
    for i, angle in enumerate((0, 2*math.pi/3, 4*math.pi/3)):
        x0, y0 = math.cos(angle)*base_r, math.sin(angle)*base_r
        x1, y1 = math.cos(angle)*top_r, math.sin(angle)*top_r
        legs.append((angle, (x0,y0), (x1,y1)))
        o += [rod(f"SM_RelayTower_Leg_{i}", (x0,y0,0), (x1,y1,height), 0.085, m["dark"], 8)]
    for level in range(1, 12):
        z = level * 1.42
        radius = base_r + (top_r-base_r)*(z/height)
        for i in range(3):
            a = 2*math.pi*i/3
            p1 = (math.cos(a)*radius, math.sin(a)*radius, z)
            b = 2*math.pi*((i+1)%3)/3
            p2 = (math.cos(b)*radius, math.sin(b)*radius, z)
            o += [rod("SM_RelayTower_RingBrace", p1, p2, 0.035, m["rust"], 6)]
            if level < 11:
                z2 = (level+1)*1.42
                radius2 = base_r + (top_r-base_r)*(z2/height)
                p3 = (math.cos(b)*radius2, math.sin(b)*radius2, z2)
                o += [rod("SM_RelayTower_DiagonalBrace", p1, p3, 0.028, m["metal"], 6)]
    for z in (3.0, 7.2, 11.5, 15.5):
        o += [cylinder("SM_RelayTower_Platform", (0,0,z), 0.74 if z<14 else 0.52, 0.12, m["dark"], 12)]
    for side in (-1,1):
        o += [rod("SM_RelayTower_LadderRail", (side*0.27, -0.55, 0.5), (side*0.27, -0.55, 16.2), 0.025, m["rust"], 6)]
    for z in [0.8 + i*0.46 for i in range(34)]:
        o += [rod("SM_RelayTower_LadderRung", (-0.27,-0.55,z), (0.27,-0.55,z), 0.021, m["metal"], 6)]
    o += [cylinder("SM_RelayTower_TopMast", (0,0,18.75), 0.06, 1.5, m["metal"], 8)]
    o += [sphere("SM_RelayTower_Beacon", (0,0,19.55), (0.17,0.17,0.17), m["amber"])]
    # Radio dish: shallow spherical reflector and rim, angled toward the horizon.
    dish = sphere("SM_RelayTower_DishReflector", (0.45,-0.08,16.8), (0.82,0.20,0.82), m["metal"], 16, 10)
    dish.rotation_euler[1] = math.radians(-18)
    o += [dish]
    o += [rod("SM_RelayTower_DishArm", (0,0,16.3), (0.45,-0.08,16.8), 0.055, m["rust"], 8)]
    export_asset("signal_tower", o, "Original 19.5 m coastal radio lattice tower with braces, ladder, maintenance platforms, dish and amber beacon.", 8000)

def build_barricade():
    reset(); m = mats(); o=[]
    o += [cube("SM_Barricade_LowerBeam", (0,0,0.26), (2.6,0.3,0.52), m["rust"], 0.05)]
    o += [cube("SM_Barricade_MainPanel", (0,0,0.75), (2.45,0.2,0.62), m["paint"], 0.035)]
    for x in (-0.78,0.0,0.78):
        o += [cube("SM_Barricade_ReflectiveStripe", (x,-0.11,0.76), (0.36,0.025,0.58), m["white"], 0.005, (0,0,math.radians(-22)))]
    for x in (-0.98,0.98):
        o += [cube("SM_Barricade_Foot", (x,0,0.07), (0.46,0.8,0.14), m["dark"], 0.025)]
    export_asset("road_barricade", o, "Original road barrier with reflectors and broad feet. Designed as a modular street blocker.", 2500)

def build_streetlamp():
    reset(); m = mats(); o=[]
    o += [cylinder("SM_Streetlamp_Base", (0,0,0.13), 0.32, 0.26, m["dark"], 12)]
    o += [cylinder("SM_Streetlamp_Pole", (0,0,3.32), 0.085, 6.4, m["metal"], 10)]
    o += [rod("SM_Streetlamp_Arm", (0,0,6.15), (0.92,0,6.45), 0.055, m["metal"], 8)]
    o += [cube("SM_Streetlamp_Housing", (1.0,0,6.38), (0.62,0.34,0.18), m["dark"], 0.04)]
    o += [cube("SM_Streetlamp_Lens", (1.0,-0.01,6.27), (0.48,0.22,0.025), m["amber"], 0.01)]
    o += [cylinder("SM_Streetlamp_Collar", (0,0,0.38), 0.16, 0.12, m["rust"], 10)]
    export_asset("streetlamp", o, "Original practical streetlamp fixture, pole and base with emissive amber lens.", 3000)

def build_supply_crate():
    reset(); m=mats(); o=[]
    o += [cube("SM_Crate_Body", (0,0,0.42), (0.9,0.9,0.84), m["wood"], 0.025)]
    for x in (-0.43,0.43):
        o += [cube("SM_Crate_CornerPost", (x,-0.46,0.42), (0.08,0.04,0.9), m["rust"])]
        o += [cube("SM_Crate_CornerPost", (x,0.46,0.42), (0.08,0.04,0.9), m["rust"])]
    for z in (0.18,0.4,0.62):
        for y in (-0.47,0.47):
            o += [cube("SM_Crate_PanelSlat", (0,y,z), (0.82,0.05,0.16), m["wood"])]
    o += [cube("SM_Crate_Top", (0,0,0.87), (0.94,0.94,0.08), m["wood"],0.02)]
    o += [cube("SM_Crate_Stencil", (0,-0.501,0.44), (0.34,0.012,0.12), m["white"])]
    export_asset("supply_crate", o, "Original weathered supply crate with separate slats, corner posts and simple stencil.", 1800)

def build_fuel_can():
    reset(); m=mats(); o=[]
    o += [cube("SM_FuelCan_Body", (0,0,0.46), (0.48,0.24,0.82), m["rust"],0.055)]
    o += [cube("SM_FuelCan_Neck", (0,-0.015,0.91), (0.22,0.22,0.12), m["dark"],0.025)]
    o += [cylinder("SM_FuelCan_Cap", (0,-0.015,1.0), 0.095,0.06,m["metal"],10)]
    o += [cube("SM_FuelCan_Handle", (0,0,0.97), (0.36,0.17,0.07), m["dark"],0.025)]
    o += [cube("SM_FuelCan_Rib", (0,-0.13,0.45), (0.36,0.02,0.06), m["metal"])]
    export_asset("fuel_can", o, "Original 20-litre style fuel can with handle, cap, stamped ribs and oxidized finish.", 1800)

def build_sedan():
    reset(); m=mats(); o=[]
    o += [cube("SM_Sedan_LowerShell", (0,0,0.65), (2.0,4.1,0.82), m["rust"],0.08)]
    o += [cube("SM_Sedan_Cabin", (0,0.15,1.28), (1.62,2.1,0.65), m["paint"],0.07)]
    o += [cube("SM_Sedan_Windshield", (0,-0.93,1.32), (1.42,0.035,0.46), m["glass"],0.01, (math.radians(-18),0,0))]
    o += [cube("SM_Sedan_RearGlass", (0,1.2,1.32), (1.36,0.035,0.44), m["glass"],0.01, (math.radians(18),0,0))]
    for x in (-0.94,0.94):
        for y in (-1.35,1.35):
            wheel=cylinder("SM_Sedan_Wheel",(x,y,0.43),0.37,0.2,m["rubber"],12,(0,math.pi/2,0))
            o += [wheel]
            o += [cylinder("SM_Sedan_Hub",(x*1.07,y,0.43),0.16,0.22,m["metal"],10,(0,math.pi/2,0))]
    o += [cube("SM_Sedan_Headlamp_L",(-0.63,-2.06,0.67),(0.38,0.05,0.18),m["white"])]
    o += [cube("SM_Sedan_Headlamp_R",(0.63,-2.06,0.67),(0.38,0.05,0.18),m["white"])]
    o += [cube("SM_Sedan_TailLamp_L",(-0.68,2.06,0.68),(0.32,0.05,0.22),m["red"])]
    o += [cube("SM_Sedan_TailLamp_R",(0.68,2.06,0.68),(0.32,0.05,0.22),m["red"])]
    export_asset("abandoned_sedan", o, "Original compact abandoned sedan, separate shell, cabin, glass, wheels and lights.", 8000)

build_generator()
build_relay_console()
build_signal_tower()
build_barricade()
build_streetlamp()
build_supply_crate()
build_fuel_can()
build_sedan()

manifest_path = OUT / "asset_manifest.json"
manifest_path.write_text(json.dumps({"units":"metres","up_axis":"Y in exported GLB","assets":MANIFEST}, indent=2), encoding="utf-8")
print("MANIFEST", manifest_path)
