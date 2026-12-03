extends Node

signal stats_updated
signal inventory_updated
signal objective_updated
signal language_updated
signal notification_requested(message: String, duration: float)
signal mission_finished(won: bool, reason: String)

const MAX_HEALTH := 100.0
const MAX_STAMINA := 100.0
const MAX_BATTERY := 100.0

var language: String = "ar"
var mouse_sensitivity: float = 0.0018
var master_volume: float = 0.8

const PREFERENCES_PATH := "user://settings.cfg"
var health: float = MAX_HEALTH
var stamina: float = MAX_STAMINA
var flashlight_battery: float = MAX_BATTERY
var inventory: Dictionary = {
	"fuel": 0,
	"fuse": 0,
	"coil": 0,
	"battery": 1,
	"medkit": 1,
	"scrap": 0
}

var generator_online := false
var relay_repaired := false
var transmission_started := false
var transmission_progress := 0.0
var mission_stage := 0
var run_finished := false
var is_paused := false

const TEXT := {
	"ar": {
		"title": "LAST LIGHT",
		"subtitle": "حين تنطفئ المدينة، ابحث عن آخر إشارة.",
		"tagline": "الضوء الأخير ليس وعدًا بالنجاة.",
		"start": "ابدأ النجاة",
		"settings": "الإعدادات",
		"settings_title": "خيارات التحكم والصوت",
		"mouse_sensitivity": "حساسية الفأرة",
		"master_volume": "مستوى الصوت العام",
		"quit": "خروج",
		"language": "اللغة: العربية",
		"resume": "استئناف",
		"restart": "إعادة المحاولة",
		"main_menu": "القائمة الرئيسية",
		"controls": "WASD للحركة • Shift للركض • Ctrl للانحناء • Space للقفز • E للتفاعل • F للمصباح • زر الفأرة الأيسر للهجوم • Q للعلاج • R للبطارية",
		"health": "الصحة",
		"stamina": "التحمل",
		"battery": "المصباح",
		"inventory": "الموارد",
		"objective": "المهمة الحالية",
		"interact": "E — تفاعل",
		"mission_0": "اجمع الوقود ومكوّنات الإشارة: عبوة وقود، ومصهران، وملف تردد.",
		"mission_1": "أوصل الوقود إلى المولّد وشغّله.",
		"mission_2": "توجّه إلى برج الإرسال وأصلح وحدة التردد.",
		"mission_3": "احمِ المحطة حتى يكتمل إرسال نداء الاستغاثة.",
		"mission_4": "وصلت الإشارة. لقد نجوت هذه الليلة.",
		"need_fuel": "تحتاج إلى عبوة وقود لتشغيل المولّد.",
		"need_generator": "شغّل المولّد أولًا.",
		"mission_parts_missing": "اجمع المصهرين وملف التردد قبل تشغيل المولّد.",
		"generator_on": "المولّد يعمل. عاد التيار إلى خط الإرسال.",
		"relay_locked": "تحتاج وحدة الإرسال إلى مصهرين وملف تردد.",
		"relay_fixed": "تم إصلاح وحدة الإرسال. ابدأ البث.",
		"transmission_started": "بدأ الإرسال. اصمد حتى يكتمل نداء الاستغاثة!",
		"mission_won": "وصلت الإشارة.",
		"mission_lost": "انطفأ الضوء الأخير.",
		"pickup_fuel": "عبوة وقود",
		"pickup_fuse": "مصهر كهربائي",
		"pickup_coil": "ملف تردد",
		"pickup_battery": "بطارية احتياطية",
		"pickup_medkit": "حقيبة إسعاف",
		"generator": "مولّد الديزل",
		"relay": "وحدة الإرسال",
		"pickup": "التقاط",
		"activate": "تشغيل",
		"repair": "إصلاح",
		"transmit": "بدء الإرسال",
		"items_fuel": "وقود",
		"items_fuse": "مصاهر",
		"items_coil": "ملف",
		"items_battery": "بطاريات",
		"items_medkit": "إسعاف",
		"battery_low": "بطارية المصباح منخفضة!",
		"need_battery": "لا توجد بطارية احتياطية.",
		"need_medkit": "لا توجد حقيبة إسعاف.",
		"damage": "أُصبت!",
		"enemy_down": "تم القضاء على المصاب.",
		"language_changed": "تم تغيير اللغة.",
		"signal_progress": "جارٍ إرسال نداء الاستغاثة..."
},
	"en": {
		"title": "LAST LIGHT",
		"subtitle": "When the city goes dark, find the last signal.",
		"tagline": "The last light is not a promise of survival.",
		"start": "BEGIN SURVIVAL",
		"settings": "SETTINGS",
		"settings_title": "CONTROLS & AUDIO",
		"mouse_sensitivity": "MOUSE SENSITIVITY",
		"master_volume": "MASTER VOLUME",
		"quit": "QUIT",
		"language": "LANGUAGE: ENGLISH",
		"resume": "RESUME",
		"restart": "NEW RUN",
		"main_menu": "MAIN MENU",
		"controls": "WASD Move • Shift Sprint • Ctrl Crouch • E Interact • F Flashlight • LMB Strike • Q Medkit • R Battery",
		"health": "HEALTH",
		"stamina": "STAMINA",
		"battery": "FLASHLIGHT",
		"inventory": "RESOURCES",
		"objective": "CURRENT OBJECTIVE",
		"interact": "E — INTERACT",
		"mission_0": "Find the fuel and signal parts: one fuel can, two fuses, and a frequency coil.",
		"mission_1": "Bring the fuel to the generator and start it.",
		"mission_2": "Reach the relay tower and repair the frequency unit.",
		"mission_3": "Hold the station until the distress transmission completes.",
		"mission_4": "The signal is out. You survived this night.",
		"need_fuel": "You need a fuel can to start the generator.",
		"need_generator": "Start the generator first.",
		"mission_parts_missing": "Collect both fuses and the frequency coil before starting the generator.",
		"generator_on": "Generator online. Power is back on the relay line.",
		"relay_locked": "The relay needs two fuses and a frequency coil.",
		"relay_fixed": "Relay repaired. Start the transmission.",
		"transmission_started": "Transmission started. Hold out until the distress call completes!",
		"mission_won": "Signal received.",
		"mission_lost": "The last light has gone out.",
		"pickup_fuel": "Fuel Can",
		"pickup_fuse": "Electrical Fuse",
		"pickup_coil": "Frequency Coil",
		"pickup_battery": "Spare Battery",
		"pickup_medkit": "First Aid Kit",
		"generator": "Diesel Generator",
		"relay": "Relay Console",
		"pickup": "PICK UP",
		"activate": "START",
		"repair": "REPAIR",
		"transmit": "TRANSMIT",
		"items_fuel": "Fuel",
		"items_fuse": "Fuses",
		"items_coil": "Coil",
		"items_battery": "Batteries",
		"items_medkit": "Medkits",
		"battery_low": "Flashlight battery low!",
		"need_battery": "No spare battery left.",
		"need_medkit": "No first aid kit left.",
		"damage": "You've been hit!",
		"enemy_down": "Infected neutralized.",
		"language_changed": "Language changed.",
		"signal_progress": "Transmitting distress call..."
	}
}

