extends Node3D

const INTERACTABLE_SCRIPT = preload("res://scripts/interactables/interactable.gd")

var player: CharacterBody3D
var materials: Dictionary = {}
var enemy_spawns: Array[Vector3] = []

func build() -> void:
	_create_materials()
	_build_environment()
	_build_ground_and_road()
	_build_buildings()
	_build_street_lights()
	_build_service_yard()
	_build_story_dressing()
	_place_resources()
	enemy_spawns = [Vector3(4.5, 0.1, -13.0), Vector3(-5.5, 0.1, -28.0), Vector3(15.0, 0.1, 2.0)]

func _create_materials() -> void:
	materials["asphalt"] = _mat(Color(0.055, 0.073, 0.082), 0.96)
	materials["concrete"] = _mat(Color(0.18, 0.21, 0.21), 0.92)
	materials["concrete_dark"] = _mat(Color(0.095, 0.12, 0.13), 0.95)
	materials["building"] = _mat(Color(0.12, 0.17, 0.18), 0.9)
	materials["paint"] = _mat(Color(0.22, 0.25, 0.23), 0.88)
	materials["rust"] = _mat(Color(0.30, 0.12, 0.065), 0.82, 0.68)
	materials["metal"] = _mat(Color(0.07, 0.10, 0.11), 0.48, 0.82)
	materials["glass"] = _mat(Color(0.035, 0.10, 0.12), 0.22, 0.2)
	materials["wood"] = _mat(Color(0.18, 0.12, 0.075), 0.92)
	materials["amber"] = _emissive(Color(1.0, 0.39, 0.10), 2.8)
	materials["cyan"] = _emissive(Color(0.10, 0.68, 0.85), 2.1)
	materials["red"] = _emissive(Color(0.82, 0.07, 0.055), 1.6)
	materials["white"] = _emissive(Color(0.68, 0.79, 0.92), 1.1)
	materials["foliage"] = _mat(Color(0.08, 0.16, 0.13), 1.0)

func _mat(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material

func _emissive(color: Color, energy: float) -> StandardMaterial3D:
	var material := _mat(color.darkened(0.25), 0.4, 0.15)
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = energy
	return material

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	world.name = "CoastalNightEnvironment"
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.012, 0.023, 0.033)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.17, 0.23, 0.29)
	environment.ambient_light_energy = 0.42
	environment.tonemap_mode = 2
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.16, 0.24, 0.29)
	environment.fog_density = 0.006
	environment.fog_sky_affect = 0.7
	environment.fog_depth_begin = 18.0
	environment.fog_depth_end = 86.0
	world.environment = environment
	add_child(world)

	var moon := DirectionalLight3D.new()
	moon.name = "LGT_Moon_CoolKey"
	moon.rotation_degrees = Vector3(-46, -28, 0)
	moon.light_color = Color(0.34, 0.49, 0.62)
	moon.light_energy = 0.42
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 78.0
	add_child(moon)

func _build_ground_and_road() -> void:
	_box(self, Vector3(0, -0.42, 0), Vector3(74, 0.8, 116), "concrete_dark", true, "SM_Ground_CoastalDistrict")
	_box(self, Vector3(0, -0.015, 0), Vector3(12.5, 0.12, 112), "asphalt", false, "SM_Road_MainAvenue")
	_box(self, Vector3(-8.5, 0.02, 0), Vector3(4.0, 0.22, 112), "concrete", true, "SM_Sidewalk_West")
	_box(self, Vector3(8.5, 0.02, 0), Vector3(4.0, 0.22, 112), "concrete", true, "SM_Sidewalk_East")
	for z in range(-50, 52, 10):
		_box(self, Vector3(0, 0.052, float(z)), Vector3(0.13, 0.018, 4.2), "paint", false, "SM_Road_Marking")
	for side in [-1.0, 1.0]:
		for z in [-44.0, -27.0, -10.0, 8.0, 27.0, 45.0]:
			_box(self, Vector3(side * 11.3, 0.3, z), Vector3(0.22, 0.55, 1.4), "rust", true, "SM_Curb_Bollard")

