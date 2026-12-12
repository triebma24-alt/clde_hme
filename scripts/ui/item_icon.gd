class_name ItemIcon
extends Control
## Kleines Icon-Control, das ein Item (oder "trophy"/"clock") per ItemPainter zeichnet.
## progress < 1 zeichnet einen Restzeit-Ring.

var type := ItemDefs.APPLE
var progress := 1.0
var time := 0.0


func _init(item_type: String = ItemDefs.APPLE, size_px: float = 40.0) -> void:
	type = item_type
	custom_minimum_size = Vector2(size_px, size_px)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.42
	match type:
		"trophy":
			_trophy(c, r)
		"clock":
			_clock(c, r)
		_:
			ItemPainter.draw_item(self, type, c + Vector2(0, r * 0.08), r * 0.9, time, GameSettings.scheme())
	if progress < 1.0:
		draw_arc(c, r * 1.1, -PI / 2.0, -PI / 2.0 + TAU * progress, 28, Color(1, 1, 1, 0.9), maxf(2.0, r * 0.14), true)


func _trophy(c: Vector2, r: float) -> void:
	var gold := Color("ffc93c")
	var pts := PackedVector2Array([c + Vector2(-r * 0.7, -r * 0.75), c + Vector2(r * 0.7, -r * 0.75),
			c + Vector2(r * 0.45, r * 0.05), c + Vector2(-r * 0.45, r * 0.05)])
	draw_colored_polygon(pts, gold)
	ItemPainter.circle(self, c + Vector2(0, -r * 0.1), r * 0.42, gold)
	draw_arc(c + Vector2(-r * 0.7, -r * 0.4), r * 0.28, PI * 0.5, PI * 1.5, 12, gold, r * 0.14, true)
	draw_arc(c + Vector2(r * 0.7, -r * 0.4), r * 0.28, -PI * 0.5, PI * 0.5, 12, gold, r * 0.14, true)
	draw_rect(Rect2(c + Vector2(-r * 0.12, r * 0.2), Vector2(r * 0.24, r * 0.4)), gold.darkened(0.15))
	draw_rect(Rect2(c + Vector2(-r * 0.5, r * 0.6), Vector2(r * 1.0, r * 0.25)), gold.darkened(0.25))


func _clock(c: Vector2, r: float) -> void:
	ItemPainter.circle(self, c, r * 0.9, Color.WHITE)
	draw_arc(c, r * 0.9, 0, TAU, 28, Color("2f3640"), r * 0.14, true)
	draw_line(c, c + Vector2(0, -r * 0.55), Color("2f3640"), r * 0.12, true)
	draw_line(c, c + Vector2(r * 0.4, 0), Color("2f3640"), r * 0.12, true)
