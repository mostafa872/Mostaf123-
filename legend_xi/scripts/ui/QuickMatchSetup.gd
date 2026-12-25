extends Control
## Quick Match setup screen: home/away teams, difficulty, duration, camera, and stadium time of day.

var home_opt: OptionButton
var away_opt: OptionButton
var diff_opt: OptionButton
var dur_opt: OptionButton
var cam_opt: OptionButton
var time_opt: OptionButton

func _ready() -> void:
	ThemeFactory.add_bg_rect(self)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := ThemeFactory.make_panel(ThemeFactory.GOLD, 30)
	panel.custom_minimum_size = Vector2(680, 480)
	center.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	panel.add_child(v)

	v.add_child(ThemeFactory.make_label(LocalizationManager.tr_key("menu_quick_match"), 30, ThemeFactory.GOLD_LIGHT, true))

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 14)
	v.add_child(grid)

	home_opt = OptionButton.new()
	away_opt = OptionButton.new()
	for i in range(GameData.teams.size()):
		var t: Dictionary = GameData.teams[i]
		var txt := "%s (%d)" % [GameData.get_team_display_name(t), GameData.get_team_overall(t)]
		home_opt.add_item(txt, i)
		away_opt.add_item(txt, i)
	home_opt.select(0)
	away_opt.select(1)

	diff_opt = OptionButton.new()
	diff_opt.add_item(LocalizationManager.tr_key("diff_amateur"), 0)
	diff_opt.add_item(LocalizationManager.tr_key("diff_pro"), 1)
	diff_opt.add_item(LocalizationManager.tr_key("diff_legend"), 2)
	diff_opt.select(1)

	dur_opt = OptionButton.new()
	dur_opt.add_item("2 MIN", 120)
	dur_opt.add_item("3 MIN", 180)
	dur_opt.add_item("5 MIN", 300)
	dur_opt.select(1)

	cam_opt = OptionButton.new()
	cam_opt.add_item(LocalizationManager.tr_key("cam_broadcast"), 0)
	cam_opt.add_item(LocalizationManager.tr_key("cam_tele"), 1)
	cam_opt.add_item(LocalizationManager.tr_key("cam_pro"), 2)
	cam_opt.add_item(LocalizationManager.tr_key("cam_tactical"), 3)
	cam_opt.select(int(SaveManager.get_setting("camera_mode", 0)))

	time_opt = OptionButton.new()
	time_opt.add_item(LocalizationManager.tr_key("time_night"), 0)
	time_opt.add_item(LocalizationManager.tr_key("time_sunset"), 1)
	time_opt.add_item(LocalizationManager.tr_key("time_day"), 2)
	time_opt.select(0)

	_add_row(grid, "lbl_home_team", home_opt)
	_add_row(grid, "lbl_away_team", away_opt)
	_add_row(grid, "lbl_difficulty", diff_opt)
	_add_row(grid, "lbl_duration", dur_opt)
	_add_row(grid, "lbl_camera", cam_opt)
	_add_row(grid, "lbl_time_of_day", time_opt)

	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 18)
	v.add_child(h)

	var b_back := ThemeFactory.make_button(LocalizationManager.tr_key("btn_back"), Vector2(180, 46))
	b_back.pressed.connect(func(): SceneRouter.go_main_menu())
	h.add_child(b_back)

	var b_go := ThemeFactory.make_button(LocalizationManager.tr_key("btn_kickoff"), Vector2(260, 46), true)
	b_go.pressed.connect(_start_match)
	h.add_child(b_go)

func _add_row(grid: GridContainer, label_key: String, ctrl: Control) -> void:
	var l := ThemeFactory.make_label(LocalizationManager.tr_key(label_key), 17, ThemeFactory.GOLD)
	l.custom_minimum_size = Vector2(210, 36)
	ctrl.custom_minimum_size = Vector2(360, 38)
	grid.add_child(l)
	grid.add_child(ctrl)

func _start_match() -> void:
	var home_t: Dictionary = GameData.teams[home_opt.selected]
	var away_t: Dictionary = GameData.teams[away_opt.selected]
	SceneRouter.start_match({
		"home_team_id": home_t["id"],
		"away_team_id": away_t["id"],
		"difficulty": diff_opt.selected,
		"duration_sec": dur_opt.get_selected_id(),
		"camera_mode": cam_opt.selected,
		"time_of_day": time_opt.selected,
		"tournament_match": false,
		"tournament_fixture_index": -1
	})