func _build_buildings() -> void:
	var west_positions: Array[float] = [-38.0, -18.0, 3.0, 24.0, 43.0]
	var east_positions: Array[float] = [-41.0, -21.0, 35.0, 49.0]
	for index in range(west_positions.size()):
		var z: float = west_positions[index]
		_build_facade(Vector3(-20.5, 0, z), Vector3(12.0, randf_range(8.5, 13.5), 16.0), index, true)
	for index in range(east_positions.size()):
		var z: float = east_positions[index]
		_build_facade(Vector3(20.5, 0, z), Vector3(12.0, randf_range(9.0, 15.0), 16.0), index + 5, false)

func _build_facade(origin: Vector3, size: Vector3, seed_index: int, west: bool) -> void:
	var base := Color(0.09, 0.14, 0.16) if seed_index % 2 == 0 else Color(0.14, 0.16, 0.15)
	var wall_material := _mat(base, 0.96)
	_box(self, origin + Vector3(0, size.y * 0.5, 0), size, wall_material, true, "SM_Building_Facade_%02d" % seed_index)
	_box(self, origin + Vector3(0, 0.3, 0), Vector3(size.x + 0.5, 0.6, size.z + 0.5), "concrete_dark", true, "SM_Building_Foundation_%02d" % seed_index)
	var front_x := origin.x + (size.x * 0.5 + 0.06) * (1.0 if west else -1.0)
	for floor_index in range(2):
		var y := 3.1 + float(floor_index) * 3.6
		for window_index in range(3):
			var z := origin.z - 5.1 + float(window_index) * 5.0
			var window_mat = "glass" if (seed_index + window_index + floor_index) % 4 != 0 else "amber"
			_box(self, Vector3(front_x, y, z), Vector3(0.14, 1.15, 1.7), window_mat, false, "SM_Window_Frame")
			if window_mat == "amber" and seed_index % 3 == 0:
				_add_point_light(Vector3(front_x - (0.7 if west else -0.7), y, z), Color(1.0, 0.48, 0.2), 0.55, 4.0, false)
	_box(self, origin + Vector3(0, size.y + 0.12, 0), Vector3(size.x + 0.35, 0.28, size.z + 0.35), "rust", true, "SM_Roof_Rim")
	_box(self, origin + Vector3(0, size.y * 0.5, 0), Vector3(size.x + 0.14, 0.12, size.z + 0.14), "paint", false, "SM_Facade_Band")

func _build_street_lights() -> void:
	for side in [-1.0, 1.0]:
		for z in [-38.0, -17.0, 5.0, 28.0, 46.0]:
			var pole_x: float = float(side) * 9.8
			_add_gltf_model(self, "res://assets/models/generated/streetlamp.glb", Vector3(pole_x, 0.0, z), Vector3.ONE, "SM_Streetlamp_Instanced")
			_add_spot_light(Vector3(pole_x + side * 1.0, 6.25, z), Vector3.DOWN, Color(1.0, 0.46, 0.20), 0.8, 12.0, 45.0, false)

func _build_service_yard() -> void:
	_box(self, Vector3(14.2, 0.08, 7.0), Vector3(14.0, 0.18, 20.0), "concrete", true, "SM_ServiceYard_Pad")
	_box(self, Vector3(14.2, 1.1, -3.0), Vector3(0.3, 2.2, 18.0), "rust", true, "SM_ServiceYard_Fence")
	for z in [-10.0, -4.0, 2.0, 8.0, 14.0]:
		_box(self, Vector3(14.2, 1.7, z), Vector3(0.4, 0.24, 0.22), "metal", false, "SM_Fence_Cap")
	_build_generator(Vector3(14.0, 0.2, 6.0))
	_build_relay(Vector3(0.0, 0.25, -43.0))
	_box(self, Vector3(-14.2, 1.0, 7.0), Vector3(7.0, 2.0, 0.35), "concrete_dark", true, "SM_ServiceWall")

