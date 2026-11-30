extends Node3D

const WORLD_SCRIPT = preload("res://scripts/world/world_builder.gd")
const PLAYER_SCRIPT = preload("res://scripts/player/player_controller.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemies/infected.gd")
const HUD_SCRIPT = preload("res://scripts/ui/hud.gd")

var world
var player: CharacterBody3D
var hud: CanvasLayer
var transmission_wave_started := false
var second_wave_started := false

func _ready() -> void:
	name = "Game"
	get_tree().paused = false
	GameState.reset_run()
	_build_world()
	_build_player()
	_build_enemies()
	_build_hud()
	GameState.notification_requested.emit(GameState.get_objective_text(), 4.5)
	AudioManager.play_ambient()

func _process(delta: float) -> void:
	if GameState.transmission_started and not GameState.run_finished:
		GameState.advance_transmission(delta)
		if not transmission_wave_started:
			transmission_wave_started = true
			_spawn_enemy(Vector3(-4.0, 0.1, -47.0))
			_spawn_enemy(Vector3(5.0, 0.1, -53.0))
		if GameState.transmission_progress >= 5.0 and not second_wave_started:
			second_wave_started = true
			_spawn_enemy(Vector3(-7.0, 0.1, -37.0))

func _build_world() -> void:
	world = WORLD_SCRIPT.new()
	world.name = "World"
	add_child(world)
	world.call("build")

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	player.name = "Player"
	player.position = Vector3(0.0, 0.14, 36.0)
	add_child(player)
	world.set("player", player)

func _build_enemies() -> void:
	var spawn_points: Array = world.get("enemy_spawns")
	for index in range(mini(2, spawn_points.size())):
		_spawn_enemy(spawn_points[index])

func _spawn_enemy(spawn_position: Vector3) -> void:
	if not is_instance_valid(player):
		return
	var enemy := CharacterBody3D.new()
	enemy.set_script(ENEMY_SCRIPT)
	enemy.call("configure", player)
	enemy.position = spawn_position
	world.add_child(enemy)

func _build_hud() -> void:
	hud = HUD_SCRIPT.new()
	hud.name = "HUD"
	add_child(hud)
	player.connect("interaction_changed", Callable(hud, "show_interaction"))
