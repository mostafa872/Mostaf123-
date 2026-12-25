class_name MatchHUD
extends CanvasLayer
## Broadcast-style HUD: scoreboard, timer, shot power & stamina bar, minimap radar,
## goal/event banner, pause overlay, and full-time match stats + reward screen.

signal resume_pressed
signal restart_pressed
signal rematch_pressed
signal main_menu_pressed
signal switch_camera_pressed

var score_label: Label
var timer_label: Label
var home_tag_label: Label
var away_tag_label: Label
var banner_label: Label
var power_bar: ProgressBar
var stamina_bar: ProgressBar
var camera_label: Label
var hint_label: Label

var pause_panel: PanelContainer
var end_panel: PanelContainer
var end_title: Label
var end_score: Label
var end_stats: Label
var end_reward: Label

var radar_control: Control
var radar_ball: Vector2 = Vector2.ZERO
var radar_players: Array = []

const DARK_GREEN := Color(0.04, 0.16, 0.12, 0.92)
const OBSIDIAN := Color(0.04, 0.05, 0.05, 0.92)
const GOLD := Color(0.84, 0.69, 0.22)
const GOLD_LIGHT := Color(0.96, 0.85, 0.42)

func build_hud(home_short: String, away_short: String, home_color: Color, away_color: Color) -> void:
	# Top-left broadcast scoreboard
	var sb_panel := PanelContainer.new()
	sb_panel.position = Vector2(24, 18)
	sb_panel.add_theme_stylebox_override("panel", _box_style(OBSIDIAN, GOLD, 2, 10))
	add_child(sb_panel)

	var sb_h := HBoxContainer.new()
	sb_h.add_theme_constant_override("separation", 12)
	sb_panel.add_child(sb_h)

	var home_chip := ColorRect.new()
	home_chip.color = home_color
	home_chip.custom_minimum_size = Vector2(8, 34)
	sb_h.add_child(home_chip)

	home_tag_label = _lbl(home_short, 20, Color.WHITE)
	sb_h.add_child(home_tag_label)

	score_label = _lbl("0 - 0", 26, GOLD_LIGHT)
	sb_h.add_child(score_label)

	away_tag_label = _lbl(away_short, 20, Color.WHITE)
	sb_h.add_child(away_tag_label)

	var away_chip := ColorRect.new()
	away_chip.color = away_color
	away_chip.custom_minimum_size = Vector2(8, 34)
	sb_h.add_child(away_chip)

	timer_label = _lbl("00:00", 19, GOLD)
	sb_h.add_child(timer_label)

	# Top-right camera badge & quick button
	var cam_box := HBoxContainer.new()
	cam_box.anchor_left = 1.0
	cam_box.anchor_right = 1.0
	cam_box.offset_left = -220
	cam_box.offset_right = -24
	cam_box.offset_top = 18
	cam_box.add_theme_constant_override("separation", 8)
	add_child(cam_box)

	var cam_btn := Button.new()
	cam_btn.text = LocalizationManager.tr_key("btn_switch_camera")
	cam_btn.add_theme_stylebox_override("normal", _box_style(DARK_GREEN, GOLD, 1, 6))
	cam_btn.pressed.connect(func(): switch_camera_pressed.emit())
	cam_box.add_child(cam_btn)

	camera_label = _lbl(LocalizationManager.tr_key("cam_broadcast"), 14, GOLD_LIGHT)
	cam_box.add_child(camera_label)

	# Center event banner (GOAL!, HALF TIME, etc.)
	banner_label = _lbl("", 54, GOLD_LIGHT)
	banner_label.anchor_left = 0.0
	banner_label.anchor_right = 1.0
	banner_label.anchor_top = 0.28
	banner_label.anchor_bottom = 0.42
	banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	banner_label.add_theme_constant_override("shadow_offset_x", 3)
	banner_label.add_theme_constant_override("shadow_offset_y", 3)
	banner_label.visible = false
	add_child(banner_label)

	# Bottom-left stamina & shot power bars
	var bar_box := VBoxContainer.new()
	bar_box.anchor_top = 1.0
	bar_box.anchor_bottom = 1.0
	bar_box.offset_left = 24
	bar_box.offset_top = -98
	bar_box.offset_right = 240
	bar_box.offset_bottom = -42
	add_child(bar_box)

	stamina_bar = ProgressBar.new()
	stamina_bar.max_value = 100
	stamina_bar.value = 100
	stamina_bar.show_percentage = false
	stamina_bar.custom_minimum_size = Vector2(200, 12)
	bar_box.add_child(stamina_bar)

	power_bar = ProgressBar.new()
	power_bar.max_value = 100
	power_bar.value = 0
	power_bar.show_percentage = false
	power_bar.custom_minimum_size = Vector2(200, 14)
	bar_box.add_child(power_bar)

	# Bottom-center radar minimap
	radar_control = RadarView.new(self)
	radar_control.anchor_left = 0.5
	radar_control.anchor_right = 0.5
	radar_control.anchor_top = 1.0
	radar_control.anchor_bottom = 1.0
	radar_control.offset_left = -105
	radar_control.offset_right = 105
	radar_control.offset_top = -132
	radar_control.offset_bottom = -20
	add_child(radar_control)

	# Bottom controls hint
	hint_label = _lbl(LocalizationManager.tr_key("hud_hint"), 12, Color(0.92, 0.92, 0.88, 0.78))
	hint_label.anchor_left = 0.0
	hint_label.anchor_right = 1.0
	hint_label.anchor_top = 1.0
	hint_label.anchor_bottom = 1.0
	hint_label.offset_top = -22
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(hint_label)

	_build_pause_panel()
	_build_end_panel()