func _build_generator(position: Vector3) -> void:
	_add_gltf_model(self, "res://assets/models/generated/diesel_generator.glb", position, Vector3.ONE, "SM_Hero_DieselGenerator")
	_add_static_box(self, position + Vector3(0, 1.25, 0), Vector3(3.0, 2.5, 1.85), "COL_GeneratorProxy")
	var generator := _make_interactable("activate", "", 1, "generator", Vector3(2.6, 2.0, 1.25))
	generator.position = position + Vector3(-1.75, 0.95, 0)
	add_child(generator)
	_box(generator, Vector3(0, 1.05, -0.25), Vector3(0.16, 0.10, 0.10), "red", false, "SM_Generator_StatusIndicator")
	var lamp := OmniLight3D.new()
	lamp.position = position + Vector3(0, 2.25, 1.35)
	lamp.light_color = Color(1.0, 0.36, 0.12)
	lamp.light_energy = 0.6
	lamp.omni_range = 4.0
	add_child(lamp)

func _build_relay(position: Vector3) -> void:
	_box(self, position + Vector3(0, 0.22, 0), Vector3(6.2, 0.45, 5.0), "concrete", true, "SM_RelayPlatform")
	_add_gltf_model(self, "res://assets/models/generated/signal_tower.glb", position, Vector3.ONE, "SM_Hero_RelayTower")
	_add_gltf_model(self, "res://assets/models/generated/relay_console.glb", position + Vector3(0, 0.25, 2.3), Vector3.ONE, "SM_Hero_RelayConsole")
	_add_static_box(self, position + Vector3(0, 1.0, 2.3), Vector3(2.1, 2.0, 1.2), "COL_RelayConsoleProxy")
	var relay := _make_interactable("repair", "", 1, "relay", Vector3(2.7, 2.5, 1.5))
	relay.position = position + Vector3(0, 1.15, 3.15)
	add_child(relay)
	_box(relay, Vector3(0, 1.12, -0.25), Vector3(0.22, 0.12, 0.08), "red", false, "SM_Relay_StatusIndicator")
	var beacon := OmniLight3D.new()
	beacon.position = position + Vector3(0, 19.4, 0)
	beacon.light_color = Color(1.0, 0.34, 0.09)
	beacon.light_energy = 2.0
	beacon.omni_range = 15.0
	add_child(beacon)

func _build_ladder(base: Vector3) -> void:
	for x in [-0.34, 0.34]:
		_box(self, base + Vector3(x, 0, 0.0), Vector3(0.07, 8.0, 0.07), "rust", false, "SM_RelayLadder_Rail")
	for y in range(0, 17):
		_box(self, base + Vector3(0, float(y) * 0.46 - 3.68, -0.02), Vector3(0.78, 0.06, 0.06), "metal", false, "SM_RelayLadder_Rung")

func _build_story_dressing() -> void:
	for index in range(7):
		var z := -32.0 + float(index) * 10.5
		var x := -6.6 if index % 2 == 0 else 6.6
		_box(self, Vector3(x, 0.75, z), Vector3(1.15, 1.5, 0.7), "rust", true, "SM_Barricade_Body")
		for side in [-1.0, 1.0]:
			_box(self, Vector3(x + side * 0.26, 0.8, z - 0.37), Vector3(0.18, 0.8, 0.06), "amber", false, "SM_Barricade_Reflector")
	for index in range(5):
		var z := 30.0 - float(index) * 13.0
		_build_utility_pole(Vector3(12.3, 0, z))
	_add_abandoned_car(Vector3(-5.5, 0.05, 15.0), 0.0)
	_add_abandoned_car(Vector3(5.1, 0.05, -8.0), 0.12)
	_add_crates(Vector3(-13.5, 0.0, -4.0))
	_add_crates(Vector3(12.0, 0.0, -26.0))
	_add_dead_tree(Vector3(-13.0, 0.0, 27.0))
	_add_dead_tree(Vector3(13.8, 0.0, -34.0))

