extends Control
## Tournament system: Local League, Knockout Cup, Legends World Cup, standings table, fixtures, and trophy room.

var content_box: VBoxContainer
var team_opt: OptionButton
var type_opt: OptionButton

func _ready() -> void:
	ThemeFactory.add_bg_rect(self)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 36)
	margin.add_theme_constant_override("margin_right", 36)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 14)
	margin.add_child(root_v)

	# Header bar
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	root_v.add_child(header)

	var b_back := ThemeFactory.make_button(LocalizationManager.tr_key("btn_back"), Vector2(130, 40))
	b_back.pressed.connect(func(): SceneRouter.go_main_menu())
	header.add_child(b_back)

	header.add_child(ThemeFactory.make_label(LocalizationManager.tr_key("menu_tournament"), 28, ThemeFactory.GOLD_LIGHT))

	content_box = VBoxContainer.new()
	content_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_box.add_theme_constant_override("separation", 14)
	root_v.add_child(content_box)

	_refresh_view()

func _refresh_view() -> void:
	for c in content_box.get_children():
		c.queue_free()
	var tdata: Dictionary = SaveManager.data.get("active_tournament", {})
	if tdata.is_empty():
		_show_create_panel()
	else:
		_show_active_tournament(tdata)

func _show_create_panel() -> void:
	var panel := ThemeFactory.make_panel(ThemeFactory.GOLD, 24)
	content_box.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)

	v.add_child(ThemeFactory.make_label(LocalizationManager.tr_key("btn_new_tournament"), 22, ThemeFactory.GOLD))

	type_opt = OptionButton.new()
	type_opt.add_item(LocalizationManager.tr_key("tourn_league"), 0)
	type_opt.add_item(LocalizationManager.tr_key("tourn_cup"), 1)
	type_opt.add_item(LocalizationManager.tr_key("tourn_world"), 2)
	v.add_child(type_opt)

	team_opt = OptionButton.new()
	for i in range(GameData.teams.size()):
		team_opt.add_item(GameData.get_team_display_name(GameData.teams[i]), i)
	team_opt.select(0)
	v.add_child(team_opt)

	var b_start := ThemeFactory.make_button(LocalizationManager.tr_key("btn_new_tournament"), Vector2(260, 46), true)
	b_start.pressed.connect(_create_tournament)
	v.add_child(b_start)

	_append_trophy_room(content_box)

func _create_tournament() -> void:
	var user_team_id: String = GameData.teams[team_opt.selected]["id"]
	var ttype := type_opt.selected
	var tname_key := "tourn_league" if ttype == 0 else ("tourn_cup" if ttype == 1 else "tourn_world")
	var ids: Array = []
	for t in GameData.teams:
		ids.append(t["id"])
	var fixtures: Array = []
	# Round-robin subset (or knockout pairing)
	if ttype == 0:
		for i in range(ids.size()):
			for j in range(i + 1, ids.size()):
				fixtures.append({"home": ids[i], "away": ids[j], "played": false, "home_score": 0, "away_score": 0})
	else:
		for i in range(0, ids.size(), 2):
			fixtures.append({"home": ids[i], "away": ids[i + 1], "played": false, "home_score": 0, "away_score": 0})

	SaveManager.data["active_tournament"] = {
		"name_key": tname_key,
		"type": ttype,
		"user_team": user_team_id,
		"team_ids": ids,
		"fixtures": fixtures,
		"finished": false
	}
	SaveManager.save_game()
	_refresh_view()

