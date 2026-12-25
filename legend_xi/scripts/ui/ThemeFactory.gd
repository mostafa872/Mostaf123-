class_name ThemeFactory
extends RefCounted
## Unified dark-green, gold, and obsidian visual identity helpers for LEGEND XI UI.

const BG_OBSIDIAN := Color(0.039, 0.051, 0.047, 1.0)
const PANEL_DARK := Color(0.045, 0.095, 0.075, 0.94)
const GREEN_PRIMARY := Color(0.043, 0.18, 0.133, 1.0)
const GREEN_HOVER := Color(0.08, 0.30, 0.21, 1.0)
const GOLD := Color(0.831, 0.686, 0.216, 1.0)
const GOLD_LIGHT := Color(0.95, 0.84, 0.42, 1.0)
const TEXT_WHITE := Color(0.96, 0.96, 0.94, 1.0)
const TEXT_MUTED := Color(0.76, 0.82, 0.78, 1.0)

static func style_box(bg: Color, border: Color, border_w: int = 2, radius: int = 10, pad: int = 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(pad)
	return s

static func make_button(text: String, min_size: Vector2 = Vector2(220, 46), accent: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	var bg := Color(0.70, 0.54, 0.12) if accent else GREEN_PRIMARY
	var hbg := Color(0.86, 0.69, 0.20) if accent else GREEN_HOVER
	var fg := Color(0.06, 0.06, 0.06) if accent else TEXT_WHITE
	b.add_theme_stylebox_override("normal", style_box(bg, GOLD, 2, 8, 10))
	b.add_theme_stylebox_override("hover", style_box(hbg, GOLD_LIGHT, 2, 8, 10))
	b.add_theme_stylebox_override("pressed", style_box(hbg.darkened(0.15), GOLD_LIGHT, 2, 8, 10))
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_font_size_override("font_size", 17)
	b.pressed.connect(func(): AudioManager.play_sfx("ui_click"))
	return b

static func make_label(text: String, size: int = 18, color: Color = TEXT_WHITE, center: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if center:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

static func make_panel(border_color: Color = GOLD, pad: int = 18) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", style_box(PANEL_DARK, border_color, 2, 12, pad))
	return p

static func add_bg_rect(parent: Node) -> ColorRect:
	var bg := ColorRect.new()
	bg.color = BG_OBSIDIAN
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(bg)
	return bg

static func rarity_color(rarity: String) -> Color:
	match rarity:
		"Icon": return Color(0.96, 0.88, 0.52)
		"Legendary": return Color(0.90, 0.64, 0.14)
		"Epic": return Color(0.64, 0.28, 0.88)
		"Rare": return Color(0.20, 0.62, 0.92)
		_: return Color(0.56, 0.62, 0.58)