func _ready() -> void:
	_load_preferences()
	emit_all()

func reset_run() -> void:
	health = MAX_HEALTH
	stamina = MAX_STAMINA
	flashlight_battery = MAX_BATTERY
	inventory = {"fuel": 0, "fuse": 0, "coil": 0, "battery": 1, "medkit": 1, "scrap": 0}
	generator_online = false
	relay_repaired = false
	transmission_started = false
	transmission_progress = 0.0
	mission_stage = 0
	run_finished = false
	is_paused = false
	emit_all()

func get_text(key: String) -> String:
	var locale: Dictionary = TEXT.get(language, TEXT["ar"])
	return str(locale.get(key, key))

func set_language(value: String) -> void:
	if value != "ar" and value != "en":
		return
	if language == value:
		return
	language = value
	_save_preferences()
	language_updated.emit()
	objective_updated.emit()
	inventory_updated.emit()
	notification_requested.emit(get_text("language_changed"), 1.6)

func toggle_language() -> void:
	set_language("en" if language == "ar" else "ar")

func set_mouse_sensitivity(value: float) -> void:
	mouse_sensitivity = clampf(value, 0.0005, 0.005)
	_save_preferences()

func set_master_volume(value: float) -> void:
	master_volume = clampf(value, 0.0, 1.0)
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus >= 0:
		AudioServer.set_bus_volume_linear(master_bus, master_volume)
	_save_preferences()

func _load_preferences() -> void:
	var config := ConfigFile.new()
	if config.load(PREFERENCES_PATH) == OK:
		var saved_language := str(config.get_value("display", "language", "ar"))
		if saved_language == "ar" or saved_language == "en":
			language = saved_language
		mouse_sensitivity = clampf(float(config.get_value("controls", "mouse_sensitivity", 0.0018)), 0.0005, 0.005)
		master_volume = clampf(float(config.get_value("audio", "master_volume", 0.8)), 0.0, 1.0)
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus >= 0:
		AudioServer.set_bus_volume_linear(master_bus, master_volume)