func _build_pause_panel() -> void:
	pause_panel = PanelContainer.new()
	pause_panel.anchor_left = 0.5
	pause_panel.anchor_right = 0.5
	pause_panel.anchor_top = 0.5
	pause_panel.anchor_bottom = 0.5
	pause_panel.offset_left = -180
	pause_panel.offset_right = 180
	pause_panel.offset_top = -140
	pause_panel.offset_bottom = 140
	pause_panel.add_theme_stylebox_override("panel", _box_style(OBSIDIAN, GOLD, 2, 16))
	pause_panel.visible = false
	pause_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(pause_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	pause_panel.add_child(v)

	var title := _lbl(LocalizationManager.tr_key("lbl_paused"), 28, GOLD_LIGHT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)

	var b_res := _btn(LocalizationManager.tr_key("btn_resume"))
	b_res.pressed.connect(func(): resume_pressed.emit())
	v.add_child(b_res)

	var b_rst := _btn(LocalizationManager.tr_key("btn_restart"))
	b_rst.pressed.connect(func(): restart_pressed.emit())
	v.add_child(b_rst)

	var b_mm := _btn(LocalizationManager.tr_key("btn_main_menu"))
	b_mm.pressed.connect(func(): main_menu_pressed.emit())
	v.add_child(b_mm)

func _build_end_panel() -> void:
	end_panel = PanelContainer.new()
	end_panel.anchor_left = 0.5
	end_panel.anchor_right = 0.5
	end_panel.anchor_top = 0.5
	end_panel.anchor_bottom = 0.5
	end_panel.offset_left = -240
	end_panel.offset_right = 240
	end_panel.offset_top = -200
	end_panel.offset_bottom = 200
	end_panel.add_theme_stylebox_override("panel", _box_style(OBSIDIAN, GOLD, 3, 18))
	end_panel.visible = false
	end_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(end_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	end_panel.add_child(v)

	end_title = _lbl("VICTORY", 32, GOLD_LIGHT)
	end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(end_title)

	end_score = _lbl("0 - 0", 42, Color.WHITE)
	end_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(end_score)

	end_stats = _lbl("", 15, Color(0.88, 0.92, 0.88))
	end_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(end_stats)

	end_reward = _lbl("", 18, GOLD)
	end_reward.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(end_reward)

	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 12)
	v.add_child(h)

	var b_rm := _btn(LocalizationManager.tr_key("btn_rematch"))
	b_rm.pressed.connect(func(): rematch_pressed.emit())
	h.add_child(b_rm)

	var b_mm := _btn(LocalizationManager.tr_key("btn_main_menu"))
	b_mm.pressed.connect(func(): main_menu_pressed.emit())
	h.add_child(b_mm)

func update_score_and_time(home_score: int, away_score: int, match_minute: int) -> void:
	score_label.text = "%d - %d" % [home_score, away_score]
	timer_label.text = "%02d'" % match_minute

func update_bars(stamina_val: float, shot_charge: float) -> void:
	stamina_bar.value = stamina_val
	power_bar.value = shot_charge * 100.0

func update_camera_name(key: String) -> void:
	camera_label.text = LocalizationManager.tr_key(key)

func update_radar(ball_pos: Vector3, players_info: Array) -> void:
	radar_ball = Vector2(ball_pos.x, ball_pos.z)
	radar_players = players_info
	if radar_control:
		radar_control.queue_redraw()

func show_banner(text: String, duration: float = 2.0) -> void:
	banner_label.text = text
	banner_label.visible = true
	var tw := create_tween()
	banner_label.scale = Vector2(0.85, 0.85)
	tw.tween_property(banner_label, "scale", Vector2.ONE, 0.18)
	tw.tween_interval(duration)
	tw.tween_callback(func(): banner_label.visible = false)

func set_paused_visible(show: bool) -> void:
	pause_panel.visible = show

func show_fulltime(title_text: String, score_text: String, stats_text: String, reward_text: String) -> void:
	end_title.text = title_text
	end_score.text = score_text
	end_stats.text = stats_text
	end_reward.text = reward_text
	end_panel.visible = true

func _lbl(txt: String, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l

func _btn(txt: String) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(180, 42)
	b.add_theme_stylebox_override("normal", _box_style(DARK_GREEN, GOLD, 2, 8))
	b.add_theme_stylebox_override("hover", _box_style(Color(0.08, 0.28, 0.20), GOLD_LIGHT, 2, 8))
	b.add_theme_color_override("font_color", Color.WHITE)
	return b

func _box_style(bg: Color, border: Color, bw: int, pad: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(8)
	s.set_content_margin_all(pad)
	return s

class RadarView extends Control:
	var hud: MatchHUD
	func _init(p_hud: MatchHUD) -> void:
		hud = p_hud
	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Color(0.03, 0.14, 0.09, 0.85), true)
		draw_rect(r, Color(0.84, 0.69, 0.22, 0.9), false, 2.0)
		draw_line(Vector2(size.x * 0.5, 0), Vector2(size.x * 0.5, size.y), Color(1, 1, 1, 0.35), 1.0)
		for p in hud.radar_players:
			var nx := clampf((p["x"] + 52.5) / 105.0, 0.0, 1.0)
			var nz := clampf((p["z"] + 34.0) / 68.0, 0.0, 1.0)
			var pt := Vector2(nx * size.x, nz * size.y)
			draw_circle(pt, 4.2 if p["human"] else 3.2, p["color"])
			if p["human"]:
				draw_arc(pt, 6.0, 0, TAU, 12, Color(0.96, 0.85, 0.35), 1.5)
		var bx := clampf((hud.radar_ball.x + 52.5) / 105.0, 0.0, 1.0)
		var bz := clampf((hud.radar_ball.y + 34.0) / 68.0, 0.0, 1.0)
		draw_circle(Vector2(bx * size.x, bz * size.y), 3.0, Color.WHITE)
