extends Control

var background: TextureRect
var title_label: Label
var subtitle_label: Label
var start_button: Button
var settings_button: Button
var language_button: Button
var quit_button: Button
var settings_panel: PanelContainer
var controls_label: Label
var settings_title_label: Label
var sensitivity_title_label: Label
var volume_title_label: Label
var sensitivity_slider: HSlider
var volume_slider: HSlider

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	_build_menu()
	GameState.language_updated.connect(_refresh_text)
	_refresh_text()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	AudioManager.play_ambient()

func _build_menu() -> void:
	background = TextureRect.new()
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var texture_path := "res://assets/ui/title_keyart.png"
	if ResourceLoader.exists(texture_path):
		background.texture = load(texture_path)
	else:
		background.modulate = Color(0.22, 0.3, 0.34)
	add_child(background)

	var darken := ColorRect.new()
	darken.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	darken.color = Color(0.003, 0.012, 0.02, 0.46)
	darken.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(darken)

	var left_gradient := ColorRect.new()
	left_gradient.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	left_gradient.anchor_right = 0.64
	left_gradient.color = Color(0.003, 0.012, 0.02, 0.32)
	left_gradient.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(left_gradient)

	var top_line := ColorRect.new()
	add_child(top_line)
	top_line.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	top_line.position = Vector2(70, 68)
	top_line.size = Vector2(92, 3)
	top_line.color = Color(1.0, 0.47, 0.19, 0.95)

	title_label = Label.new()
	add_child(title_label)
	title_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	title_label.position = Vector2(66, 78)
	title_label.size = Vector2(690, 112)
	title_label.text = "LAST LIGHT"
	title_label.add_theme_font_size_override("font_size", 70)
	title_label.add_theme_color_override("font_color", Color(0.91, 0.95, 0.94))
	title_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	title_label.add_theme_constant_override("shadow_offset_x", 3)
	title_label.add_theme_constant_override("shadow_offset_y", 4)

	subtitle_label = Label.new()
	add_child(subtitle_label)
	subtitle_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	subtitle_label.position = Vector2(72, 190)
	subtitle_label.size = Vector2(680, 48)
	subtitle_label.add_theme_font_size_override("font_size", 21)
	subtitle_label.add_theme_color_override("font_color", Color(0.76, 0.85, 0.87))

	var tagline := Label.new()
	add_child(tagline)
	tagline.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	tagline.position = Vector2(74, 254)
	tagline.size = Vector2(570, 32)
	tagline.text = "A COASTAL CITY. ONE LAST SIGNAL."
	tagline.add_theme_font_size_override("font_size", 12)
	tagline.add_theme_color_override("font_color", Color(0.94, 0.55, 0.26))
	tagline.add_theme_constant_override("letter_spacing", 2)

	var menu_panel := PanelContainer.new()
	add_child(menu_panel)
	menu_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	menu_panel.position = Vector2(70, 390)
	menu_panel.custom_minimum_size = Vector2(390, 300)
	menu_panel.size = Vector2(390, 300)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.012, 0.03, 0.04, 0.78)
	panel_style.border_color = Color(0.28, 0.42, 0.44, 0.75)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(5)
	panel_style.content_margin_left = 20
	panel_style.content_margin_right = 20
	panel_style.content_margin_top = 20
	panel_style.content_margin_bottom = 20
	menu_panel.add_theme_stylebox_override("panel", panel_style)

	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 13)
	menu_panel.add_child(stack)
	start_button = _button(stack, "start", _start_game, true)
	settings_button = _button(stack, "settings", _toggle_settings)
	language_button = _button(stack, "language", _toggle_language)
	quit_button = _button(stack, "quit", _quit_game)

	settings_panel = PanelContainer.new()
	add_child(settings_panel)
	settings_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	settings_panel.position = Vector2(490, 350)
	settings_panel.custom_minimum_size = Vector2(430, 330)
	settings_panel.size = Vector2(430, 330)
	settings_panel.visible = false
	var setting_style := panel_style.duplicate() as StyleBoxFlat
	setting_style.bg_color = Color(0.012, 0.03, 0.04, 0.94)
	settings_panel.add_theme_stylebox_override("panel", setting_style)
	var settings_stack := VBoxContainer.new()
	settings_stack.add_theme_constant_override("separation", 7)
	settings_panel.add_child(settings_stack)

	settings_title_label = Label.new()
	settings_title_label.add_theme_font_size_override("font_size", 16)
	settings_title_label.add_theme_color_override("font_color", Color(0.94, 0.58, 0.3))
	settings_stack.add_child(settings_title_label)

	controls_label = Label.new()
	controls_label.custom_minimum_size = Vector2(390, 62)
	controls_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	controls_label.add_theme_font_size_override("font_size", 13)
	controls_label.add_theme_color_override("font_color", Color(0.82, 0.89, 0.9))
	settings_stack.add_child(controls_label)

	sensitivity_title_label = Label.new()
	sensitivity_title_label.add_theme_font_size_override("font_size", 12)
	sensitivity_title_label.add_theme_color_override("font_color", Color(0.76, 0.85, 0.87))
	settings_stack.add_child(sensitivity_title_label)
	sensitivity_slider = HSlider.new()
	sensitivity_slider.min_value = 0.0005
	sensitivity_slider.max_value = 0.005
	sensitivity_slider.step = 0.0001
	sensitivity_slider.value = GameState.mouse_sensitivity
	sensitivity_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sensitivity_slider.custom_minimum_size.y = 24
	sensitivity_slider.value_changed.connect(_on_sensitivity_changed)
	settings_stack.add_child(sensitivity_slider)

	volume_title_label = Label.new()
	volume_title_label.add_theme_font_size_override("font_size", 12)
	volume_title_label.add_theme_color_override("font_color", Color(0.76, 0.85, 0.87))
	settings_stack.add_child(volume_title_label)
	volume_slider = HSlider.new()
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.01
	volume_slider.value = GameState.master_volume
	volume_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	volume_slider.custom_minimum_size.y = 24
	volume_slider.value_changed.connect(_on_volume_changed)
	settings_stack.add_child(volume_slider)

	var footer := Label.new()
	add_child(footer)
	footer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	footer.offset_left = 72
	footer.offset_top = -42
	footer.offset_right = 800
	footer.offset_bottom = -12
	footer.text = "SINGLE PLAYER  •  OFFLINE  •  GODOT 4"
	footer.add_theme_font_size_override("font_size", 11)
	footer.add_theme_color_override("font_color", Color(0.55, 0.66, 0.69))

	var version := Label.new()
	add_child(version)
	version.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	version.offset_left = -220
	version.offset_top = -42
	version.offset_right = -72
	version.offset_bottom = -12
	version.text = "VERTICAL SLICE 01"
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	version.add_theme_font_size_override("font_size", 11)
	version.add_theme_color_override("font_color", Color(0.55, 0.66, 0.69))

