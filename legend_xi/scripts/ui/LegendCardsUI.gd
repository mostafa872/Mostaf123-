extends Control
## LEGEND XI Cards Collection: Common, Rare, Epic, Legendary, Icon cards + Legend Pack opening.

var grid: GridContainer
var filter_rarity: String = "ALL"
var coins_lbl: Label
var reveal_lbl: Label

func _ready() -> void:
	ThemeFactory.add_bg_rect(self)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 32)
	margin.add_theme_constant_override("margin_right", 32)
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

	header.add_child(ThemeFactory.make_label(LocalizationManager.tr_key("menu_legend_cards"), 28, ThemeFactory.GOLD_LIGHT))

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(sp)

	coins_lbl = ThemeFactory.make_label("", 18, ThemeFactory.GOLD)
	header.add_child(coins_lbl)

	var b_pack := ThemeFactory.make_button("%s (300)" % LocalizationManager.tr_key("btn_open_pack"), Vector2(220, 40), true)
	b_pack.pressed.connect(_open_pack)
	header.add_child(b_pack)

	# Filter chips
	var filters := HBoxContainer.new()
	filters.add_theme_constant_override("separation", 8)
	root_v.add_child(filters)
	for r in ["ALL", "Common", "Rare", "Epic", "Legendary", "Icon"]:
		var rname: String = str(r)
		var b := ThemeFactory.make_button(r.to_upper(), Vector2(110, 34))
		b.pressed.connect(func():
			filter_rarity = rname
			_refresh_cards()
		)
		filters.add_child(b)

	reveal_lbl = ThemeFactory.make_label("", 17, ThemeFactory.GOLD_LIGHT)
	filters.add_child(reveal_lbl)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_v.add_child(scroll)

	grid = GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 18)
	scroll.add_child(grid)

	_refresh_cards()

func _refresh_cards() -> void:
	coins_lbl.text = "%s: %d" % [LocalizationManager.tr_key("lbl_coins"), SaveManager.get_coins()]
	for c in grid.get_children():
		c.queue_free()
	var owned: Array = SaveManager.data.get("owned_cards", [])
	for card in GameData.legend_cards:
		if filter_rarity != "ALL" and card["rarity"] != filter_rarity:
			continue
		var is_owned := owned.has(card["id"])
		grid.add_child(_build_card_widget(card, is_owned))

func _build_card_widget(card: Dictionary, is_owned: bool) -> Control:
	var rcol := ThemeFactory.rarity_color(str(card["rarity"]))
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(240, 290)
	var bg := Color(0.06, 0.12, 0.09, 0.98) if is_owned else Color(0.05, 0.05, 0.05, 0.72)
	p.add_theme_stylebox_override("panel", ThemeFactory.style_box(bg, rcol if is_owned else Color(0.28, 0.28, 0.28), 3, 14, 14))

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)

	# Top OVR + Position + Rarity
	var top := HBoxContainer.new()
	v.add_child(top)
	top.add_child(ThemeFactory.make_label("%d" % int(card["ovr"]), 34, rcol if is_owned else Color.GRAY))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	top.add_child(ThemeFactory.make_label("%s\n%s" % [str(card["pos"]), str(card["rarity"]).to_upper()], 13, rcol))

	# Portrait crest badge
	var badge := ColorRect.new()
	badge.color = rcol.darkened(0.65)
	badge.custom_minimum_size = Vector2(0, 74)
	v.add_child(badge)
	var b_lbl := ThemeFactory.make_label(str(card["nation"]) if is_owned else "LOCKED", 20, Color.WHITE, true)
	b_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	b_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.add_child(b_lbl)

	# Player Name
	v.add_child(ThemeFactory.make_label(str(card["name"]), 17, ThemeFactory.TEXT_WHITE, true))

	# 6 stats grid
	var sg := GridContainer.new()
	sg.columns = 2
	sg.add_theme_constant_override("h_separation", 20)
	v.add_child(sg)
	for st in [["PAC", "pac"], ["DRI", "dri"], ["SHO", "sho"], ["DEF", "def"], ["PAS", "pas"], ["PHY", "phy"]]:
		sg.add_child(ThemeFactory.make_label("%s  %d" % [st[0], int(card[st[1]])], 14, ThemeFactory.GOLD_LIGHT if is_owned else Color.GRAY))

	return p

func _open_pack() -> void:
	var card := GameData.open_legend_pack(300)
	if card.is_empty():
		reveal_lbl.text = "Need 300 coins!"
		return
	reveal_lbl.text = "PACKED: %s (%d %s)!" % [str(card["name"]), int(card["ovr"]), str(card["rarity"])]
	AudioManager.play_sfx("goal_cheer")
	_refresh_cards()
