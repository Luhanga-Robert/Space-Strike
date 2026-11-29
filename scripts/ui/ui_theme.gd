class_name UiTheme
extends RefCounted
##the UI theme of game


static func create() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 32
	theme.set_stylebox("normal", "Button", _make_box(Color(0.12, 0.2, 0.36, 0.95), Color(0.35, 0.6, 1.0)))
	theme.set_stylebox("hover", "Button", _make_box(Color(0.18, 0.3, 0.52, 0.95), Color(0.55, 0.8, 1.0)))
	theme.set_stylebox("pressed", "Button", _make_box(Color(0.08, 0.14, 0.26, 0.95), Color(0.55, 0.8, 1.0)))
	theme.set_stylebox("focus", "Button", _make_box(Color(0.0, 0.0, 0.0, 0.0), Color(1.0, 0.85, 0.3)))
	theme.set_stylebox("panel", "PanelContainer", _make_box(Color(0.05, 0.08, 0.16, 0.85), Color(0.25, 0.4, 0.7)))
	return theme


static func _make_box(fill: Color, border: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(3)
	box.set_corner_radius_all(14)
	box.set_content_margin_all(20.0)
	return box