func _button(parent: Node, key: String, callback: Callable, primary: bool = false) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(340, 48)
	button.text = GameState.get_text(key)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_font_size_override("font_size", 18 if primary else 16)
	button.add_theme_color_override("font_color", Color(0.95, 0.95, 0.92))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.42, 0.18, 0.08, 0.94) if primary else Color(0.055, 0.1, 0.12, 0.92)
	normal.border_color = Color(1.0, 0.48, 0.19, 0.9) if primary else Color(0.28, 0.4, 0.42, 0.8)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(3)
	normal.content_margin_left = 18
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.62, 0.25, 0.09, 1.0) if primary else Color(0.12, 0.19, 0.2, 1.0)
	hover.border_color = Color(1.0, 0.67, 0.36, 1.0)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _refresh_text() -> void:
	if not is_instance_valid(start_button):
		return
	start_button.text = GameState.get_text("start")
	settings_button.text = GameState.get_text("settings")
	language_button.text = GameState.get_text("language")
	quit_button.text = GameState.get_text("quit")
	subtitle_label.text = GameState.get_text("subtitle")
	controls_label.text = GameState.get_text("controls")
	settings_title_label.text = GameState.get_text("settings_title")
	sensitivity_title_label.text = GameState.get_text("mouse_sensitivity")
	volume_title_label.text = GameState.get_text("master_volume")
	var text_alignment := HORIZONTAL_ALIGNMENT_RIGHT if GameState.language == "ar" else HORIZONTAL_ALIGNMENT_LEFT
	start_button.alignment = text_alignment
	settings_button.alignment = text_alignment
	language_button.alignment = text_alignment
	quit_button.alignment = text_alignment

func _start_game() -> void:
	GameState.reset_run()
	AudioManager.play_sfx("ui_confirm", -8.0)
	get_tree().change_scene_to_file("res://scenes/game.tscn")

func _toggle_settings() -> void:
	settings_panel.visible = not settings_panel.visible
	AudioManager.play_sfx("ui_click", -9.0)

func _toggle_language() -> void:
	GameState.toggle_language()
	_refresh_text()
	AudioManager.play_sfx("ui_click", -9.0)

func _quit_game() -> void:
	get_tree().quit()

func _on_sensitivity_changed(value: float) -> void:
	GameState.set_mouse_sensitivity(value)

func _on_volume_changed(value: float) -> void:
	GameState.set_master_volume(value)
