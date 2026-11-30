extends Area3D

@export var action_id: String = "pickup"
@export var item_id: String = ""
@export var amount: int = 1
@export var title_key: String = ""

var _used := false

func get_prompt() -> String:
	if _used:
		return ""
	var title := GameState.get_text(title_key) if title_key != "" else action_id
	var verb_key := action_id
	if action_id == "repair" and GameState.relay_repaired:
		verb_key = "transmit"
	var verb := GameState.get_text(verb_key)
	return "%s - %s" % [verb, title]

func interact(_player: Node) -> void:
	if _used:
		return
	match action_id:
		"pickup":
			if item_id == "":
				return
			GameState.add_item(item_id, amount)
			_used = true
			AudioManager.play_sfx("pickup", -7.0, randf_range(0.96, 1.04))
			GameState.notification_requested.emit(GameState.get_text(title_key), 1.8)
			queue_free()
		"activate":
			if GameState.try_start_generator():
				_used = true
				AudioManager.play_sfx("generator_start", -3.0)
				_set_emissive_children(Color(0.95, 0.45, 0.12), 1.8)
		"repair":
			if not GameState.relay_repaired:
				if GameState.try_repair_relay():
					AudioManager.play_sfx("relay_repair", -4.0)
					_set_emissive_children(Color(0.25, 0.85, 0.9), 2.5)
			elif GameState.start_transmission():
				_used = true
				AudioManager.play_sfx("transmission", -5.0)
				_set_emissive_children(Color(0.25, 0.9, 0.95), 2.7)

func _set_emissive_children(color: Color, energy: float) -> void:
	for child in find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := child as MeshInstance3D
		var material := StandardMaterial3D.new()
		material.albedo_color = color.darkened(0.45)
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = energy
		mesh_instance.material_override = material