func _build_utility_pole(position: Vector3) -> void:
	_cylinder(self, position + Vector3(0, 4.5, 0), 0.16, 9.0, "wood", "SM_UtilityPole")
	_box(self, position + Vector3(0, 8.7, 0), Vector3(2.0, 0.14, 0.14), "wood", false, "SM_UtilityPole_Crossbar")
	for x in [-0.7, 0.0, 0.7]:
		_sphere(self, position + Vector3(x, 8.9, 0), 0.15, "glass", "SM_UtilityPole_Insulator")
	_box(self, position + Vector3(-1.5, 8.4, 0), Vector3(0.04, 0.04, 20.0), "metal", false, "SM_UtilityCable")

func _add_abandoned_car(position: Vector3, rotation_y: float) -> void:
	var car := _add_gltf_model(self, "res://assets/models/generated/abandoned_sedan.glb", position, Vector3.ONE, "SM_AbandonedSedan")
	car.rotation.y = rotation_y
	_add_static_box(self, position + Vector3(0, 0.75, 0), Vector3(2.1, 1.55, 4.25), "COL_AbandonedSedanProxy")

func _add_crates(position: Vector3) -> void:
	for index in range(4):
		var x := float(index % 2) * 0.95
		var z := float(index / 2) * 0.92
		var crate_pos := position + Vector3(x, 0, z)
		_add_gltf_model(self, "res://assets/models/generated/supply_crate.glb", crate_pos, Vector3.ONE, "SM_SupplyCrate")
		_add_static_box(self, crate_pos + Vector3(0, 0.44, 0), Vector3(0.94, 0.94, 0.94), "COL_SupplyCrateProxy")

func _add_dead_tree(position: Vector3) -> void:
	_cylinder(self, position + Vector3(0, 1.55, 0), 0.2, 3.1, "wood", "SM_DeadTree_Trunk")
	for index in range(5):
		var side := -1.0 if index % 2 == 0 else 1.0
		var y := 1.9 + float(index) * 0.32
		var branch := _cylinder(self, position + Vector3(side * 0.55, y, 0), 0.07, 1.2, "wood", "SM_DeadTree_Branch")
		branch.rotation.z = side * -0.85

func _place_resources() -> void:
	_make_pickup("fuel", "pickup_fuel", Vector3(9.0, 0.45, 18.0), Vector3(0.58, 0.88, 0.42), "rust")
	_make_pickup("fuse", "pickup_fuse", Vector3(-8.3, 0.4, 3.0), Vector3(0.42, 0.52, 0.34), "amber")
	_make_pickup("fuse", "pickup_fuse", Vector3(9.8, 0.4, -13.0), Vector3(0.42, 0.52, 0.34), "amber")
	_make_pickup("coil", "pickup_coil", Vector3(-8.8, 0.65, -23.0), Vector3(0.55, 0.55, 0.55), "cyan")
	_make_pickup("battery", "pickup_battery", Vector3(7.1, 0.35, -2.0), Vector3(0.38, 0.48, 0.26), "cyan")
	_make_pickup("medkit", "pickup_medkit", Vector3(-5.0, 0.35, 23.0), Vector3(0.5, 0.42, 0.42), "red")

func _make_pickup(item_id: String, title_key: String, position: Vector3, size: Vector3, material_key: String) -> void:
	var pickup := _make_interactable("pickup", item_id, 1, title_key, size * 1.5)
	pickup.position = position
	add_child(pickup)
	if item_id == "fuel":
		_add_gltf_model(pickup, "res://assets/models/generated/fuel_can.glb", Vector3(0, size.y * 0.55, 0), Vector3.ONE * 0.78, "SM_Pickup_FuelCan")
	else:
		_box(pickup, Vector3(0, size.y * 0.52, 0), size, material_key, false, "SM_Pickup_" + item_id)

