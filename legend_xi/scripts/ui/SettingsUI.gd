extends Control
## Settings screen: AR/EN language, Audio volumes, Graphics quality, Fullscreen, Camera, and Key Rebinding.

var rebinding_action: String = ""
var bind_buttons: Dictionary = {}
var status_lbl: Label

func _ready() -> void:
	ThemeFactory.add_bg_rect(self)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := ThemeFactory.make_panel(ThemeFactory.GOLD, 28)
	panel.custom_minimum_size = Vector2(760, 560)
	center.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	panel.add_child(v)

	v.add_child(ThemeFactory.make_label(LocalizationManager.tr_key("menu_settings"), 28, ThemeFactory.GOLD_LIGHT, true))

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 10)
	v.add_child(grid)

	# Language
	var lang_opt := OptionButton.new()
	lang_opt.add_item("English", 0)
	lang_opt.add_item("العربية", 1)
	lang_opt.select(1 if LocalizationManager.current_lang == "ar" else 0)
	lang_opt.item_selected.connect(func(idx):
		LocalizationManager.set_language("ar" if idx == 1 else "en")
		SceneRouter.go_settings()
	)
	_row(grid, "lbl_language", lang_opt)

	# Audio sliders
	_row(grid, "lbl_master_vol", _slider("master_volume"))
	_row(grid, "lbl_crowd_vol", _slider("crowd_volume"))
	_row(grid, "lbl_sfx_vol", _slider("sfx_volume"))

	# Fullscreen
	var fs_chk := CheckButton.new()
	fs_chk.button_pressed = bool(SaveManager.get_setting("fullscreen", false))
	fs_chk.toggled.connect(func(on):
		SaveManager.set_setting("fullscreen", on)
		SaveManager.apply_settings()
	)
	_row(grid, "lbl_fullscreen", fs_chk)

	# Quality
	var q_opt := OptionButton.new()
	q_opt.add_item("LOW", 0)
	q_opt.add_item("MEDIUM", 1)
	q_opt.add_item("HIGH", 2)
	q_opt.select(int(SaveManager.get_setting("quality", 2)))
	q_opt.item_selected.connect(func(idx):
		SaveManager.set_setting("quality", idx)
		SaveManager.apply_settings()
	)
	_row(grid, "lbl_quality", q_opt)

	# Controls rebinding
	v.add_child(ThemeFactory.make_label(LocalizationManager.tr_key("lbl_controls"), 16, ThemeFactory.GOLD))
	var kgrid := GridContainer.new()
	kgrid.columns = 2
	kgrid.add_theme_constant_override("h_separation", 18)
	kgrid.add_theme_constant_override("v_separation", 6)
	v.add_child(kgrid)

	for act in ["pass_ball", "shoot", "through_ball", "tackle", "sprint", "switch_player", "switch_camera"]:
		kgrid.add_child(ThemeFactory.make_label(act.to_upper().replace("_", " "), 14, ThemeFactory.TEXT_WHITE))
		var b := ThemeFactory.make_button(_current_key_label(act), Vector2(180, 32))
		var act_name: String = str(act)
		b.pressed.connect(func():
			rebinding_action = act_name
			b.text = LocalizationManager.tr_key("lbl_press_key")
		)
		bind_buttons[act] = b
		kgrid.add_child(b)

	status_lbl = ThemeFactory.make_label("", 14, ThemeFactory.GOLD_LIGHT, true)
	v.add_child(status_lbl)

	var b_back := ThemeFactory.make_button(LocalizationManager.tr_key("btn_back"), Vector2(200, 44))
	b_back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b_back.pressed.connect(func(): SceneRouter.go_main_menu())
	v.add_child(b_back)

func _input(event: InputEvent) -> void:
	if rebinding_action == "":
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kc: int = int(event.physical_keycode if event.physical_keycode != 0 else event.keycode)
		SaveManager.save_keybinding(rebinding_action, kc)
		if bind_buttons.has(rebinding_action):
			bind_buttons[rebinding_action].text = OS.get_keycode_string(kc as Key)
		status_lbl.text = LocalizationManager.tr_key("lbl_saved")
		rebinding_action = ""
		get_viewport().set_input_as_handled()

func _row(grid: GridContainer, key: String, ctrl: Control) -> void:
	var l := ThemeFactory.make_label(LocalizationManager.tr_key(key), 16, ThemeFactory.GOLD)
	l.custom_minimum_size = Vector2(220, 32)
	ctrl.custom_minimum_size = Vector2(300, 30)
	grid.add_child(l)
	grid.add_child(ctrl)

func _slider(setting_key: String) -> HSlider:
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = float(SaveManager.get_setting(setting_key, 0.85))
	s.value_changed.connect(func(val):
		SaveManager.set_setting(setting_key, val)
		AudioManager.update_volumes()
	)
	return s

func _current_key_label(action_name: String) -> String:
	for ev in InputMap.action_get_events(action_name):
		if ev is InputEventKey:
			var kc: int = int(ev.physical_keycode if ev.physical_keycode != 0 else ev.keycode)
			return OS.get_keycode_string(kc as Key)
	return "UNBOUND"
