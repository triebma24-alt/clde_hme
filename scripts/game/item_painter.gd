class_name ItemPainter
extends RefCounted
## Zeichnet alle Items als Vektorformen (eigene Grafik, ADR 0006).
## Wird von ItemView (Spielfeld), HUD-Icons und Menüs gemeinsam genutzt.


static func draw_item(c: CanvasItem, type: String, p: Vector2, r: float, t: float, s: Dictionary) -> void:
	match type:
		ItemDefs.APPLE:
			_apple(c, p, r, s.get("apple", Color("e8461f")))
		ItemDefs.GOLD:
			_gold(c, p, r, t)
		ItemDefs.CHILI:
			_chili(c, p, r)
		ItemDefs.ICE:
			_ice(c, p, r)
		ItemDefs.SCISSORS:
			_scissors(c, p, r)
		ItemDefs.MAGNET:
			_magnet(c, p, r)
		ItemDefs.GHOST:
			_ghost(c, p, r, t)
		ItemDefs.BOMB:
			_bomb(c, p, r, t)


static func circle(c: CanvasItem, p: Vector2, r: float, col: Color) -> void:
	c.draw_circle(p, r, col, true, -1.0, true)


static func ellipse(c: CanvasItem, p: Vector2, rx: float, ry: float, rot: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		pts.append(p + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	c.draw_colored_polygon(pts, col)


static func rounded_rect(c: CanvasItem, rect: Rect2, rad: float, col: Color) -> void:
	rad = minf(rad, minf(rect.size.x, rect.size.y) * 0.5)
	c.draw_rect(Rect2(rect.position + Vector2(rad, 0), rect.size - Vector2(rad * 2, 0)), col)
	c.draw_rect(Rect2(rect.position + Vector2(0, rad), rect.size - Vector2(0, rad * 2)), col)
	for corner in [Vector2(rad, rad), Vector2(rect.size.x - rad, rad),
			Vector2(rad, rect.size.y - rad), rect.size - Vector2(rad, rad)]:
		circle(c, rect.position + corner, rad, col)


static func _apple(c: CanvasItem, p: Vector2, r: float, col: Color) -> void:
	circle(c, p + Vector2(0, r * 0.12), r * 0.86, col.darkened(0.25))
	circle(c, p + Vector2(0, r * 0.05), r * 0.82, col)
	circle(c, p + Vector2(-r * 0.32, -r * 0.18), r * 0.2, Color(1, 1, 1, 0.45))
	c.draw_line(p + Vector2(0, -r * 0.6), p + Vector2(r * 0.12, -r * 1.0), Color("6b3d1f"), r * 0.16, true)
	ellipse(c, p + Vector2(r * 0.38, -r * 0.82), r * 0.3, r * 0.14, -0.5, Color("4caf2c"))


static func _gold(c: CanvasItem, p: Vector2, r: float, t: float) -> void:
	circle(c, p, r * 0.88, Color("d89a00"))
	circle(c, p, r * 0.74, Color("ffc93c"))
	circle(c, p + Vector2(-r * 0.25, -r * 0.25), r * 0.18, Color(1, 1, 1, 0.6))
	var sparkle := 0.5 + 0.5 * sin(t * 6.0)
	_star(c, p + Vector2(r * 0.45, -r * 0.55), r * (0.18 + 0.12 * sparkle), Color(1, 1, 1, 0.9))


static func _star(c: CanvasItem, p: Vector2, size: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 8:
		var a := TAU * i / 8.0
		var rr := size if i % 2 == 0 else size * 0.3
		pts.append(p + Vector2(cos(a), sin(a)) * rr)
	c.draw_colored_polygon(pts, col)


static func _chili(c: CanvasItem, p: Vector2, r: float) -> void:
	for k in 12:
		var s := k / 11.0
		var pos := p + Vector2(lerpf(-0.55, 0.6, s) * r, (sin(s * PI) * 0.35 - 0.1) * r).rotated(0.9)
		circle(c, pos, r * 0.36 * (1.0 - s * 0.75), Color("e53b2c"))
	var top := p + Vector2(-0.55 * r, -0.1 * r).rotated(0.9)
	circle(c, top, r * 0.22, Color("3f9e2e"))
	c.draw_line(top, top + Vector2(-r * 0.3, -r * 0.25), Color("3f9e2e"), r * 0.14, true)
	circle(c, p + Vector2(-r * 0.25, -r * 0.05), r * 0.09, Color(1, 1, 1, 0.5))


static func _ice(c: CanvasItem, p: Vector2, r: float) -> void:
	var size := Vector2(r * 1.5, r * 1.5)
	rounded_rect(c, Rect2(p - size * 0.5 + Vector2(0, r * 0.08), size), r * 0.3, Color("5fb8e0"))
	rounded_rect(c, Rect2(p - size * 0.5, size), r * 0.3, Color("a8ecff"))
	rounded_rect(c, Rect2(p - size * 0.5 + Vector2(r * 0.18, r * 0.18), Vector2(r * 0.5, r * 0.22)), r * 0.1, Color(1, 1, 1, 0.8))


static func _scissors(c: CanvasItem, p: Vector2, r: float) -> void:
	var blade := Color("d9dde3")
	c.draw_line(p + Vector2(-r * 0.3, r * 0.3), p + Vector2(r * 0.45, -r * 0.9), blade, r * 0.22, true)
	c.draw_line(p + Vector2(r * 0.3, r * 0.3), p + Vector2(-r * 0.45, -r * 0.9), blade, r * 0.22, true)
	var handle := Color("ff5c9a")
	c.draw_arc(p + Vector2(-r * 0.42, r * 0.55), r * 0.26, 0, TAU, 20, handle, r * 0.16, true)
	c.draw_arc(p + Vector2(r * 0.42, r * 0.55), r * 0.26, 0, TAU, 20, handle, r * 0.16, true)
	circle(c, p + Vector2(0, -r * 0.05), r * 0.1, Color("7a808a"))


static func _magnet(c: CanvasItem, p: Vector2, r: float) -> void:
	var red := Color("e2343a")
	var w := r * 0.36
	var cy := p.y + r * 0.08
	c.draw_arc(Vector2(p.x, cy), r * 0.52, 0.0, PI, 18, red, w, true)
	for side in [-1.0, 1.0]:
		var x: float = p.x + side * r * 0.52
		c.draw_line(Vector2(x, cy), Vector2(x, p.y - r * 0.45), red, w, true)
		c.draw_line(Vector2(x, p.y - r * 0.45), Vector2(x, p.y - r * 0.85), Color("d7dbe0"), w, true)


static func _ghost(c: CanvasItem, p: Vector2, r: float, t: float) -> void:
	var o := p + Vector2(0, sin(t * 4.0) * r * 0.08)
	var pts := PackedVector2Array()
	var top := o + Vector2(0, -r * 0.15)
	for i in 13:
		var a := PI + PI * i / 12.0
		pts.append(top + Vector2(cos(a), sin(a)) * r * 0.68)
	pts.append(o + Vector2(r * 0.68, r * 0.7))
	for i in 7:
		var x := lerpf(0.68, -0.68, i / 6.0)
		var y := 0.7 - (0.18 if i % 2 == 1 else 0.0)
		pts.append(o + Vector2(x * r, y * r))
	c.draw_colored_polygon(pts, Color(0.97, 0.97, 1.0, 0.95))
	ellipse(c, o + Vector2(-r * 0.24, -r * 0.15), r * 0.11, r * 0.16, 0, Color("2a2a40"))
	ellipse(c, o + Vector2(r * 0.24, -r * 0.15), r * 0.11, r * 0.16, 0, Color("2a2a40"))


static func _bomb(c: CanvasItem, p: Vector2, r: float, t: float) -> void:
	var body := p + Vector2(0, r * 0.12)
	circle(c, body, r * 0.74, Color("24242e"))
	circle(c, body + Vector2(-r * 0.25, -r * 0.25), r * 0.16, Color(1, 1, 1, 0.35))
	c.draw_rect(Rect2(p + Vector2(-r * 0.16, -r * 0.78), Vector2(r * 0.32, r * 0.22)), Color("7a7f8a"))
	var fuse_end := p + Vector2(r * 0.4, -r * 1.02)
	c.draw_line(p + Vector2(0, -r * 0.74), fuse_end, Color("b07a3c"), r * 0.1, true)
	var flick := 0.6 + 0.4 * sin(t * 18.0)
	_star(c, fuse_end, r * 0.28 * flick, Color("ffb020"))
	circle(c, fuse_end, r * 0.08, Color("fff3b0"))
