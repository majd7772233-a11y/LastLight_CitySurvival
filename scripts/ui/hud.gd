extends CanvasLayer

var ui_root: Control
var health_bar: ProgressBar
var health_label: Label
var stamina_bar: ProgressBar
var stamina_label: Label
var battery_bar: ProgressBar
var battery_label: Label
var inventory_label: Label
var objective_label: Label
var objective_header: Label
var interaction_label: Label
var notification_label: Label
var transmission_bar: ProgressBar
var pause_overlay: ColorRect
var result_overlay: ColorRect
var result_label: Label
var _notification_timer := 0.0
var _is_built := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_connect_state()
	refresh_all()

func _build_ui() -> void:
	ui_root = Control.new()
	ui_root.name = "HUDRoot"
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui_root)

	var top_left := _panel(ui_root, Vector2(28, 26), Vector2(365, 150), Color(0.018, 0.034, 0.045, 0.83))
	health_label = _label(top_left, "HEALTH", Vector2(18, 10), Vector2(150, 22), 13, Color(0.76, 0.86, 0.89))
	health_bar = _bar(top_left, Vector2(18, 35), Vector2(325, 13), Color(0.76, 0.2, 0.15))
	stamina_label = _label(top_left, "STAMINA", Vector2(18, 58), Vector2(150, 22), 13, Color(0.76, 0.86, 0.89))
	stamina_bar = _bar(top_left, Vector2(18, 83), Vector2(325, 11), Color(0.78, 0.65, 0.25))
	battery_label = _label(top_left, "FLASHLIGHT", Vector2(18, 105), Vector2(150, 22), 12, Color(0.76, 0.86, 0.89))
	battery_bar = _bar(top_left, Vector2(18, 128), Vector2(325, 10), Color(0.32, 0.72, 0.84))

	var objective_panel := _panel(ui_root, Vector2(28, 194), Vector2(365, 126), Color(0.018, 0.034, 0.045, 0.76))
	objective_header = _label(objective_panel, "", Vector2(18, 10), Vector2(325, 20), 12, Color(0.93, 0.57, 0.24))
	objective_header.text = "OBJECTIVE"
	objective_label = _label(objective_panel, "", Vector2(18, 36), Vector2(325, 80), 16, Color(0.88, 0.92, 0.92))
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var inventory_panel := _panel(ui_root, Vector2.ZERO, Vector2(365, 92), Color(0.018, 0.034, 0.045, 0.78))
	inventory_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	inventory_panel.offset_left = 28
	inventory_panel.offset_top = -118
	inventory_panel.offset_right = 393
	inventory_panel.offset_bottom = -26
	inventory_label = _label(inventory_panel, "", Vector2(18, 18), Vector2(330, 58), 15, Color(0.83, 0.89, 0.9))
	inventory_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	interaction_label = _label(ui_root, "", Vector2.ZERO, Vector2(620, 42), 18, Color(0.96, 0.88, 0.7))
	interaction_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	interaction_label.offset_left = -310
	interaction_label.offset_top = -150
	interaction_label.offset_right = 310
	interaction_label.offset_bottom = -108
	interaction_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interaction_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	interaction_label.add_theme_constant_override("shadow_offset_x", 2)
	interaction_label.add_theme_constant_override("shadow_offset_y", 2)

	var crosshair := _label(ui_root, "•", Vector2.ZERO, Vector2(24, 24), 24, Color(0.78, 0.91, 0.93, 0.85))
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	crosshair.offset_left = -12
	crosshair.offset_top = -17
	crosshair.offset_right = 12
	crosshair.offset_bottom = 7
	crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	crosshair.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	notification_label = _label(ui_root, "", Vector2.ZERO, Vector2(700, 52), 17, Color(1.0, 0.79, 0.5))
	notification_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	notification_label.offset_left = -350
	notification_label.offset_top = 46
	notification_label.offset_right = 350
	notification_label.offset_bottom = 98
	notification_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notification_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	notification_label.add_theme_constant_override("shadow_offset_x", 2)
	notification_label.add_theme_constant_override("shadow_offset_y", 2)

	var transmission_panel := _panel(ui_root, Vector2.ZERO, Vector2(470, 76), Color(0.018, 0.034, 0.045, 0.78))
	transmission_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	transmission_panel.offset_left = -235
	transmission_panel.offset_top = 130
	transmission_panel.offset_right = 235
	transmission_panel.offset_bottom = 206
	transmission_bar = _bar(transmission_panel, Vector2(24, 43), Vector2(422, 13), Color(0.16, 0.78, 0.86))
	transmission_bar.max_value = 12.0
	transmission_panel.visible = false

	_build_pause_overlay()
	_build_result_overlay()
	_is_built = true

