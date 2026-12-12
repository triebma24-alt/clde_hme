class_name BoardView
extends Node2D
## Zeichnet Schachbrett-Spielfeld, Rahmen, Labyrinth-Wände und Steine.

var logic: SnakeLogic
var cell := 32.0
var scheme: Dictionary = {}
var time := 0.0


func _process(delta: float) -> void:
	time += delta
	if logic and logic.cfg.has_mode(GameConfig.PORTAL):
		queue_redraw()


func _draw() -> void:
	if logic == null:
		return
	var s := logic.size
	var board := Rect2(Vector2.ZERO, Vector2(s) * cell)
	var portal := logic.cfg.has_mode(GameConfig.PORTAL)
	var frame: Color = scheme["frame"]
	ItemPainter.rounded_rect(self, board.grow(cell * 0.45), cell * 0.4, frame.darkened(0.25))
	ItemPainter.rounded_rect(self, board.grow(cell * 0.35), cell * 0.35, frame)
	draw_rect(board, scheme["cell_light"])
	var dark: Color = scheme["cell_dark"]
	for y in s.y:
		for x in s.x:
			if (x + y) % 2 == 1:
				draw_rect(Rect2(Vector2(x, y) * cell, Vector2(cell, cell)), dark)
	if portal:
		var glow := Color(0.65, 0.45, 1.0, 0.55 + 0.3 * sin(time * 3.0))
		draw_rect(board, glow, false, maxf(2.0, cell * 0.1))
	for w: Vector2i in logic.walls:
		_wall(w)
	for st: Vector2i in logic.stones:
		_stone(st)


func _wall(c: Vector2i) -> void:
	var r := Rect2(Vector2(c) * cell, Vector2(cell, cell)).grow(-cell * 0.04)
	ItemPainter.rounded_rect(self, r, cell * 0.18, scheme["wall"])
	ItemPainter.rounded_rect(self, Rect2(r.position + Vector2(cell * 0.1, cell * 0.08),
			Vector2(r.size.x - cell * 0.2, r.size.y * 0.45)), cell * 0.12, scheme["wall_top"])


func _stone(c: Vector2i) -> void:
	var p := (Vector2(c) + Vector2(0.5, 0.5)) * cell
	var col: Color = scheme["stone"]
	ItemPainter.circle(self, p + Vector2(0, cell * 0.06), cell * 0.42, col.darkened(0.3))
	ItemPainter.circle(self, p, cell * 0.4, col)
	ItemPainter.circle(self, p + Vector2(-cell * 0.12, -cell * 0.12), cell * 0.12, col.lightened(0.3))
