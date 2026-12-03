extends Node

var failures: Array[String] = []
var passed := 0

func _ready() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if condition:
		passed += 1
	else:
		failures.append(message)
		push_error("TEST_FAIL: " + message)

func _count_meshes(node: Node) -> int:
	var count := 1 if node is MeshInstance3D else 0
	for child in node.get_children():
		count += _count_meshes(child)
	return count

func _run() -> void:
	print("TEST_SUITE: Last Light vertical slice")

	var menu_resource := load("res://scenes/main_menu.tscn") as PackedScene
	_expect(menu_resource != null, "Main menu scene resource loads")
	if menu_resource != null:
		var menu := menu_resource.instantiate()
		get_tree().root.add_child(menu)
		await get_tree().process_frame
		_expect(menu.background != null and menu.background.texture != null, "Main menu key art loads")
		_expect(menu.title_label.text == "LAST LIGHT", "Main menu title is initialized")
		var viewport_size: Vector2 = get_viewport().get_visible_rect().size
		var title_rect: Rect2 = menu.title_label.get_global_rect()
		var menu_rect: Rect2 = menu.start_button.get_global_rect()
		_expect(title_rect.position.x >= 0.0 and title_rect.end.x <= viewport_size.x and title_rect.position.y >= 0.0 and title_rect.end.y <= viewport_size.y, "Main menu title stays inside the visible viewport")
		_expect(menu_rect.position.x >= 0.0 and menu_rect.end.x <= viewport_size.x and menu_rect.position.y >= 0.0 and menu_rect.end.y <= viewport_size.y, "Main menu start button stays inside the visible viewport")
		_expect(GameState.get_text("subtitle").unicode_at(0) >= 0x0600, "Arabic localization contains real Arabic Unicode")
		_expect(menu.start_button.pressed.is_connected(Callable(menu, "_start_game")), "Start button is connected to the game entry point")
		_expect(menu.quit_button.pressed.is_connected(Callable(menu, "_quit_game")), "Quit button is connected")
		_expect(ResourceLoader.exists("res://scenes/game.tscn"), "Main menu game destination exists")
		_expect(not menu.settings_panel.visible, "Settings panel starts hidden")
		menu.settings_button.pressed.emit()
		_expect(menu.settings_panel.visible, "Settings button opens the settings panel")
		menu.settings_button.pressed.emit()
		_expect(not menu.settings_panel.visible, "Settings button closes the settings panel")
		var original_language := GameState.language
		var original_sensitivity := GameState.mouse_sensitivity
		var original_volume := GameState.master_volume
		GameState.set_language("en")
		_expect(menu.start_button.text == "BEGIN SURVIVAL", "English language updates main menu text")
		GameState.set_language("ar")
		_expect("ابدأ" in menu.start_button.text, "Arabic language updates main menu text")
		_expect(menu.sensitivity_slider != null and menu.volume_slider != null, "Settings panel exposes both preference sliders")
		menu.sensitivity_slider.value = 0.0024
		_expect(is_equal_approx(GameState.mouse_sensitivity, 0.0024), "Sensitivity slider updates the runtime setting")
		menu.volume_slider.value = 0.72
		_expect(is_equal_approx(GameState.master_volume, 0.72), "Volume slider updates the runtime setting")
		var preferences := ConfigFile.new()
		var preferences_error := preferences.load("user://settings.cfg")
		_expect(preferences_error == OK, "User preferences are saved to the Godot user data directory")
		if preferences_error == OK:
			_expect(is_equal_approx(float(preferences.get_value("controls", "mouse_sensitivity", 0.0)), 0.0024), "Mouse sensitivity is persisted")
			_expect(is_equal_approx(float(preferences.get_value("audio", "master_volume", 0.0)), 0.72), "Master volume is persisted")
			_expect(str(preferences.get_value("display", "language", "")) == "ar", "Language preference is persisted")
		GameState.set_language(original_language)
		menu.sensitivity_slider.value = original_sensitivity
		menu.volume_slider.value = original_volume
		menu.queue_free()
		await get_tree().process_frame

	var game_resource := load("res://scenes/game.tscn") as PackedScene
	_expect(game_resource != null, "Game scene resource loads")
	if game_resource == null:
		_finish()
		return

	var game := game_resource.instantiate()
	get_tree().root.add_child(game)
	await get_tree().process_frame
	await get_tree().process_frame

	var world := game.get_node_or_null("World")
	_expect(world != null, "World root is created")
	_expect(game.get_node_or_null("Player") != null, "Player controller is created")
	_expect(game.get_node_or_null("HUD") != null, "HUD is created")
	var hud_node: Node = game.get_node_or_null("HUD")
	var viewport_rect: Rect2 = Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size)
	var hud_inventory: Label = hud_node.get("inventory_label") as Label if hud_node != null else null
	var hud_objective: Label = hud_node.get("objective_label") as Label if hud_node != null else null
	var hud_interaction: Label = hud_node.get("interaction_label") as Label if hud_node != null else null
	_expect(hud_inventory != null and viewport_rect.encloses(hud_inventory.get_global_rect()), "HUD inventory text stays inside the visible viewport")
	_expect(hud_objective != null and viewport_rect.encloses(hud_objective.get_global_rect()), "HUD objective text stays inside the visible viewport")
	_expect(hud_interaction != null and viewport_rect.encloses(hud_interaction.get_global_rect()), "HUD interaction prompt stays inside the visible viewport")
	_expect(world != null and world.get_node_or_null("SM_Hero_DieselGenerator") != null, "Authored diesel generator is instanced")
	_expect(world != null and world.get_node_or_null("SM_Hero_RelayTower") != null, "Authored signal tower is instanced")
	_expect(world != null and world.get_node_or_null("SM_Hero_RelayConsole") != null, "Authored relay console is instanced")

	var test_enemy := CharacterBody3D.new()
	test_enemy.set_script(load("res://scripts/enemies/infected.gd"))
	test_enemy.call("configure", game.get_node("Player"))
	world.add_child(test_enemy)
	test_enemy.global_position = game.get_node("Player").global_position + Vector3(0, 0, -6)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_expect(int(test_enemy.get("state")) == 3, "Infected detects the player and enters chase state")
	test_enemy.call("take_damage", 20.0, game.get_node("Player").global_position)
	_expect(int(test_enemy.get("state")) == 5 and float(test_enemy.get("health")) < float(test_enemy.get("max_health")), "Infected receives damage and enters stagger state")
	await get_tree().create_timer(0.25).timeout
	_expect(int(test_enemy.get("state")) == 3, "Infected recovers from stagger and resumes chasing")
	test_enemy.call("take_damage", 100.0, game.get_node("Player").global_position)
	_expect(int(test_enemy.get("state")) == 6, "Infected reaches the dead state after lethal damage")
	await get_tree().create_timer(3.25).timeout
	_expect(not is_instance_valid(test_enemy), "Defeated infected is cleaned up after its death animation")

	var areas := world.find_children("*", "Area3D", true, false) if world != null else []
	_expect(areas.size() >= 8, "All eight resource/objective interaction areas exist")

	for asset_name in ["diesel_generator", "relay_console", "signal_tower", "road_barricade", "streetlamp", "supply_crate", "fuel_can", "abandoned_sedan"]:
		var asset := load("res://assets/models/generated/" + asset_name + ".glb") as PackedScene
		_expect(asset != null, "GLB imports: " + asset_name)
		if asset != null:
			var instance := asset.instantiate()
			_expect(_count_meshes(instance) > 0, "GLB contains visible meshes: " + asset_name)
			instance.free()

	GameState.reset_run()
	_expect(not GameState.try_repair_relay(), "Relay cannot be repaired before generator startup")
	GameState.add_item("fuel", 1)
	_expect(not GameState.try_start_generator(), "Generator is gated until required signal parts are collected")
	_expect(int(GameState.inventory.get("fuel", 0)) == 1, "Failed generator attempt does not consume fuel")

	GameState.add_item("fuse", 2)
	GameState.add_item("coil", 1)
	_expect(GameState.mission_stage == 1, "Collecting all signal parts advances mission to generator objective")
	_expect(GameState.try_start_generator(), "Generator starts after resources are collected")
	_expect(GameState.generator_online, "Generator state becomes online")
	_expect(int(GameState.inventory.get("fuel", 0)) == 0, "Generator consumes one fuel can")

	_expect(GameState.try_repair_relay(), "Relay repairs after generator startup and required parts")
	_expect(GameState.relay_repaired, "Relay state becomes repaired")
	_expect(int(GameState.inventory.get("fuse", 0)) == 0 and int(GameState.inventory.get("coil", 0)) == 0, "Relay consumes two fuses and one coil")
	_expect(GameState.start_transmission(), "Transmission starts after relay repair")
	_expect(not GameState.start_transmission(), "Transmission cannot be started twice")
	GameState.advance_transmission(12.0)
	_expect(GameState.run_finished and GameState.health > 0.0, "Transmission completion records a win")

	GameState.reset_run()
	GameState.apply_damage(100.0)
	_expect(GameState.run_finished and GameState.health == 0.0, "Zero health records a loss")

	if is_instance_valid(game):
		game.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	_finish()

func _finish() -> void:
	if failures.is_empty():
		print("TEST_RESULT: PASS — %d assertions" % passed)
		get_tree().quit(0)
	else:
		print("TEST_RESULT: FAIL — %d passed, %d failed" % [passed, failures.size()])
		for failure in failures:
			print(" - " + failure)
		get_tree().quit(1)
