class_name MazeLibrary
extends RefCounted
## Vier Labyrinth-Layouts, die sich an die Grid-Größe anpassen (ADR 0004).

const COUNT := 4
const NAMES := ["MAZE_PILLARS", "MAZE_CORRIDORS", "MAZE_CHAMBERS", "MAZE_FRAME"]


static func name_key(index: int) -> String:
	return NAMES[clampi(index, 0, COUNT - 1)]


## Liefert die Wandzellen als Dictionary {Vector2i: true}.
static func build(index: int, size: Vector2i) -> Dictionary:
	var walls := {}
	var w := size.x
	var h := size.y
	var mid_x := floori(w / 2.0)
	var mid_y := floori(h / 2.0)
	match index:
		0: # Säulen
			for x in range(3, w - 2, 4):
				for y in range(2, h - 1, 4):
					walls[Vector2i(x, y)] = true
		1: # Gänge
			var rows := [floori(h / 4.0), h - 1 - floori(h / 4.0)]
			for y: int in rows:
				for x in range(3, w - 3):
					if absi(x - mid_x) > 1:
						walls[Vector2i(x, y)] = true
		2: # Kammern (vier Eckwinkel)
			var arm := maxi(2, floori(mini(w, h) / 4.0))
			for corner: Vector2i in [Vector2i(2, 2), Vector2i(w - 3, 2), Vector2i(2, h - 3), Vector2i(w - 3, h - 3)]:
				var sx := 1 if corner.x < mid_x else -1
				var sy := 1 if corner.y < mid_y else -1
				for i in arm + 1:
					walls[corner + Vector2i(sx * i, 0)] = true
					walls[corner + Vector2i(0, sy * i)] = true
		3: # Rahmen mit vier Durchgängen
			var m := 3 if mini(w, h) > 11 else 2
			for x in range(m, w - m):
				if absi(x - mid_x) > 1:
					walls[Vector2i(x, m)] = true
					walls[Vector2i(x, h - 1 - m)] = true
			for y in range(m, h - m):
				if absi(y - mid_y) > 1:
					walls[Vector2i(m, y)] = true
					walls[Vector2i(w - 1 - m, y)] = true
	# Startbereich der Schlange (linke Mitte) freihalten
	for x in range(0, 9):
		walls.erase(Vector2i(x, mid_y))
	return walls