func _build_pause_overlay() -> void:
	pause_overlay = ColorRect.new()
	pause_overlay.name = "PauseOverlay"
	pause_overlay.color = Color(0.004, 0.012, 0.019, 0.88)
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.visible = false
	pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	ui_root.add_child(pause_overlay)

	var panel := _panel(pause_overlay, Vector2.ZERO, Vector2(440, 470), Color(0.025, 0.047, 0.058, 0.97))
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -220
	panel.offset_top = -235
	panel.offset_right = 220
	panel.offset_bottom = 235
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	var title := _label(box, "PAUSED", Vector2.ZERO, Vector2(400, 66), 30, Color(0.94, 0.72, 0.45))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var controls := _label(box, "", Vector2.ZERO, Vector2(400, 85), 14, Color(0.73, 0.82, 0.85))
	controls.text = GameState.get_text("controls")
	controls.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_add_button(box, "resume", _resume)
	_add_button(box, "language", _toggle_language)
	_add_button(box, "restart", _restart)
	_add_button(box, "main_menu", _main_menu)

func _build_result_overlay() -> void:
	result_overlay = ColorRect.new()
	result_overlay.name = "ResultOverlay"
	result_overlay.color = Color(0.003, 0.01, 0.016, 0.92)
	result_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	result_overlay.visible = false
	result_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	ui_root.add_child(result_overlay)
	var panel := _panel(result_overlay, Vector2.ZERO, Vector2(520, 320), Color(0.025, 0.047, 0.058, 0.98))
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -260
	panel.offset_top = -160
	panel.offset_right = 260
	panel.offset_bottom = 160
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 16)
	panel.add_child(box)
	result_label = _label(box, "", Vector2.ZERO, Vector2(480, 100), 26, Color(0.95, 0.72, 0.43))
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_add_button(box, "restart", _restart)
	_add_button(box, "main_menu", _main_menu)

func _connect_state() -> void:
	GameState.stats_updated.connect(_refresh_stats)
	GameState.inventory_updated.connect(_refresh_inventory)
	GameState.objective_updated.connect(_refresh_objective)
	GameState.language_updated.connect(refresh_all)
	GameState.notification_requested.connect(show_notification)
	GameState.mission_finished.connect(_on_mission_finished)

func _process(delta: float) -> void:
	if _notification_timer > 0.0:
		_notification_timer -= delta
		if _notification_timer <= 0.0 and is_instance_valid(notification_label):
			notification_label.text = ""

func refresh_all() -> void:
	_refresh_stats()
	_refresh_inventory()
	_refresh_objective()
	if _is_built:
		_update_menu_language()

func _refresh_stats() -> void:
	if not is_instance_valid(health_bar):
		return
	health_bar.value = GameState.health
	stamina_bar.value = GameState.stamina
	battery_bar.value = GameState.flashlight_battery
	transmission_bar.value = GameState.transmission_progress
	health_label.text = GameState.get_text("health")
	stamina_label.text = GameState.get_text("stamina")
	battery_label.text = GameState.get_text("battery")
	if is_instance_valid(transmission_bar):
		transmission_bar.get_parent().visible = GameState.transmission_started and not GameState.run_finished

func _refresh_inventory() -> void:
	if is_instance_valid(inventory_label):
		inventory_label.text = "%s\n%s" % [GameState.get_text("inventory"), GameState.get_inventory_line()]
		inventory_label.text_direction = Control.TEXT_DIRECTION_RTL if GameState.language == "ar" else Control.TEXT_DIRECTION_LTR

