class_name FxView
extends Node2D
## Einfache Partikel und aufsteigende Punkte-Texte (rein visuell).

var _parts: Array[Dictionary] = []
var _texts: Array[Dictionary] = []


func burst(pos: Vector2, color: Color, count: int = 12, speed: float = 140.0, size: float = 5.0) -> void:
	for i in count:
		var a := randf() * TAU
		var v := Vector2(cos(a), sin(a)) * speed * randf_range(0.4, 1.0)
		var life := randf_range(0.35, 0.7)
		_parts.append({"pos": pos, "vel": v, "life": life, "max": life, "color": color,
				"size": size * randf_range(0.6, 1.3)})


func float_text(pos: Vector2, text: String, color: Color, size: int = 26) -> void:
	_texts.append({"pos": pos, "text": text, "life": 0.9, "color": color, "size": size})


func _process(delta: float) -> void:
	for i in range(_parts.size() - 1, -1, -1):
		var p := _parts[i]
		p["life"] -= delta
		if p["life"] <= 0.0:
			_parts.remove_at(i)
			continue
		p["vel"] *= 0.9
		p["pos"] += p["vel"] * delta
	for i in range(_texts.size() - 1, -1, -1):
		var t := _texts[i]
		t["life"] -= delta
		if t["life"] <= 0.0:
			_texts.remove_at(i)
			continue
		t["pos"] += Vector2(0, -50.0 * delta)
	queue_redraw()


func _draw() -> void:
	for p in _parts:
		var k: float = p["life"] / p["max"]
		var col: Color = p["color"]
		col.a *= k
		ItemPainter.circle(self, p["pos"], p["size"] * (0.4 + 0.6 * k), col)
	var font := ThemeDB.fallback_font
	for t in _texts:
		var col: Color = t["color"]
		col.a = clampf(t["life"] / 0.4, 0.0, 1.0)
		var size: int = t["size"]
		var width := font.get_string_size(t["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var pos: Vector2 = t["pos"] - Vector2(width * 0.5, 0)
		draw_string_outline(font, pos, t["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, size, 6, Color(0, 0, 0, col.a * 0.6))
		draw_string(font, pos, t["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
