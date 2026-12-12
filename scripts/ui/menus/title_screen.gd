extends Control
## Titelbild: Logo-Schriftzug, eine Schlange schlängelt sich unter dem Titel, "Taste drücken".

var _time := 0.0
var _hint: Label
var _snake_canvas: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(MenuBackground.new())
	_snake_canvas = Control.new()
	_snake_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_snake_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_snake_canvas.draw.connect(_draw_snake)
	add_child(_snake_canvas)

	var box := UiKit.centered_column(self, 8)
	var title := UiKit.title("Snake Garden", 104)
	title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.35))
	title.add_theme_constant_override("outline_size", 18)
	box.add_child(title)
	var sub := UiKit.label(tr("TITLE_SUBTITLE"), 28, HORIZONTAL_ALIGNMENT_CENTER)
	box.add_child(sub)
	box.add_child(UiKit.spacer(190))
	_hint = UiKit.label(tr("TITLE_PRESS"), 30, HORIZONTAL_ALIGNMENT_CENTER)
	_hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.5))
	_hint.add_theme_constant_override("outline_size", 8)
	box.add_child(_hint)
	AudioManager.play_music()


func _process(delta: float) -> void:
	_time += delta
	_hint.modulate.a = 0.55 + 0.45 * sin(_time * 3.5)
	_snake_canvas.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	var pressed: bool = (event is InputEventKey and event.pressed and not event.is_echo()) \
			or (event is InputEventMouseButton and event.pressed) \
			or (event is InputEventJoypadButton and event.pressed) \
			or (event is InputEventScreenTouch and event.pressed)
	if pressed and _time > 0.3:
		get_viewport().set_input_as_handled()
		AudioManager.play("start")
		SceneRouter.goto(SceneRouter.MAIN_MENU)


## Dekorative Schlange auf einer Sinusbahn (gleiche Optik wie im Spiel).
func _draw_snake() -> void:
	var s := GameSettings.scheme()
	var c := _snake_canvas
	var center := size * Vector2(0.5, 0.62)
	var seg := 18
	var pts: Array[Vector2] = []
	for i in seg:
		var t := _time * 1.6 - i * 0.18
		pts.append(center + Vector2(sin(t * 0.7) * 330.0 + cos(t * 0.31) * 60.0, sin(t * 2.1) * 38.0))
	var width := 34.0
	for i in range(seg - 1, 0, -1):
		var k := float(i) / (seg - 1)
		var col := Color(s["snake"]).lerp(s["snake_tail"], k)
		var w := width * lerpf(1.0, 0.6, k)
		c.draw_line(pts[i], pts[i - 1], col, w, true)
		ItemPainter.circle(c, pts[i], w * 0.5, col)
	var h := pts[0]
	var fwd := (pts[0] - pts[1]).normalized()
	ItemPainter.circle(c, h, width * 0.62, s["snake"])
	for sgn in [-1.0, 1.0]:
		var e: Vector2 = h + fwd * 5.0 + fwd.orthogonal() * 10.0 * sgn
		ItemPainter.circle(c, e, 7.0, s["eye"])
		ItemPainter.circle(c, e + fwd * 3.0, 3.6, s["pupil"])
	var apple_pos := center + Vector2(sin((_time * 1.6 + 0.9) * 0.7) * 330.0 + cos((_time * 1.6 + 0.9) * 0.31) * 60.0, -70.0)
	ItemPainter.draw_item(c, ItemDefs.APPLE, apple_pos, 24.0, _time, s)
