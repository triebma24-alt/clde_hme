class_name MenuBackground
extends Control
## Animierter Menü-Hintergrund: wanderndes Schachbrett mit schwebenden Items.

const CELL := 64.0
const FLOATERS := [ItemDefs.APPLE, ItemDefs.GOLD, ItemDefs.CHILI, ItemDefs.ICE,
		ItemDefs.MAGNET, ItemDefs.GHOST, ItemDefs.SCISSORS, ItemDefs.BOMB, ItemDefs.APPLE]

var time := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	var s := GameSettings.scheme()
	draw_rect(Rect2(Vector2.ZERO, size), s["menu_bg_a"])
	var off := Vector2(fmod(time * 12.0, CELL * 2.0), fmod(time * 8.0, CELL * 2.0))
	var cols := int(size.x / CELL) + 4
	var rows := int(size.y / CELL) + 4
	for y in rows:
		for x in cols:
			if (x + y) % 2 == 1:
				draw_rect(Rect2(Vector2(x - 2, y - 2) * CELL + off, Vector2(CELL, CELL)), s["menu_bg_b"])
	for i in FLOATERS.size():
		var fx := fmod(i * 0.137 + 0.05, 1.0) * size.x
		var fy := fmod(i * 0.29 + time * 0.02 * (1 + i % 3), 1.2) * size.y * 1.0 - size.y * 0.1
		var p := Vector2(fx + sin(time + i) * 20.0, size.y - fy)
		draw_set_transform(p, sin(time * 0.7 + i) * 0.3, Vector2.ONE)
		ItemPainter.draw_item(self, FLOATERS[i], Vector2.ZERO, 26.0, time, s)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.12))
