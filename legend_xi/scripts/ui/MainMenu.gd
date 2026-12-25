extends Node3D
## Main Menu with cinematic live 3D stadium orbit backdrop and full LEGEND XI navigation.

var orbit_cam: Camera3D
var orbit_angle: float = 0.0
var ui_layer: CanvasLayer
var coins_lbl: Label
var lang_btn: Button

func _ready() -> void:
	var stadium := StadiumBuilder.new()
	add_child(stadium)
	stadium.build_stadium(0)

	# Decorative center ball under the floodlights
	var ball := BallController.new()
	ball.freeze = true
	add_child(ball)
	ball.global_position = Vector3(0, 0.35, 0)

	orbit_cam = Camera3D.new()
	orbit_cam.fov = 50.0
	add_child(orbit_cam)
	orbit_cam.current = true

	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	_build_ui()
	LocalizationManager.language_changed.connect(func(_l): _rebuild_ui())

func _process(delta: float) -> void:
	orbit_angle += delta * 0.11
	var r := 44.0
	orbit_cam.global_position = Vector3(cos(orbit_angle) * r, 15.0 + sin(orbit_angle * 0.7) * 3.0, sin(orbit_angle) * r)
	orbit_cam.look_at(Vector3(0, 1.5, 0), Vector3.UP)

func _rebuild_ui() -> void:
	for c in ui_layer.get_children():
		c.queue_free()
	_build_ui()

func _build_ui() -> void:
	# Dark vignette overlay for crisp menu readability
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.04, 0.03, 0.62)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(dim)

	# Top bar: coins & quick AR/EN toggle
	var top_bar := HBoxContainer.new()
	top_bar.anchor_right = 1.0
	top_bar.offset_left = 28
	top_bar.offset_right = -28
	top_bar.offset_top = 20
	top_bar.add_theme_constant_override("separation", 16)
	ui_layer.add_child(top_bar)

	coins_lbl = ThemeFactory.make_label("%s: %d" % [LocalizationManager.tr_key("lbl_coins"), SaveManager.get_coins()], 18, ThemeFactory.GOLD_LIGHT)
	top_bar.add_child(coins_lbl)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(spacer)

	lang_btn = ThemeFactory.make_button("AR / EN", Vector2(110, 38))
	lang_btn.pressed.connect(func():
		LocalizationManager.set_language("ar" if LocalizationManager.current_lang == "en" else "en")
	)
	top_bar.add_child(lang_btn)

	# Main centered-left luxury column
	var main_h := HBoxContainer.new()
	main_h.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_h.offset_left = 64
	main_h.offset_right = -64
	main_h.offset_top = 74
	main_h.offset_bottom = -40
	main_h.add_theme_constant_override("separation", 40)
	ui_layer.add_child(main_h)

	var menu_panel := ThemeFactory.make_panel(ThemeFactory.GOLD, 26)
	menu_panel.custom_minimum_size = Vector2(360, 0)
	menu_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	main_h.add_child(menu_panel)

	var menu_v := VBoxContainer.new()
	menu_v.add_theme_constant_override("separation", 12)
	menu_panel.add_child(menu_v)

	# Logo
	if ResourceLoader.exists("res://assets/branding/legend_xi_logo.png"):
		var logo := TextureRect.new()
		logo.texture = load("res://assets/branding/legend_xi_logo.png")
		logo.expand_mode = TextureRect.EXPAND_FIT_HEIGHT_PROPORTIONAL
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo.custom_minimum_size = Vector2(96, 96)
		menu_v.add_child(logo)

	menu_v.add_child(ThemeFactory.make_label(LocalizationManager.tr_key("game_title"), 34, ThemeFactory.GOLD_LIGHT, true))
	menu_v.add_child(ThemeFactory.make_label(LocalizationManager.tr_key("game_tagline"), 14, ThemeFactory.TEXT_MUTED, true))

	var b_play := ThemeFactory.make_button(LocalizationManager.tr_key("menu_play"), Vector2(300, 48), true)
	b_play.pressed.connect(func(): SceneRouter.start_match(SceneRouter.next_match_config))
	menu_v.add_child(b_play)

	var b_quick := ThemeFactory.make_button(LocalizationManager.tr_key("menu_quick_match"), Vector2(300, 42))
	b_quick.pressed.connect(func(): SceneRouter.go_quick_match())
	menu_v.add_child(b_quick)

	var b_tourn := ThemeFactory.make_button(LocalizationManager.tr_key("menu_tournament"), Vector2(300, 42))
	b_tourn.pressed.connect(func(): SceneRouter.go_tournament())
	menu_v.add_child(b_tourn)

	var b_team := ThemeFactory.make_button(LocalizationManager.tr_key("menu_team_management"), Vector2(300, 42))
	b_team.pressed.connect(func(): SceneRouter.go_team_management())
	menu_v.add_child(b_team)

	var b_cards := ThemeFactory.make_button(LocalizationManager.tr_key("menu_legend_cards"), Vector2(300, 42))
	b_cards.pressed.connect(func(): SceneRouter.go_legend_cards())
	menu_v.add_child(b_cards)

	var b_set := ThemeFactory.make_button(LocalizationManager.tr_key("menu_settings"), Vector2(300, 42))
	b_set.pressed.connect(func(): SceneRouter.go_settings())
	menu_v.add_child(b_set)

	var b_exit := ThemeFactory.make_button(LocalizationManager.tr_key("menu_exit"), Vector2(300, 42))
	b_exit.pressed.connect(func(): get_tree().quit())
	menu_v.add_child(b_exit)
