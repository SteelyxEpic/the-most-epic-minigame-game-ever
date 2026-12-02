extends Node

## Difficulty is a small state machine: exactly one state is active at a time,
## and every change goes through set_difficulty() so listeners get a signal.
enum Difficulty { NORMAL, HARD, HELL }

const SAVE_VERSION := 1
const DIFFICULTY_NAMES := {
	Difficulty.NORMAL: "Normal",
	Difficulty.HARD: "Hard",
	Difficulty.HELL: "Hell",
}

var minigames_done = 0 #track how many minigames done
var lives = 5 #track how many lives left
var lost = false
var minigames_doing = 10
var speed = 1.0
var gamemode = "ori"
var save_location = "user://save.json"
var difficulty: Difficulty = Difficulty.NORMAL: set = set_difficulty
var backgrounds: Dictionary = {"ori": load("res://epicbg3.png") as Texture2D, "stranded": load("res://coolbg4.png") as Texture2D, "refined": load("res://awesomebg2.png") as Texture2D, "hideout": load("res://alienbg2.png") as Texture2D, "infinity": load("res://infbg.png") as Texture2D}
var levels: Dictionary = {"ori": Vector2(1, 4), "stranded": Vector2(5, 10), "refined": Vector2(11, 12), "hideout": Vector2(13, 15)}
var data: Dictionary
var minigamesinfo
var test = false

signal minigame4(number)
signal minigame5(index, state)
signal minigame6(state)
signal skip
signal watch
signal heart
signal difficulty_changed(old_difficulty: Difficulty, new_difficulty: Difficulty)

func _ready() -> void:
	skip.connect(func():
		Transtition.trans("level_scene"))
	data = load_data()
	var file = FileAccess.open("res://minigames.json", FileAccess.READ)
	var json_text = file.get_as_text()
	var json = JSON.new()
	json.parse(json_text)
	minigamesinfo = json.data

func _notification(what: int) -> void:
	# Counters (coins, achievements) only live in memory between saves, so
	# flush them when the window is closed.
	if what == NOTIFICATION_WM_CLOSE_REQUEST and not data.is_empty():
		save()

# ---------------------------------------------------------------- difficulty

func set_difficulty(value: Difficulty) -> void:
	if not Difficulty.values().has(value):
		push_warning("Ignoring invalid difficulty: %s" % str(value))
		return
	if value == difficulty:
		return
	var old := difficulty
	difficulty = value
	difficulty_changed.emit(old, value)

func difficulty_name(value: Difficulty = difficulty) -> String:
	return DIFFICULTY_NAMES.get(value, "Normal")

## Picks a value for the active difficulty, e.g. by_difficulty(1, 1.5, 2).
func by_difficulty(normal, hard, hell):
	match difficulty:
		Difficulty.HARD:
			return hard
		Difficulty.HELL:
			return hell
		_:
			return normal

## Highest difficulty unlocked for a gamemode. mode_number is 1-based, the
## same index used by the "Gamemodes" list. Each unlock adds one entry of the
## mode number to data["Difficulty"] (1 entry = Hard, 2 entries = Hell).
func max_unlocked_difficulty(mode_number: int) -> Difficulty:
	var unlocked: int = clampi(data["Difficulty"].count(mode_number), Difficulty.NORMAL, Difficulty.HELL)
	return unlocked as Difficulty

func unlock_next_difficulty(mode_number: int) -> void:
	if max_unlocked_difficulty(mode_number) >= Difficulty.HELL:
		return
	data["Difficulty"].append(mode_number)
	save()

# ----------------------------------------------------------------- save data

func get_default_data() -> Dictionary:
	# Returns a new dictionary on every call so edits never leak into the defaults.
	return {
		"version": SAVE_VERSION,
		"Gamemodes": [1],
		"Difficulty": [0],
		"coins": 0,
		"powerups": {"skip": 1, "watch": 0, "heart": 0},
		"Settings": {"SFX": 1.0, "Music": 1.0, "Rounds": 10},
		"achieve": {
			"minigames_played": 0,
			"aliens_tapped": 0,
			"planets_collected": 0,
			"asteriods_collided": 0,
			"fuel_refueled": 0,
			"levers_flicked": 0,
			"lights_turned_on": 0,
			"Earths_found": 0,
		},
	}

func override() -> void:
	data = get_default_data()
	save()

func save() -> bool:
	# Write to a temp file first so a crash mid-write can't corrupt the save.
	var temp_path: String = save_location + ".tmp"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_error("Could not write save file %s (error %d)" % [temp_path, FileAccess.get_open_error()])
		return false
	file.store_line(JSON.stringify(data))
	file.close()
	var err := DirAccess.rename_absolute(temp_path, save_location)
	if err != OK:
		push_error("Could not replace save file %s (error %d)" % [save_location, err])
		return false
	return true

func load_data() -> Dictionary:
	if not FileAccess.file_exists(save_location):
		return get_default_data()
	var file := FileAccess.open(save_location, FileAccess.READ)
	if file == null:
		push_error("Could not read save file %s (error %d)" % [save_location, FileAccess.get_open_error()])
		return get_default_data()
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK or not (json.data is Dictionary):
		push_warning("Save file is corrupt, starting fresh. A copy was kept at %s.corrupt" % save_location)
		DirAccess.copy_absolute(save_location, save_location + ".corrupt")
		return get_default_data()
	return _merge_with_defaults(get_default_data(), json.data)

## Fills in anything missing from older saves and fixes types. JSON turns every
## number into a float, so values whose default is an int are converted back.
## Keys that aren't in the defaults are kept as they are.
func _merge_with_defaults(defaults: Dictionary, loaded: Dictionary) -> Dictionary:
	var result := {}
	for key in defaults:
		var default_value = defaults[key]
		if not loaded.has(key):
			result[key] = default_value
			continue
		var value = loaded[key]
		if default_value is Dictionary:
			result[key] = _merge_with_defaults(default_value, value) if value is Dictionary else default_value
		elif default_value is Array:
			var cleaned := _clean_int_array(value) if value is Array else []
			result[key] = cleaned if not cleaned.is_empty() else default_value
		elif typeof(default_value) == TYPE_INT:
			result[key] = int(value) if _is_number(value) else default_value
		elif typeof(default_value) == TYPE_FLOAT:
			result[key] = float(value) if _is_number(value) else default_value
		else:
			result[key] = value
	for key in loaded:
		if not result.has(key):
			result[key] = loaded[key]
	if result.has("version"):
		result["version"] = SAVE_VERSION
	return result

func _is_number(value) -> bool:
	return typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT

func _clean_int_array(values: Array) -> Array:
	var cleaned := []
	for value in values:
		if _is_number(value):
			cleaned.append(int(value))
	return cleaned

func new(type, index):
	if type == 0:
		if data["Gamemodes"].find(index) == -1:
			data["Gamemodes"].append(index)
			Acheivements.alerts.append("New Gamemode " + backgrounds.keys()[index - 1] + " Unlocked!")
	save()
