extends CharacterBody3D

signal interaction_changed(label: String)

const WALK_SPEED := 4.8
const SPRINT_SPEED := 7.6
const CROUCH_SPEED := 2.5
const JUMP_VELOCITY := 6.2
const ATTACK_RANGE := 2.2
const ATTACK_DAMAGE := 34.0

var mouse_captured := true
var flashlight_on := true
var crouching := false
var attack_cooldown := 0.0
var footstep_timer := 0.0
var bob_time := 0.0
var target_interactable: Node = null
var camera: Camera3D
var head: Node3D
var flashlight: SpotLight3D
var body_shape: CollisionShape3D
var weapon_visual: MeshInstance3D

func _ready() -> void:
	name = "Player"
	_build_player()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	mouse_captured = true
	GameState.stats_updated.connect(_on_stats_updated)

func _build_player() -> void:
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.8
	body_shape = CollisionShape3D.new()
	body_shape.name = "BodyCollider"
	body_shape.shape = capsule
	body_shape.position.y = 0.9
	add_child(body_shape)

	head = Node3D.new()
	head.name = "Head"
	head.position.y = 1.58
	add_child(head)

	camera = Camera3D.new()
	camera.name = "PlayerCamera"
	camera.current = true
	camera.fov = 78.0
	camera.near = 0.06
	head.add_child(camera)

	flashlight = SpotLight3D.new()
	flashlight.name = "Flashlight"
	flashlight.light_color = Color(0.78, 0.86, 1.0)
	flashlight.light_energy = 3.2
	flashlight.spot_range = 28.0
	flashlight.spot_angle = 25.0
	flashlight.spot_attenuation = 1.45
	flashlight.shadow_enabled = true
	flashlight.shadow_bias = 0.08
	flashlight.position = Vector3(0.12, -0.08, -0.12)
	camera.add_child(flashlight)

	var weapon_mesh := BoxMesh.new()
	weapon_mesh.size = Vector3(0.16, 0.12, 0.55)
	weapon_visual = MeshInstance3D.new()
	weapon_visual.name = "ImprovisedPipe"
	weapon_visual.mesh = weapon_mesh
	weapon_visual.position = Vector3(0.32, -0.31, -0.58)
	weapon_visual.rotation_degrees = Vector3(5, -7, 8)
	var weapon_material := StandardMaterial3D.new()
	weapon_material.albedo_color = Color(0.13, 0.16, 0.17)
	weapon_material.metallic = 0.82
	weapon_material.roughness = 0.38
	weapon_visual.material_override = weapon_material
	camera.add_child(weapon_visual)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and mouse_captured and not GameState.is_paused:
		rotate_y(-event.relative.x * GameState.mouse_sensitivity)
		head.rotate_x(-event.relative.y * GameState.mouse_sensitivity)
		head.rotation.x = clampf(head.rotation.x, deg_to_rad(-86), deg_to_rad(86))
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_ESCAPE:
			_toggle_pause()
		elif event.physical_keycode == KEY_F:
			_toggle_flashlight()
		elif event.physical_keycode == KEY_E:
			_interact()
		elif event.physical_keycode == KEY_Q:
			_use_medkit()
		elif event.physical_keycode == KEY_R:
			_use_battery()
		elif event.physical_keycode == KEY_CTRL:
			_set_crouch(not crouching)
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT and not GameState.is_paused:
			_attack()

func _physics_process(delta: float) -> void:
	if GameState.is_paused or GameState.run_finished:
		velocity.x = move_toward(velocity.x, 0.0, 14.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 14.0 * delta)
		return

	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	_update_flashlight(delta)
	_update_interaction_target()

	if not is_on_floor():
		velocity.y -= 20.0 * delta
	elif Input.is_physical_key_pressed(KEY_SPACE) and not crouching:
		velocity.y = JUMP_VELOCITY

	var input_vector := Vector2.ZERO
	input_vector.x = float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
	input_vector.y = float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	if input_vector.length() > 1.0:
		input_vector = input_vector.normalized()

	var moving := input_vector.length_squared() > 0.01
	var wants_sprint := Input.is_physical_key_pressed(KEY_SHIFT) and moving and not crouching and GameState.stamina > 1.0
	var speed := CROUCH_SPEED if crouching else (SPRINT_SPEED if wants_sprint else WALK_SPEED)
	if wants_sprint:
		GameState.set_stamina(GameState.stamina - 26.0 * delta)
	else:
		GameState.set_stamina(GameState.stamina + 17.0 * delta)

	var direction := (transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
	var acceleration := 18.0 if is_on_floor() else 6.0
	velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
	velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)

	if moving and is_on_floor():
		bob_time += delta * (13.0 if wants_sprint else 9.0)
		head.position.y = (0.98 if crouching else 1.58) + sin(bob_time) * (0.012 if wants_sprint else 0.007)
		footstep_timer -= delta
		if footstep_timer <= 0.0:
			footstep_timer = 0.34 if wants_sprint else 0.48
			AudioManager.play_sfx("footstep", -8.0, randf_range(0.9, 1.08))
	else:
		head.position.y = move_toward(head.position.y, 0.98 if crouching else 1.58, delta * 3.0)

	move_and_slide()

