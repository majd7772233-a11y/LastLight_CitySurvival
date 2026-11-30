extends CharacterBody3D

enum EnemyState { IDLE, PATROL, INVESTIGATE, CHASE, ATTACK, STAGGER, DEAD }

@export var max_health := 82.0
@export var move_speed := 2.7
@export var chase_speed := 3.65
@export var detection_range := 14.0
@export var attack_range := 1.6
@export var attack_damage := 9.0
@export var attack_interval := 1.35

var health := 82.0
var state: EnemyState = EnemyState.IDLE
var target: CharacterBody3D
var attack_timer := 0.0
var state_timer := 0.0
var stagger_timer := 0.0
var patrol_origin := Vector3.ZERO
var patrol_target := Vector3.ZERO
var phase := randf() * TAU
var _body_material: StandardMaterial3D
var _eye_material: StandardMaterial3D
var _head: MeshInstance3D
var _torso: MeshInstance3D

func configure(player: CharacterBody3D) -> void:
	target = player

func _ready() -> void:
	health = max_health
	patrol_origin = global_position
	patrol_target = patrol_origin + Vector3(randf_range(-3.0, 3.0), 0, randf_range(-4.0, 4.0))
	_build_body()

func _build_body() -> void:
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.95
	var collider := CollisionShape3D.new()
	collider.shape = capsule
	collider.position.y = 0.98
	add_child(collider)

	_body_material = StandardMaterial3D.new()
	_body_material.albedo_color = Color(0.16, 0.19, 0.17)
	_body_material.roughness = 0.96
	_eye_material = StandardMaterial3D.new()
	_eye_material.albedo_color = Color(0.35, 0.035, 0.025)
	_eye_material.emission_enabled = true
	_eye_material.emission = Color(0.9, 0.045, 0.018)
	_eye_material.emission_energy_multiplier = 1.35

	_torso = _box(Vector3(0, 1.08, 0), Vector3(0.68, 0.88, 0.38), _body_material, "Torso")
	_head = _sphere(Vector3(0, 1.77, -0.02), Vector3(0.34, 0.37, 0.31), _body_material, "Head")
	_box(Vector3(0, 1.47, -0.03), Vector3(0.28, 0.2, 0.28), _body_material, "Neck")
	_box(Vector3(0, 0.53, 0), Vector3(0.58, 0.64, 0.34), _body_material, "Pelvis")
	_box(Vector3(-0.43, 1.08, 0), Vector3(0.2, 0.72, 0.22), _body_material, "LeftArm")
	_box(Vector3(0.43, 1.08, 0), Vector3(0.2, 0.72, 0.22), _body_material, "RightArm")
	_box(Vector3(-0.18, 0.15, 0), Vector3(0.22, 0.54, 0.24), _body_material, "LeftLeg")
	_box(Vector3(0.18, 0.15, 0), Vector3(0.22, 0.54, 0.24), _body_material, "RightLeg")
	_box(Vector3(-0.11, 1.81, -0.286), Vector3(0.075, 0.06, 0.03), _eye_material, "LeftEye")
	_box(Vector3(0.11, 1.81, -0.286), Vector3(0.075, 0.06, 0.03), _eye_material, "RightEye")

func _box(local_position: Vector3, size: Vector3, material: Material, object_name: String) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.name = object_name
	instance.mesh = mesh
	instance.material_override = material
	instance.position = local_position
	add_child(instance)
	return instance

func _sphere(local_position: Vector3, size: Vector3, material: Material, object_name: String) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 12
	mesh.rings = 8
	var instance := MeshInstance3D.new()
	instance.name = object_name
	instance.mesh = mesh
	instance.scale = size
	instance.material_override = material
	instance.position = local_position
	add_child(instance)
	return instance

