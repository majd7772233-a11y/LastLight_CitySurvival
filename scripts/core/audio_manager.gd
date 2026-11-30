extends Node

var _ambient: AudioStreamPlayer
var _players: Array[AudioStreamPlayer] = []
var _cache: Dictionary = {}

const AUDIO_ROOT := "res://assets/audio/"

func _ready() -> void:
	_ambient = AudioStreamPlayer.new()
	_ambient.name = "AmbientPlayer"
	_ambient.bus = "Master"
	add_child(_ambient)
	_ambient.volume_db = -13.0
	_start_ambient()

	for index in range(8):
		var player := AudioStreamPlayer.new()
		player.name = "SFX_%02d" % index
		player.bus = "Master"
		add_child(player)
		_players.append(player)

func _start_ambient() -> void:
	var path := AUDIO_ROOT + "ambient_city.wav"
	if ResourceLoader.exists(path):
		var stream := load(path)
		if stream is AudioStreamWAV:
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		_ambient.stream = stream
		_ambient.play()

func play_sfx(sound_name: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	var path := AUDIO_ROOT + sound_name + ".wav"
	if not _cache.has(path):
		if not ResourceLoader.exists(path):
			return
		_cache[path] = load(path)
	var player: AudioStreamPlayer
	for candidate in _players:
		if not candidate.playing:
			player = candidate
			break
	if player == null:
		player = _players[0]
	player.stream = _cache[path]
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.play()

func play_ambient() -> void:
	if _ambient.stream != null and not _ambient.playing:
		_ambient.play()

func stop_ambient() -> void:
	_ambient.stop()

func set_master_volume(linear: float) -> void:
	var bus := AudioServer.get_bus_index("Master")
	if bus >= 0:
		AudioServer.set_bus_volume_linear(bus, clampf(linear, 0.0, 1.0))
