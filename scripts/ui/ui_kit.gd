class_name UiKit
extends RefCounted
## UI-Bausteine und globales Theme (abhängig vom Farbschema).


static func build_theme(s: Dictionary) -> Theme:
	var t := Theme.new()
	var font := FontVariation.new()
	font.base_font = ThemeDB.fallback_font
	font.variation_embolden = 0.6
	t.default_font = font
	t.default_font_size = 24

	var btn: Color = s["ui_button"]
	var normal := _box(btn, 14, btn.darkened(0.25))
	var hover := _box(s["ui_button_hover"], 14, btn.darkened(0.25))
	var pressed := _box(s["ui_accent"], 14, Color(s["ui_accent"]).darkened(0.3))
	var disabled := _box(btn.darkened(0.3), 14, btn.darkened(0.45))
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.set_corner_radius_all(16)
	focus.set_border_width_all(4)
	focus.border_color = s["ui_accent"]
	focus.expand_margin_left = 3
	focus.expand_margin_right = 3
	focus.expand_margin_top = 3
	focus.expand_margin_bottom = 3
	for type in ["Button", "OptionButton", "CheckButton"]:
		t.set_stylebox("normal", type, normal)
		t.set_stylebox("hover", type, hover)
		t.set_stylebox("pressed", type, pressed)
		t.set_stylebox("hover_pressed", type, pressed)
		t.set_stylebox("disabled", type, disabled)
		t.set_stylebox("focus", type, focus)
		var text_col: Color = s["ui_button_text"]
		t.set_color("font_color", type, text_col)
		t.set_color("font_hover_color", type, text_col)
		t.set_color("font_focus_color", type, text_col)
		t.set_color("font_pressed_color", type, Color("1d1d1d") if Color(s["ui_accent"]).get_luminance() > 0.5 else Color.WHITE)
		t.set_color("font_hover_pressed_color", type, Color("1d1d1d") if Color(s["ui_accent"]).get_luminance() > 0.5 else Color.WHITE)
		t.set_color("font_disabled_color", type, text_col.darkened(0.4))

	var panel := _box(s["ui_panel"], 22, Color(0, 0, 0, 0))
	panel.set_content_margin_all(22)
	t.set_stylebox("panel", "PanelContainer", panel)
	var popup := _box(Color(s["ui_panel"]).darkened(0.2), 10, Color(0, 0, 0, 0))
	popup.bg_color.a = 0.97
	t.set_stylebox("panel", "PopupMenu", popup)
	t.set_color("font_color", "PopupMenu", s["ui_text"])
	t.set_color("font_hover_color", "PopupMenu", s["ui_accent"])
	t.set_stylebox("hover", "PopupMenu", _box(Color(1, 1, 1, 0.12), 6, Color(0, 0, 0, 0)))

	t.set_color("font_color", "Label", s["ui_text"])
	t.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.35))
	t.set_constant("shadow_offset_x", "Label", 2)
	t.set_constant("shadow_offset_y", "Label", 2)
	t.set_color("font_color", "CheckBox", s["ui_text"])
	t.set_color("font_hover_color", "CheckBox", s["ui_accent"])

	var track := _box(Color(0, 0, 0, 0.3), 6, Color(0, 0, 0, 0))
	track.content_margin_top = 6
	track.content_margin_bottom = 6
	t.set_stylebox("slider", "HSlider", track)
	var fill := _box(s["ui_accent"], 6, Color(0, 0, 0, 0))
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	return t


static func _box(bg: Color, radius: int, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 10
	sb.content_margin_bottom = 12
	if border.a > 0.0:
		sb.border_width_bottom = 5
		sb.border_color = border
	return sb


static func button(text: String, on_pressed: Callable, min_width: float = 320.0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_width, 56)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func() -> void: AudioManager.play("click"))
	if on_pressed.is_valid():
		b.pressed.connect(on_pressed)
	return b


static func toggle(text: String, pressed: bool, on_toggled: Callable, min_width: float = 0.0) -> Button:
	var b := Button.new()
	b.text = text
	b.toggle_mode = true
	b.button_pressed = pressed
	b.custom_minimum_size = Vector2(min_width, 44)
	b.toggled.connect(func(_on: bool) -> void: AudioManager.play("click"))
	b.toggled.connect(on_toggled)
	return b


static func label(text: String, size: int = 24, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.horizontal_alignment = align
	return l


static func title(text: String, size: int = 56) -> Label:
	var l := label(text, size, HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_constant_override("shadow_offset_x", 3)
	l.add_theme_constant_override("shadow_offset_y", 4)
	return l


## Vollflächiger CenterContainer mit VBox darin.
static func centered_column(parent: Node, separation: int = 16) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", separation)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(box)
	return box


static func panel(parent: Node) -> PanelContainer:
	var p := PanelContainer.new()
	parent.add_child(p)
	return p


static func spacer(height: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, height)
	return c


static func hbox(separation: int = 12) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", separation)
	return h