func _save_preferences() -> void:
	var config := ConfigFile.new()
	config.set_value("display", "language", language)
	config.set_value("controls", "mouse_sensitivity", mouse_sensitivity)
	config.set_value("audio", "master_volume", master_volume)
	var error := config.save(PREFERENCES_PATH)
	if error != OK:
		push_warning("Could not save user preferences: %s" % error_string(error))

func get_objective_text() -> String:
	if run_finished:
		return get_text("mission_4") if health > 0.0 else get_text("mission_lost")
	match mission_stage:
		0: return get_text("mission_0")
		1: return get_text("mission_1")
		2: return get_text("mission_2")
		3: return get_text("mission_3")
		_: return get_text("mission_4")

func get_inventory_line() -> String:
	return "%s %d   %s %d   %s %d\n%s %d   %s %d" % [
		get_text("items_fuel"), int(inventory.get("fuel", 0)),
		get_text("items_fuse"), int(inventory.get("fuse", 0)),
		get_text("items_coil"), int(inventory.get("coil", 0)),
		get_text("items_battery"), int(inventory.get("battery", 0)),
		get_text("items_medkit"), int(inventory.get("medkit", 0))
	]

func add_item(item_id: String, amount: int = 1) -> void:
	inventory[item_id] = int(inventory.get(item_id, 0)) + amount
	inventory_updated.emit()
	stats_updated.emit()
	if mission_stage == 0 and int(inventory.get("fuel", 0)) >= 1 and int(inventory.get("fuse", 0)) >= 2 and int(inventory.get("coil", 0)) >= 1:
		mission_stage = 1
		objective_updated.emit()
		notification_requested.emit(get_objective_text(), 3.0)

func consume_item(item_id: String, amount: int = 1) -> bool:
	var count := int(inventory.get(item_id, 0))
	if count < amount:
		return false
	inventory[item_id] = count - amount
	inventory_updated.emit()
	return true

func apply_damage(amount: float) -> void:
	if run_finished:
		return
	health = maxf(0.0, health - amount)
	stats_updated.emit()
	if health <= 0.0:
		finish_run(false, get_text("mission_lost"))
	else:
		notification_requested.emit(get_text("damage"), 0.9)

func restore_health(amount: float) -> void:
	health = minf(MAX_HEALTH, health + amount)
	stats_updated.emit()

func set_stamina(value: float) -> void:
	var next_value := clampf(value, 0.0, MAX_STAMINA)
	if absf(next_value - stamina) >= 0.1:
		stamina = next_value
		stats_updated.emit()
	else:
		stamina = next_value

func set_flashlight_battery(value: float) -> void:
	var next_value := clampf(value, 0.0, MAX_BATTERY)
	if absf(next_value - flashlight_battery) >= 0.1:
		flashlight_battery = next_value
		stats_updated.emit()
	else:
		flashlight_battery = next_value

func try_start_generator() -> bool:
	if generator_online:
		return true
	if int(inventory.get("fuse", 0)) < 2 or int(inventory.get("coil", 0)) < 1:
		notification_requested.emit(get_text("mission_parts_missing"), 2.5)
		return false
	if not consume_item("fuel", 1):
		notification_requested.emit(get_text("need_fuel"), 2.0)
		return false
	generator_online = true
	mission_stage = 2
	objective_updated.emit()
	notification_requested.emit(get_text("generator_on"), 3.0)
	return true

func try_repair_relay() -> bool:
	if relay_repaired:
		return true
	if not generator_online:
		notification_requested.emit(get_text("need_generator"), 2.0)
		return false
	if int(inventory.get("fuse", 0)) < 2 or int(inventory.get("coil", 0)) < 1:
		notification_requested.emit(get_text("relay_locked"), 2.5)
		return false
	consume_item("fuse", 2)
	consume_item("coil", 1)
	relay_repaired = true
	mission_stage = 3
	objective_updated.emit()
	notification_requested.emit(get_text("relay_fixed"), 3.0)
	return true

func start_transmission() -> bool:
	if not generator_online or not relay_repaired or transmission_started:
		return false
	transmission_started = true
	transmission_progress = 0.0
	notification_requested.emit(get_text("transmission_started"), 4.0)
	objective_updated.emit()
	return true

func advance_transmission(delta: float) -> void:
	if not transmission_started or run_finished:
		return
	transmission_progress = minf(12.0, transmission_progress + delta)
	stats_updated.emit()
	if transmission_progress >= 12.0:
		finish_run(true, get_text("mission_won"))

func finish_run(won: bool, reason: String) -> void:
	if run_finished:
		return
	run_finished = true
	is_paused = true
	mission_finished.emit(won, reason)

func emit_all() -> void:
	stats_updated.emit()
	inventory_updated.emit()
	objective_updated.emit()
	language_updated.emit()
