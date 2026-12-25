extends Node
## Local offline JSON save manager for LEGEND XI.
## Stores settings, custom teams/formations, player upgrades, legend cards, tournaments, and match history.

const SAVE_PATH := "user://legend_xi_save.json"

signal save_updated

var data: Dictionary = {}

func _ready() -> void:
	load_game()
	apply_settings()

func _default_data() -> Dictionary:
	return {
		"version": "1.0.0",
		"coins": 1200,
		"settings": {
			"language": "en",
			"master_volume": 0.85,
			"crowd_volume": 0.70,
			"sfx_volume": 0.85,
			"fullscreen": false,
			"quality": 2, # 0=Low, 1=Medium, 2=High
			"camera_mode": 0,
			"key_bindings": {}
		},
		"team_formations": {},
		"player_upgrades": {},
		"custom_players": [],
		"owned_cards": [
			"card_icon_tariq",
			"card_leg_marcus",
			"card_epic_karem",
			"card_rare_diego",
			"card_com_youssef",
			"card_com_liam"
		],
		"match_history": [],
		"trophies": [],
		"active_tournament": {}
	}

func load_game() -> void:
	data = _default_data()
	if not FileAccess.file_exists(SAVE_PATH):
		save_game()
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("SaveManager: Could not open save file for reading.")
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		_merge_dict(data, parsed)
	else:
		push_warning("SaveManager: Corrupt save file detected, using defaults.")

func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("SaveManager: Could not open save file for writing.")
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	save_updated.emit()

func _merge_dict(target: Dictionary, source: Dictionary) -> void:
	for k in source.keys():
		if target.has(k) and typeof(target[k]) == TYPE_DICTIONARY and typeof(source[k]) == TYPE_DICTIONARY:
			_merge_dict(target[k], source[k])
		else:
			target[k] = source[k]

func get_setting(key: String, default_value = null):
	var s: Dictionary = data.get("settings", {})
	return s.get(key, default_value)

func set_setting(key: String, value) -> void:
	if not data.has("settings"):
		data["settings"] = {}
	data["settings"][key] = value
	save_game()

func add_coins(amount: int) -> void:
	data["coins"] = max(0, int(data.get("coins", 0)) + amount)
	save_game()

func get_coins() -> int:
	return int(data.get("coins", 0))

func record_match(result: Dictionary) -> void:
	var history: Array = data.get("match_history", [])
	history.push_front(result)
	if history.size() > 50:
		history.resize(50)
	data["match_history"] = history
	save_game()

func add_trophy(trophy: Dictionary) -> void:
	var trophies: Array = data.get("trophies", [])
	trophies.push_front(trophy)
	data["trophies"] = trophies
	save_game()

func apply_settings() -> void:
	var fullscreen := bool(get_setting("fullscreen", false))
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	var quality := int(get_setting("quality", 2))
	var vp := get_viewport()
	if vp:
		match quality:
			0:
				vp.msaa_3d = Viewport.MSAA_DISABLED
				vp.scaling_3d_scale = 0.75
			1:
				vp.msaa_3d = Viewport.MSAA_2X
				vp.scaling_3d_scale = 0.90
			_:
				vp.msaa_3d = Viewport.MSAA_4X
				vp.scaling_3d_scale = 1.0
	_apply_saved_keybindings()

func save_keybinding(action_name: String, keycode: int) -> void:
	var kb: Dictionary = data["settings"].get("key_bindings", {})
	kb[action_name] = keycode
	data["settings"]["key_bindings"] = kb
	_apply_single_keybinding(action_name, keycode)
	save_game()

func _apply_saved_keybindings() -> void:
	var kb: Dictionary = get_setting("key_bindings", {})
	for action_name in kb.keys():
		_apply_single_keybinding(str(action_name), int(kb[action_name]))

func _apply_single_keybinding(action_name: String, keycode: int) -> void:
	if not InputMap.has_action(action_name):
		return
	var events := InputMap.action_get_events(action_name)
	for ev in events:
		if ev is InputEventKey:
			InputMap.action_erase_event(action_name, ev)
	var new_ev := InputEventKey.new()
	new_ev.physical_keycode = keycode as Key
	InputMap.action_add_event(action_name, new_ev)
