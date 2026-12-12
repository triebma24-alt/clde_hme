class_name SnakeView
extends Node2D
## Zeichnet die Schlange interpoliert zwischen zwei Logik-Ticks (alpha 0..1).
## Augen blicken zum nächsten Item, blinzeln gelegentlich.

var logic: SnakeLogic
var cell := 32.0
var scheme: Dictionary = {}
var alpha := 0.0
var dead := false
var dead_time := 0.0
var time := 0.0
var _next_blink := 2.5


func _process(delta: float) -> void:
	time += delta
	if dead:
		dead_time += delta
	if time > _next_blink + 0.14:
		_next_blink = time + randf_range(2.0, 5.0)


## Pfadpunkte in Pixeln (Kopf zuerst). Der Körper folgt exakt den Rasterzellen;
## nur Kopf und Schwanzende gleiten zwischen den Ticks (keine abgeschnittenen Ecken).
func points() -> Array[Vector2]:
	var pts: Array[Vector2] = []
	var body := logic.body
	var prev := logic.prev_body
	var a := 1.0 if dead else alpha
	var n := body.size()
	# Kopf: vom vorherigen Kopffeld zum aktuellen
	var from_head := Vector2(prev[0]) if not prev.is_empty() else Vector2(body[0])
	pts.append(_glide(from_head, Vector2(body[0]), a))
	for i in range(1, n):
		pts.append(_px(Vector2(body[i])))
	# Schwanz: vom vorherigen Schwanzfeld nachziehen
	if not prev.is_empty():
		var prev_tail := Vector2(prev.back())
		var tail := Vector2(body[n - 1])
		if prev_tail.distance_to(tail) < 1.5 and prev_tail != tail:
			pts.append(_px(prev_tail.lerp(tail, a)))
	return pts


func _px(grid: Vector2) -> Vector2:
	return (grid + Vector2(0.5, 0.5)) * cell


## Gleiten von a nach b; bei einem Portal-Sprung über den Rand hinaus bzw. von der Gegenseite herein.
func _glide(from: Vector2, to: Vector2, a: float) -> Vector2:
	var delta := to - from
	if absf(delta.x) > 1.5 or absf(delta.y) > 1.5:
		var step := Vector2(-signf(delta.x) if absf(delta.x) > 1.5 else 0.0,
				-signf(delta.y) if absf(delta.y) > 1.5 else 0.0)
		return _px(from + step * a if a < 0.5 else to - step * (1.0 - a))
	return _px(from.lerp(to, a))


func head_pixel() -> Vector2:
	if logic == null or logic.body.is_empty():
		return Vector2.ZERO
	return points()[0]


func _draw() -> void:
	if logic == null or logic.body.is_empty():
		return
	var pts := points()
	var n := pts.size()
	var head_col: Color = scheme["snake"]
	var tail_col: Color = scheme["snake_tail"]
	if logic.effects.has(ItemDefs.CHILI):
		head_col = head_col.lerp(Color("ff5a2a"), 0.35 + 0.15 * sin(time * 12.0))
	elif logic.effects.has(ItemDefs.ICE):
		head_col = head_col.lerp(Color("bdf0ff"), 0.45)
		tail_col = tail_col.lerp(Color("8fd8f5"), 0.45)
	if dead:
		var flash := 0.5 + 0.5 * sin(dead_time * 22.0)
		head_col = head_col.lerp(Color("9a9a9a"), clampf(dead_time * 1.5, 0.0, 0.8)).lightened(0.25 * flash)
		tail_col = tail_col.lerp(Color("7a7a7a"), clampf(dead_time * 1.5, 0.0, 0.8))
	var ghost := logic.effects.has(ItemDefs.GHOST)
	if ghost:
		head_col.a = 0.55
		tail_col.a = 0.55

	# Körper vom Schwanz zum Kopf (Kopf liegt oben)
	for i in range(n - 1, 0, -1):
		var t := float(i) / float(maxi(1, n - 1))
		var width := lerpf(0.78, 0.5, t) * cell
		var col := head_col.lerp(tail_col, t)
		var a := pts[i]
		var b := pts[i - 1]
		if a.distance_to(b) <= cell * 1.5:
			draw_line(a, b, col, width, true)
		ItemPainter.circle(self, a, width * 0.5, col)
		if i % 3 == 0 and not ghost:
			ItemPainter.circle(self, a, width * 0.18, col.lightened(0.18))
	_draw_head(pts, head_col)


func _draw_head(pts: Array[Vector2], col: Color) -> void:
	var h := pts[0]
	var forward := Vector2(logic.dir)
	if pts.size() > 1 and pts[0].distance_to(pts[1]) > 0.01 and pts[0].distance_to(pts[1]) < cell * 1.5:
		forward = (pts[0] - pts[1]).normalized()
	var side := forward.orthogonal()
	ItemPainter.circle(self, h, cell * 0.45, col)

	# Zunge, wenn ein Item direkt voraus liegt
	var target := logic.nearest_item()
	var target_px := Vector2.INF
	if target != SnakeLogic.NO_CELL:
		target_px = (Vector2(target) + Vector2(0.5, 0.5)) * cell
		var to_t := target_px - h
		if to_t.length() < cell * 3.2 and to_t.normalized().dot(forward) > 0.7 and not dead:
			var flick := 0.5 + 0.5 * sin(time * 25.0)
			var tip := h + forward * cell * (0.55 + 0.2 * flick)
			draw_line(h + forward * cell * 0.4, tip, Color("e0304a"), cell * 0.07, true)

	var eye_r := cell * 0.16
	for sgn in [-1.0, 1.0]:
		var e: Vector2 = h + forward * cell * 0.12 + side * cell * 0.2 * sgn
		if dead:
			var d := eye_r * 0.7
			draw_line(e - Vector2(d, d), e + Vector2(d, d), scheme["pupil"], cell * 0.06, true)
			draw_line(e - Vector2(d, -d), e + Vector2(d, -d), scheme["pupil"], cell * 0.06, true)
			continue
		if time > _next_blink and time < _next_blink + 0.14:
			draw_line(e - side * eye_r, e + side * eye_r, scheme["pupil"], cell * 0.05, true)
			continue
		ItemPainter.circle(self, e, eye_r, scheme["eye"])
		var look := forward
		if target_px != Vector2.INF:
			look = (target_px - e).normalized()
		ItemPainter.circle(self, e + look * eye_r * 0.45, eye_r * 0.5, scheme["pupil"])
		ItemPainter.circle(self, e + look * eye_r * 0.45 + Vector2(-eye_r * 0.15, -eye_r * 0.15),
				eye_r * 0.15, Color(1, 1, 1, 0.9))
