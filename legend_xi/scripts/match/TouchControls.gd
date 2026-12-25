class_name TouchControls
extends CanvasLayer
## eFootball-style mobile touch controls for Android: virtual analog joystick on the left,
## and crisp semi-transparent action buttons (PASS, THROUGH, SHOOT, SPRINT, TACKLE, SWITCH) on the right.

signal pass_pressed
signal through_pressed
signal shoot_pressed
signal shoot_released
signal tackle_pressed
signal switch_pressed

var move_vector: Vector2 = Vector2.ZERO
var sprint_held: bool = false
var shoot_held: bool = false

var joy_touch_id: int = -1
var joy_center: Vector2 = Vector2(145, 560)
var joy_radius: float = 68.0
var joy_knob_offset: Vector2 = Vector2.ZERO
var joy_draw: Control

func _ready() -> void:
	layer = 12
	var is_mobile := OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")
	# Keep visible on Android/iOS, or when touch screen is active; can also be toggled via HUD.
	visible = is_mobile or DisplayServer.is_touchscreen_available()
	_build_controls()

func _build_controls() -> void:
	# Virtual Joystick area (left bottom)
	joy_draw = JoystickOverlay.new(self)
	joy_draw.set_anchors_preset(Control.PRESET_FULL_RECT)
	joy_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(joy_draw)

	# Action buttons cluster (right bottom) — inspired by modern mobile football sims
	var anchor := Control.new()
	anchor.anchor_left = 1.0
	anchor.anchor_right = 1.0
	anchor.anchor_top = 1.0
	anchor.anchor_bottom = 1.0
	anchor.offset_left = -330
	anchor.offset_top = -270
	anchor.offset_right = -16
	anchor.offset_bottom = -16
	add_child(anchor)

	var b_shoot := _round_btn("SHOOT", Color(0.86, 0.22, 0.20, 0.78), Vector2(96, 96), Vector2(204, 88))
	b_shoot.button_down.connect(func():
		shoot_held = true
		shoot_pressed.emit()
	)
	b_shoot.button_up.connect(func():
		shoot_held = false
		shoot_released.emit()
	)
	anchor.add_child(b_shoot)

	var b_pass := _round_btn("PASS", Color(0.08, 0.54, 0.34, 0.78), Vector2(82, 82), Vector2(110, 152))
	b_pass.pressed.connect(func(): pass_pressed.emit())
	anchor.add_child(b_pass)

	var b_through := _round_btn("THROUGH", Color(0.16, 0.44, 0.76, 0.76), Vector2(74, 74), Vector2(108, 62))
	b_through.pressed.connect(func(): through_pressed.emit())
	anchor.add_child(b_through)

	var b_sprint := _round_btn("DASH", Color(0.84, 0.69, 0.22, 0.78), Vector2(78, 78), Vector2(218, 186))
	b_sprint.button_down.connect(func(): sprint_held = true)
	b_sprint.button_up.connect(func(): sprint_held = false)
	anchor.add_child(b_sprint)

	var b_tackle := _round_btn("TACKLE", Color(0.68, 0.24, 0.58, 0.75), Vector2(70, 70), Vector2(22, 162))
	b_tackle.pressed.connect(func(): tackle_pressed.emit())
	anchor.add_child(b_tackle)

	var b_switch := _round_btn("SWITCH", Color(0.14, 0.20, 0.18, 0.78), Vector2(68, 68), Vector2(22, 74))
	b_switch.pressed.connect(func(): switch_pressed.emit())
	anchor.add_child(b_switch)

func _round_btn(label: String, bg: Color, sz: Vector2, pos: Vector2) -> Button:
	var b := Button.new()
	b.text = label
	b.custom_minimum_size = sz
	b.size = sz
	b.position = pos
	b.add_theme_font_size_override("font_size", 12)
	b.add_theme_color_override("font_color", Color.WHITE)
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = Color(0.96, 0.86, 0.42, 0.85)
	st.set_border_width_all(2)
	st.set_corner_radius_all(int(sz.x * 0.5))
	b.add_theme_stylebox_override("normal", st)
	var st_h := st.duplicate()
	st_h.bg_color = bg.lightened(0.18)
	b.add_theme_stylebox_override("pressed", st_h)
	b.add_theme_stylebox_override("hover", st_h)
	return b

func _input(event: InputEvent) -> void:
	if not visible:
		return
	var vp_size := get_viewport().get_visible_rect().size
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x < vp_size.x * 0.46 and joy_touch_id == -1:
			joy_touch_id = event.index
			joy_center = event.position
			joy_knob_offset = Vector2.ZERO
			move_vector = Vector2.ZERO
			if joy_draw:
				joy_draw.queue_redraw()
		elif not event.pressed and event.index == joy_touch_id:
			joy_touch_id = -1
			joy_knob_offset = Vector2.ZERO
			move_vector = Vector2.ZERO
			if joy_draw:
				joy_draw.queue_redraw()
	elif event is InputEventScreenDrag and event.index == joy_touch_id:
		var delta: Vector2 = event.position - joy_center
		if delta.length() > joy_radius:
			delta = delta.normalized() * joy_radius
		joy_knob_offset = delta
		move_vector = delta / joy_radius
		if joy_draw:
			joy_draw.queue_redraw()

class JoystickOverlay extends Control:
	var owner_tc: TouchControls
	func _init(p_tc: TouchControls) -> void:
		owner_tc = p_tc
	func _draw() -> void:
		var vp := get_viewport_rect().size
		var c := owner_tc.joy_center if owner_tc.joy_touch_id != -1 else Vector2(140, vp.y - 140)
		var r := owner_tc.joy_radius
		draw_circle(c, r, Color(0.04, 0.14, 0.10, 0.42))
		draw_arc(c, r, 0, TAU, 36, Color(0.92, 0.78, 0.30, 0.78), 3.0)
		var knob := c + owner_tc.joy_knob_offset
		draw_circle(knob, 26.0, Color(0.92, 0.78, 0.30, 0.72))
		draw_arc(knob, 26.0, 0, TAU, 24, Color(1, 1, 1, 0.8), 2.0)