func _show_active_tournament(tdata: Dictionary) -> void:
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	content_box.add_child(top)
	top.add_child(ThemeFactory.make_label(LocalizationManager.tr_key(str(tdata["name_key"])), 22, ThemeFactory.GOLD))

	var b_sim := ThemeFactory.make_button(LocalizationManager.tr_key("btn_simulate_round"), Vector2(180, 38))
	b_sim.pressed.connect(_simulate_ai_matches)
	top.add_child(b_sim)

	var b_reset := ThemeFactory.make_button(LocalizationManager.tr_key("btn_reset"), Vector2(130, 38))
	b_reset.pressed.connect(func():
		SaveManager.data["active_tournament"] = {}
		SaveManager.save_game()
		_refresh_view()
	)
	top.add_child(b_reset)

	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 20)
	content_box.add_child(cols)

	# Standings Panel
	var st_panel := ThemeFactory.make_panel(ThemeFactory.GOLD, 16)
	st_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(st_panel)
	var st_v := VBoxContainer.new()
	st_panel.add_child(st_v)
	st_v.add_child(ThemeFactory.make_label(LocalizationManager.tr_key("lbl_standings"), 18, ThemeFactory.GOLD_LIGHT))

	var table := _compute_standings(tdata)
	for row in table:
		var line := "%-18s  P:%d  W:%d  D:%d  L:%d  PTS:%d" % [row["name"], row["p"], row["w"], row["d"], row["l"], row["pts"]]
		var col := ThemeFactory.GOLD_LIGHT if row["id"] == tdata["user_team"] else ThemeFactory.TEXT_WHITE
		st_v.add_child(ThemeFactory.make_label(line, 14, col))

	# Fixtures Panel
	var fx_panel := ThemeFactory.make_panel(ThemeFactory.GOLD, 16)
	fx_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(fx_panel)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	fx_panel.add_child(scroll)
	var fx_v := VBoxContainer.new()
	fx_v.add_theme_constant_override("separation", 8)
	scroll.add_child(fx_v)
	fx_v.add_child(ThemeFactory.make_label(LocalizationManager.tr_key("lbl_fixtures"), 18, ThemeFactory.GOLD_LIGHT))

	var fixtures: Array = tdata.get("fixtures", [])
	for i in range(fixtures.size()):
		var f: Dictionary = fixtures[i]
		var h_name := GameData.get_team_display_name(GameData.get_team(f["home"]))
		var a_name := GameData.get_team_display_name(GameData.get_team(f["away"]))
		var row_h := HBoxContainer.new()
		fx_v.add_child(row_h)
		var txt := "%s vs %s" % [h_name, a_name]
		if f["played"]:
			txt = "%s %d - %d %s" % [h_name, int(f["home_score"]), int(f["away_score"]), a_name]
		row_h.add_child(ThemeFactory.make_label(txt, 14, ThemeFactory.TEXT_WHITE))
		if not f["played"] and (f["home"] == tdata["user_team"] or f["away"] == tdata["user_team"]):
			var idx := i
			var b_play := ThemeFactory.make_button(LocalizationManager.tr_key("btn_play_match"), Vector2(130, 32), true)
			b_play.pressed.connect(func():
				SceneRouter.start_match({
					"home_team_id": f["home"],
					"away_team_id": f["away"],
					"difficulty": 1,
					"duration_sec": 180,
					"camera_mode": int(SaveManager.get_setting("camera_mode", 0)),
					"time_of_day": 0,
					"tournament_match": true,
					"tournament_fixture_index": idx
				})
			)
			row_h.add_child(b_play)

	_append_trophy_room(content_box)

func _compute_standings(tdata: Dictionary) -> Array:
	var map := {}
	for tid in tdata.get("team_ids", []):
		var t := GameData.get_team(tid)
		map[tid] = {"id": tid, "name": GameData.get_team_display_name(t), "p": 0, "w": 0, "d": 0, "l": 0, "pts": 0}
	for f in tdata.get("fixtures", []):
		if not f["played"]:
			continue
		var hs := int(f["home_score"])
		var as_ := int(f["away_score"])
		var h: Dictionary = map[f["home"]]
		var a: Dictionary = map[f["away"]]
		h["p"] += 1
		a["p"] += 1
		if hs > as_:
			h["w"] += 1; h["pts"] += 3; a["l"] += 1
		elif hs < as_:
			a["w"] += 1; a["pts"] += 3; h["l"] += 1
		else:
			h["d"] += 1; a["d"] += 1; h["pts"] += 1; a["pts"] += 1
	var arr: Array = map.values()
	arr.sort_custom(func(x, y): return int(x["pts"]) > int(y["pts"]))
	return arr

func _simulate_ai_matches() -> void:
	var tdata: Dictionary = SaveManager.data.get("active_tournament", {})
	var fixtures: Array = tdata.get("fixtures", [])
	var user_id: String = str(tdata.get("user_team", ""))
	var all_done := true
	for f in fixtures:
		if f["played"]:
			continue
		if f["home"] == user_id or f["away"] == user_id:
			all_done = false
			continue
		f["played"] = true
		f["home_score"] = randi_range(0, 4)
		f["away_score"] = randi_range(0, 4)
	if all_done and not bool(tdata.get("finished", false)):
		var table := _compute_standings(tdata)
		if table.size() > 0:
			var winner: Dictionary = table[0]
			tdata["finished"] = true
			SaveManager.add_trophy({"name": LocalizationManager.tr_key(str(tdata["name_key"])), "winner": winner["name"], "date": Time.get_date_string_from_system()})
			if winner["id"] == user_id:
				SaveManager.add_coins(600)
	tdata["fixtures"] = fixtures
	SaveManager.data["active_tournament"] = tdata
	SaveManager.save_game()
	_refresh_view()

func _append_trophy_room(parent: VBoxContainer) -> void:
	var trophies: Array = SaveManager.data.get("trophies", [])
	var panel := ThemeFactory.make_panel(ThemeFactory.GOLD, 12)
	parent.add_child(panel)
	var v := VBoxContainer.new()
	panel.add_child(v)
	v.add_child(ThemeFactory.make_label("%s (%d)" % [LocalizationManager.tr_key("lbl_trophies"), trophies.size()], 16, ThemeFactory.GOLD))
	for tr_item in trophies:
		v.add_child(ThemeFactory.make_label("🏆 %s — %s (%s)" % [tr_item.get("name", ""), tr_item.get("winner", ""), tr_item.get("date", "")], 13, ThemeFactory.TEXT_WHITE))
