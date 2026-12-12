class_name DPad
extends Control
## On-Screen-Steuerkreuz für Touch (Android, Tablets im Browser).
## Ein einziges Control: Die Richtung ergibt sich aus der Position relativ zur Mitte,
## Ziehen über das Kreuz wechselt die Richtung ohne neues Antippen.

const SIZE := 240.0
const DEAD_ZONE := 0.18

var _active := Vector2i.ZERO
var _pressed := false


func _init() -> void:
	custom_minimum_size = Vector2(SIZE, SIZE)
	size = Vector2(SIZE, SIZE)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_pressed = event.pressed
		if event.pressed:
			_update(event.position)
		else:
			_active = Vector2i.ZERO
			queue_redraw()
		accept_event()
	elif event is InputEventMouseMotion and _pressed:
		_update(event.position)
		accept_event()


func _update(pos: Vector2) -> void:
	var d := (pos - size * 0.5) / (SIZE * 0.5)
	if d.length() < DEAD_ZONE:
		return
	var dir := Vector2i.RIGHT if d.x > 0.0 else Vector2i.LEFT
	if absf(d.y) > absf(d.x):
		dir = Vector2i.DOWN if d.y > 0.0 else Vector2i.UP
	if dir != _active:
		_active = dir
		InputRouter.direction_requested.emit(dir)
		queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	var r := SIZE * 0.5
	var scheme := GameSettings.scheme()
	ItemPainter.circle(self, c, r, Color(0, 0, 0, 0.22))
	ItemPainter.circle(self, c, r * 0.3, Color(1, 1, 1, 0.12))
	for dir in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		var v := Vector2(dir)
		var center := c + v * r * 0.62
		var on: bool = dir == _active
		var bg: Color = scheme["ui_accent"] if on else Color(1, 1, 1, 0.35)
		ItemPainter.circle(self, center, r * 0.3, bg)
		var side := v.orthogonal()
		var tip := center + v * r * 0.14
		var base := center - v * r * 0.08
		draw_colored_polygon(PackedVector2Array([tip, base + side * r * 0.14, base - side * r * 0.14]),
				Color(0, 0, 0, 0.55) if on else Color(1, 1, 1, 0.9))