func _set_crouch(value: bool) -> void:
	crouching = value
	var capsule := body_shape.shape as CapsuleShape3D
	capsule.height = 1.15 if crouching else 1.8
	body_shape.position.y = 0.58 if crouching else 0.9
	head.position.y = 0.98 if crouching else 1.58

func _toggle_flashlight() -> void:
	if GameState.flashlight_battery <= 0.0:
		GameState.notification_requested.emit(GameState.get_text("battery_low"), 1.8)
		return
	flashlight_on = not flashlight_on
	flashlight.visible = flashlight_on
	AudioManager.play_sfx("switch", -7.0, 1.0)

func _update_flashlight(delta: float) -> void:
	if flashlight_on:
		GameState.set_flashlight_battery(GameState.flashlight_battery - 0.38 * delta)
		if GameState.flashlight_battery <= 0.0:
			flashlight_on = false
			flashlight.visible = false
			GameState.notification_requested.emit(GameState.get_text("battery_low"), 2.5)
	else:
		GameState.set_flashlight_battery(GameState.flashlight_battery + 0.10 * delta)

func _update_interaction_target() -> void:
	var hit := _raycast(3.4)
	var found: Node = null
	if not hit.is_empty():
		var collider: Object = hit.get("collider")
		if collider is Node and collider.has_method("interact"):
			found = collider
	if found != target_interactable:
		target_interactable = found
		if target_interactable != null:
			interaction_changed.emit(str(target_interactable.call("get_prompt")))
		else:
			interaction_changed.emit("")

func _interact() -> void:
	if target_interactable != null and is_instance_valid(target_interactable) and target_interactable.has_method("interact"):
		target_interactable.call("interact", self)
		_update_interaction_target()

func _attack() -> void:
	if attack_cooldown > 0.0:
		return
	attack_cooldown = 0.62
	weapon_visual.rotation.x = -0.62
	var tween := create_tween()
	tween.tween_property(weapon_visual, "rotation:x", 0.08, 0.16)
	tween.tween_property(weapon_visual, "rotation:x", 0.0, 0.14)
	AudioManager.play_sfx("melee", -5.0, randf_range(0.94, 1.04))
	var hit := _raycast(2.15)
	if not hit.is_empty():
		var collider: Object = hit.get("collider")
		if collider is Node and collider.has_method("take_damage"):
			collider.call("take_damage", ATTACK_DAMAGE, global_position)

func _raycast(distance: float) -> Dictionary:
	var from := camera.global_position
	var to := from + (-camera.global_transform.basis.z * distance)
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [get_rid()]
	query.collision_mask = 3
	query.collide_with_areas = true
	query.collide_with_bodies = true
	return get_world_3d().direct_space_state.intersect_ray(query)

func _use_medkit() -> void:
	if GameState.health >= GameState.MAX_HEALTH:
		return
	if GameState.consume_item("medkit", 1):
		GameState.restore_health(42.0)
		AudioManager.play_sfx("medkit", -7.0)
	else:
		GameState.notification_requested.emit(GameState.get_text("need_medkit"), 1.5)

func _use_battery() -> void:
	if GameState.flashlight_battery > 82.0:
		return
	if GameState.consume_item("battery", 1):
		GameState.set_flashlight_battery(100.0)
		if flashlight_on:
			flashlight.visible = true
		AudioManager.play_sfx("battery", -6.0)
	else:
		GameState.notification_requested.emit(GameState.get_text("need_battery"), 1.5)

func take_damage(amount: float) -> void:
	GameState.apply_damage(amount)
	AudioManager.play_sfx("hurt", -4.0, randf_range(0.9, 1.1))

func _toggle_pause() -> void:
	if GameState.run_finished:
		return
	GameState.is_paused = not GameState.is_paused
	get_tree().paused = GameState.is_paused
	if GameState.is_paused:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		mouse_captured = false
		if has_node("/root/Game/HUD"):
			get_node("/root/Game/HUD").show_pause()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		mouse_captured = true
		if has_node("/root/Game/HUD"):
			get_node("/root/Game/HUD").hide_pause()

func release_mouse() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	mouse_captured = false

func capture_mouse() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	mouse_captured = true

func _on_stats_updated() -> void:
	pass