func _refresh_objective() -> void:
	if is_instance_valid(objective_label):
		objective_header.text = GameState.get_text("objective")
		objective_label.text = GameState.get_objective_text()
		objective_label.text_direction = Control.TEXT_DIRECTION_RTL if GameState.language == "ar" else Control.TEXT_DIRECTION_LTR

func show_interaction(label: String) -> void:
	if is_instance_valid(interaction_label):
		interaction_label.text = label
		interaction_label.text_direction = Control.TEXT_DIRECTION_RTL if GameState.language == "ar" else Control.TEXT_DIRECTION_LTR

func show_notification(message: String, duration: float = 2.0) -> void:
	if is_instance_valid(notification_label):
		notification_label.text = message
		notification_label.text_direction = Control.TEXT_DIRECTION_RTL if GameState.language == "ar" else Control.TEXT_DIRECTION_LTR
		_notification_timer = duration

func show_pause() -> void:
	if is_instance_valid(pause_overlay):
		pause_overlay.visible = true
		_update_menu_language()

func hide_pause() -> void:
	if is_instance_valid(pause_overlay):
		pause_overlay.visible = false

func _update_menu_language() -> void:
	if not is_instance_valid(pause_overlay):
		return
	var stack := pause_overlay.find_child("VBoxContainer", true, false) as VBoxContainer
	if stack == null:
		return
	if stack.get_child_count() >= 6:
		(stack.get_child(0) as Label).text = "PAUSED" if GameState.language == "en" else "متوقف مؤقتًا"
		(stack.get_child(1) as Label).text = GameState.get_text("controls")
		for index in range(2, 6):
			var button := stack.get_child(index) as Button
			var keys := ["resume", "language", "restart", "main_menu"]
			button.text = GameState.get_text(keys[index - 2])

func _add_button(parent: Node, key: String, callback: Callable) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(380, 48)
	button.text = GameState.get_text(key)
	button.add_theme_font_size_override("font_size", 17)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.06, 0.11, 0.13, 0.94)
	normal.border_color = Color(0.42, 0.54, 0.54, 0.8)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(4)
	normal.content_margin_left = 14
	normal.content_margin_right = 14
	normal.content_margin_top = 8
	normal.content_margin_bottom = 8
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.12, 0.2, 0.21, 1.0)
	hover.border_color = Color(0.95, 0.54, 0.22, 0.95)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_color_override("font_color", Color(0.89, 0.94, 0.94))
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _panel(parent: Node, offset: Vector2, size: Vector2, color: Color) -> Panel:
	var panel := Panel.new()
	parent.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	panel.position = offset
	panel.custom_minimum_size = size
	panel.size = size
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Color(0.31, 0.43, 0.46, 0.62)
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	panel.add_theme_stylebox_override("panel", style)
	return panel

func _label(parent: Node, text: String, offset: Vector2, size: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	parent.add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	label.text = text
	label.position = offset
	label.custom_minimum_size = size
	label.size = size
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	return label

func _bar(parent: Node, offset: Vector2, size: Vector2, fill_color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	parent.add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	bar.position = offset
	bar.custom_minimum_size = size
	bar.size = size
	bar.show_percentage = false
	bar.max_value = 100.0
	bar.value = 100.0
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0.018, 0.03, 0.04, 0.95)
	background.set_corner_radius_all(3)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", background)
	bar.add_theme_stylebox_override("fill", fill)
	return bar

func _on_mission_finished(won: bool, _reason: String) -> void:
	if is_instance_valid(result_overlay):
		result_overlay.visible = true
		result_label.text = GameState.get_text("mission_won" if won else "mission_lost")
		if won:
			result_label.add_theme_color_override("font_color", Color(0.54, 0.88, 0.78))
		else:
			result_label.add_theme_color_override("font_color", Color(0.92, 0.42, 0.33))
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true

func _resume() -> void:
	GameState.is_paused = false
	get_tree().paused = false
	var player := get_node_or_null("/root/Game/Player")
	if player != null:
		player.call("capture_mouse")
	hide_pause()

func _toggle_language() -> void:
	GameState.toggle_language()
	refresh_all()
	_update_menu_language()

func _restart() -> void:
	get_tree().paused = false
	GameState.reset_run()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().reload_current_scene()

func _main_menu() -> void:
	get_tree().paused = false
	GameState.is_paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