func _make_interactable(action: String, item: String, count: int, title: String, collision_size: Vector3) -> Area3D:
	var node: Variant = Area3D.new()
	node.collision_layer = 2
	node.collision_mask = 0
	node.monitoring = true
	node.monitorable = true
	node.set_script(INTERACTABLE_SCRIPT)
	node.action_id = action
	node.item_id = item
	node.amount = count
	node.title_key = title
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = collision_size
	collider.shape = shape
	node.add_child(collider)
	return node


func _add_gltf_model(parent: Node, path: String, position: Vector3, model_scale: Vector3, object_name: String) -> Node3D:
	var result: Node3D
	if ResourceLoader.exists(path):
		var packed := ResourceLoader.load(path) as PackedScene
		if packed != null:
			result = packed.instantiate() as Node3D
	if result == null:
		result = Node3D.new()
	result.name = object_name
	result.position = position
	result.scale = model_scale
	parent.add_child(result)
	return result

func _add_static_box(parent: Node, position: Vector3, size: Vector3, object_name: String) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = object_name
	body.position = position
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	parent.add_child(body)
	return body

func _box(parent: Node, position: Vector3, size: Vector3, material_key: Variant, collision: bool, object_name: String) -> Node3D:
	var owner: Node = parent
	var target: Node3D
	if collision:
		var body := StaticBody3D.new()
		body.name = object_name
		body.position = position
		parent.add_child(body)
		var shape := BoxShape3D.new()
		shape.size = size
		var collider := CollisionShape3D.new()
		collider.shape = shape
		body.add_child(collider)
		target = body
	else:
		target = MeshInstance3D.new()
		target.name = object_name
		target.position = position
		parent.add_child(target)
	var mesh_instance: MeshInstance3D
	if target is MeshInstance3D:
		mesh_instance = target
	else:
		mesh_instance = MeshInstance3D.new()
		target.add_child(mesh_instance)
		mesh_instance.name = object_name + "_Visual"
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh_instance.mesh = box_mesh
	if material_key is String and materials.has(material_key):
		mesh_instance.material_override = materials[material_key]
	elif material_key is Material:
		mesh_instance.material_override = material_key
	return target

func _cylinder(parent: Node, position: Vector3, radius: float, height: float, material_key: String, object_name: String) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = object_name
	mesh_instance.position = position
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = radius
	cylinder.bottom_radius = radius
	cylinder.height = height
	cylinder.radial_segments = 10
	mesh_instance.mesh = cylinder
	mesh_instance.material_override = materials.get(material_key, materials["metal"])
	parent.add_child(mesh_instance)
	return mesh_instance

func _sphere(parent: Node, position: Vector3, radius: float, material_key: String, object_name: String) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = object_name
	mesh_instance.position = position
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = 10
	sphere.rings = 6
	mesh_instance.mesh = sphere
	mesh_instance.material_override = materials.get(material_key, materials["metal"])
	parent.add_child(mesh_instance)
	return mesh_instance

func _add_point_light(position: Vector3, color: Color, energy: float, range_value: float, shadows: bool) -> void:
	var light := OmniLight3D.new()
	light.position = position
	light.light_color = color
	light.light_energy = energy
	light.omni_range = range_value
	light.shadow_enabled = shadows
	add_child(light)

func _add_spot_light(position: Vector3, direction: Vector3, color: Color, energy: float, range_value: float, angle: float, shadows: bool) -> void:
	var light := SpotLight3D.new()
	light.position = position
	light.rotation.x = deg_to_rad(-90.0)
	light.light_color = color
	light.light_energy = energy
	light.spot_range = range_value
	light.spot_angle = angle
	light.shadow_enabled = shadows
	add_child(light)
