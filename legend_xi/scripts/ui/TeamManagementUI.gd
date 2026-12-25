extends Control
## Team Management: choose team, switch formation, upgrade players with coins, and create custom players.

var team_opt: OptionButton
var form_opt: OptionButton
var squad_list: VBoxContainer
var coins_lbl: Label
var status_lbl: Label

var name_input: LineEdit
var num_input: SpinBox
var pos_opt: OptionButton
var ovr_input: SpinBox
var slot_input: SpinBox

func _ready() -> void:
	ThemeFactory.add_bg_rect(self)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 34)
	margin.add_theme_constant_override("margin_right", 34)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	add_child(margin)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 12)
	margin.add_child(root_v)

	# Header
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	root_v.add_child(header)

	var b_back := ThemeFactory.make_button(LocalizationManager.tr_key("btn_back"), Vector2(120, 40))
	b_back.pressed.connect(func(): SceneRouter.go_main_menu())
	header.add_child(b_back)

	header.add_child(ThemeFactory.make_label(LocalizationManager.tr_key("menu_team_management"), 26, ThemeFactory.GOLD_LIGHT))

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(sp)

	coins_lbl = ThemeFactory.make_label("", 18, ThemeFactory.GOLD)
	header.add_child(coins_lbl)

	# Selector bar
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 14)
	root_v.add_child(bar)

	team_opt = OptionButton.new()
	team_opt.custom_minimum_size = Vector2(260, 38)
	for i in range(GameData.teams.size()):
		team_opt.add_item(GameData.get_team_display_name(GameData.teams[i]), i)
	team_opt.item_selected.connect(func(_i): _refresh_squad())
	bar.add_child(team_opt)

	bar.add_child(ThemeFactory.make_label(LocalizationManager.tr_key("lbl_formation"), 16, ThemeFactory.GOLD))
	form_opt = OptionButton.new()
	form_opt.custom_minimum_size = Vector2(150, 38)
	for f in ["4-3-3", "4-4-2", "4-2-3-1", "3-5-2"]:
		form_opt.add_item(f)
	form_opt.item_selected.connect(_on_formation_selected)
	bar.add_child(form_opt)

	status_lbl = ThemeFactory.make_label("", 15, ThemeFactory.GOLD_LIGHT)
	bar.add_child(status_lbl)

	# Main split: Squad list + Create Player form
	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 18)
	root_v.add_child(cols)

	var sq_panel := ThemeFactory.make_panel(ThemeFactory.GOLD, 14)
	sq_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(sq_panel)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sq_panel.add_child(scroll)
	squad_list = VBoxContainer.new()
	squad_list.add_theme_constant_override("separation", 8)
	scroll.add_child(squad_list)

	# Create Player card
	var cr_panel := ThemeFactory.make_panel(ThemeFactory.GOLD, 18)
	cr_panel.custom_minimum_size = Vector2(320, 0)
	cols.add_child(cr_panel)
	var cr_v := VBoxContainer.new()
	cr_v.add_theme_constant_override("separation", 10)
	cr_panel.add_child(cr_v)

	cr_v.add_child(ThemeFactory.make_label(LocalizationManager.tr_key("btn_create_player"), 20, ThemeFactory.GOLD_LIGHT))

	cr_v.add_child(ThemeFactory.make_label(LocalizationManager.tr_key("lbl_name"), 14, ThemeFactory.TEXT_MUTED))
	name_input = LineEdit.new()
	name_input.placeholder_text = "Legend Name"
	cr_v.add_child(name_input)

	cr_v.add_child(ThemeFactory.make_label(LocalizationManager.tr_key("lbl_number"), 14, ThemeFactory.TEXT_MUTED))
	num_input = SpinBox.new()
	num_input.min_value = 1; num_input.max_value = 99; num_input.value = 99
	cr_v.add_child(num_input)

	cr_v.add_child(ThemeFactory.make_label(LocalizationManager.tr_key("lbl_position"), 14, ThemeFactory.TEXT_MUTED))
	pos_opt = OptionButton.new()
	for pos in ["ST", "LW", "RW", "CAM", "CM", "CDM", "LB", "CB", "RB", "GK"]:
		pos_opt.add_item(pos)
	cr_v.add_child(pos_opt)

	cr_v.add_child(ThemeFactory.make_label(LocalizationManager.tr_key("lbl_overall"), 14, ThemeFactory.TEXT_MUTED))
	ovr_input = SpinBox.new()
	ovr_input.min_value = 65; ovr_input.max_value = 95; ovr_input.value = 86
	cr_v.add_child(ovr_input)

	cr_v.add_child(ThemeFactory.make_label("SLOT (1-11)", 14, ThemeFactory.TEXT_MUTED))
	slot_input = SpinBox.new()
	slot_input.min_value = 1; slot_input.max_value = 11; slot_input.value = 10
	cr_v.add_child(slot_input)

	var b_create := ThemeFactory.make_button(LocalizationManager.tr_key("btn_create_player"), Vector2(260, 44), true)
	b_create.pressed.connect(_on_create_player)
	cr_v.add_child(b_create)

	_refresh_squad()

func _refresh_squad() -> void:
	coins_lbl.text = "%s: %d" % [LocalizationManager.tr_key("lbl_coins"), SaveManager.get_coins()]
	var team: Dictionary = GameData.teams[team_opt.selected]
	for i in range(form_opt.item_count):
		if form_opt.get_item_text(i) == str(team.get("formation", "4-3-3")):
			form_opt.select(i)
	for c in squad_list.get_children():
		c.queue_free()
	for p in team.get("players", []):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		squad_list.add_child(row)
		var info := "#%02d  %-16s  [%s]  OVR:%d  PAC:%d SHO:%d PAS:%d DRI:%d DEF:%d PHY:%d" % [
			int(p["number"]), str(p["name"]), str(p["pos"]), int(p["ovr"]),
			int(p["pac"]), int(p["sho"]), int(p["pas"]), int(p["dri"]), int(p["def"]), int(p["phy"])
		]
		var lbl := ThemeFactory.make_label(info, 13, ThemeFactory.TEXT_WHITE)
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)

		var pid := str(p["id"])
		var b_up := ThemeFactory.make_button("%s (200)" % LocalizationManager.tr_key("btn_upgrade"), Vector2(140, 30))
		b_up.pressed.connect(func():
			if GameData.upgrade_player(pid, 200):
				status_lbl.text = LocalizationManager.tr_key("lbl_saved")
			else:
				status_lbl.text = "Need 200 coins / Max 99"
			_refresh_squad()
		)
		row.add_child(b_up)

func _on_formation_selected(idx: int) -> void:
	var team: Dictionary = GameData.teams[team_opt.selected]
	GameData.set_team_formation(team["id"], form_opt.get_item_text(idx))
	status_lbl.text = LocalizationManager.tr_key("lbl_saved")

func _on_create_player() -> void:
	var team: Dictionary = GameData.teams[team_opt.selected]
	GameData.add_custom_player(
		team["id"],
		int(slot_input.value) - 1,
		name_input.text,
		int(num_input.value),
		pos_opt.get_item_text(pos_opt.selected),
		int(ovr_input.value)
	)
	name_input.text = ""
	status_lbl.text = LocalizationManager.tr_key("lbl_saved")
	_refresh_squad()