func _physics_process(delta: float) -> void:
	if state == EnemyState.DEAD or GameState.run_finished or GameState.is_paused:
		velocity.x = 0.0
		velocity.z = 0.0
		return

	attack_timer = maxf(0.0, attack_timer - delta)
	state_timer = maxf(0.0, state_timer - delta)
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = 0.0

	if state == EnemyState.STAGGER:
		stagger_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, delta * 8.0)
		velocity.z = move_toward(velocity.z, 0.0, delta * 8.0)
		move_and_slide()
		_animate_body(delta)
		if stagger_timer <= 0.0:
			state = EnemyState.CHASE if is_instance_valid(target) else EnemyState.PATROL
		return

	if target == null or not is_instance_valid(target):
		_set_state(EnemyState.IDLE)
		velocity.x = move_toward(velocity.x, 0.0, delta * 5.0)
		velocity.z = move_toward(velocity.z, 0.0, delta * 5.0)
		move_and_slide()
		return

	var distance := global_position.distance_to(target.global_position)
	if distance <= detection_range:
		if distance <= attack_range:
			_set_state(EnemyState.ATTACK)
			velocity.x = move_toward(velocity.x, 0.0, delta * 10.0)
			velocity.z = move_toward(velocity.z, 0.0, delta * 10.0)
			_face_target(delta)
			if attack_timer <= 0.0:
				attack_timer = attack_interval
				if target.has_method("take_damage"):
					target.call("take_damage", attack_damage)
				AudioManager.play_sfx("enemy_attack", -5.0, randf_range(0.9, 1.08))
		else:
			_set_state(EnemyState.CHASE)
			var direction := target.global_position - global_position
			direction.y = 0.0
			direction = direction.normalized()
			velocity.x = move_toward(velocity.x, direction.x * chase_speed, delta * 8.0)
			velocity.z = move_toward(velocity.z, direction.z * chase_speed, delta * 8.0)
			_face_direction(direction, delta)
	else:
		_patrol(delta)

	move_and_slide()
	_animate_body(delta)

func _patrol(delta: float) -> void:
	if state != EnemyState.PATROL and state != EnemyState.IDLE:
		_set_state(EnemyState.PATROL)
	if global_position.distance_to(patrol_target) < 0.7 or state_timer <= 0.0:
		patrol_target = patrol_origin + Vector3(randf_range(-4.0, 4.0), 0, randf_range(-5.0, 5.0))
		state_timer = randf_range(2.2, 4.5)
	var direction := patrol_target - global_position
	direction.y = 0.0
	direction = direction.normalized()
	velocity.x = move_toward(velocity.x, direction.x * move_speed, delta * 4.0)
	velocity.z = move_toward(velocity.z, direction.z * move_speed, delta * 4.0)
	if direction.length_squared() > 0.1:
		_face_direction(direction, delta)

func _face_target(delta: float) -> void:
	var direction := target.global_position - global_position
	direction.y = 0.0
	_face_direction(direction.normalized(), delta)

func _face_direction(direction: Vector3, delta: float) -> void:
	if direction.length_squared() < 0.001:
		return
	var desired := atan2(-direction.x, -direction.z)
	rotation.y = lerp_angle(rotation.y, desired, minf(1.0, delta * 5.0))

func _animate_body(delta: float) -> void:
	phase += delta * (7.0 if state == EnemyState.CHASE else 3.2)
	if _head != null:
		_head.rotation.x = sin(phase * 0.5) * 0.07
	if _torso != null:
		_torso.rotation.z = sin(phase) * (0.04 if state == EnemyState.CHASE else 0.018)

func take_damage(amount: float, source_position: Vector3) -> void:
	if state == EnemyState.DEAD:
		return
	health = maxf(0.0, health - amount)
	var knockback := global_position - source_position
	knockback.y = 0.0
	if knockback.length_squared() > 0.01:
		knockback = knockback.normalized()
		velocity += knockback * 3.0
	AudioManager.play_sfx("enemy_hit", -5.0, randf_range(0.88, 1.12))
	if health <= 0.0:
		_die()
	else:
		state = EnemyState.STAGGER
		stagger_timer = 0.22
		_eye_material.emission_energy_multiplier = 3.0
		get_tree().create_timer(0.18).timeout.connect(func():
			if is_instance_valid(self) and _eye_material != null:
				_eye_material.emission_energy_multiplier = 1.35
		)

func _set_state(new_state: EnemyState) -> void:
	if state == new_state:
		return
	state = new_state

func _die() -> void:
	state = EnemyState.DEAD
	GameState.notification_requested.emit(GameState.get_text("enemy_down"), 1.2)
	AudioManager.play_sfx("enemy_down", -5.0)
	var tween := create_tween()
	tween.tween_property(self, "rotation:z", deg_to_rad(84.0), 0.32)
	tween.parallel().tween_property(self, "position:y", 0.08, 0.32)
	tween.tween_interval(2.8)
	tween.tween_callback(queue_free)
