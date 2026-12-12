class_name ItemView
extends Node2D
## Zeichnet Items mit Erscheinen-Animation, Wippen, Schatten und Countdown-Ring.

var logic: SnakeLogic
var cell := 32.0
var scheme: Dictionary = {}
var alpha := 0.0
var time := 0.0
var _spawn_times: Dictionary = {}


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	if logic == null:
		return
	var alive_ids := {}
	for it in logic.items:
		var id: int = it["id"]
		alive_ids[id] = true
		if not _spawn_times.has(id):
			_spawn_times[id] = time
		var age: float = time - _spawn_times[id]
		var pop := _ease_out_back(clampf(age / 0.3, 0.0, 1.0))
		var grid_pos := Vector2(it["prev_pos"]).lerp(Vector2(it["pos"]), alpha)
		var p := (grid_pos + Vector2(0.5, 0.5)) * cell
		var bob := sin(time * 3.0 + id) * cell * 0.04
		var lifetime: float = it["lifetime"]
		var remaining := 1.0
		if lifetime > 0.0:
			remaining = clampf(1.0 - float(it["age"]) / lifetime, 0.0, 1.0)
			# kurz vor Ablauf blinken
			if remaining < 0.3 and fmod(time, 0.25) < 0.1:
				continue
		ItemPainter.ellipse(self, p + Vector2(0, cell * 0.36), cell * 0.3 * pop, cell * 0.09 * pop, 0.0, Color(0, 0, 0, 0.14))
		ItemPainter.draw_item(self, it["type"], p + Vector2(0, bob), cell * 0.42 * pop, time, scheme)
		if lifetime > 0.0:
			var ring_col := Color(1, 1, 1, 0.85) if it["type"] != ItemDefs.BOMB else Color(1, 0.4, 0.3, 0.9)
			draw_arc(p, cell * 0.56, -PI / 2.0, -PI / 2.0 + TAU * remaining, 32, ring_col, maxf(2.0, cell * 0.07), true)
	for id in _spawn_times.keys():
		if not alive_ids.has(id):
			_spawn_times.erase(id)


static func _ease_out_back(x: float) -> float:
	var c1 := 1.70158
	var c3 := c1 + 1.0
	return 1.0 + c3 * pow(x - 1.0, 3.0) + c1 * pow(x - 1.0, 2.0)
