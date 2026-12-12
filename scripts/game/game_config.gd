class_name GameConfig
extends RefCounted
## Konfiguration einer Partie: kombinierbare Modus-Flags, Tempo, Grid, aktive Items (ADR 0004).

const PORTAL := "portal"
const MAZE := "maze"
const TURBO := "turbo"
const TIME_ATTACK := "time_attack"
const GROWING_WALL := "growing_wall"
const MODES: Array[String] = [PORTAL, MAZE, TURBO, TIME_ATTACK, GROWING_WALL]

const SPEED_ORDER: Array[String] = ["slow", "normal", "fast"]
const SPEEDS := {"slow": 0.16, "normal": 0.12, "fast": 0.085}
const GRID_ORDER: Array[String] = ["small", "medium", "large"]
const GRIDS := {"small": Vector2i(13, 11), "medium": Vector2i(17, 15), "large": Vector2i(23, 19)}

const TIME_ATTACK_SECONDS := 60.0
const TURBO_FACTOR := 0.97
const MIN_INTERVAL := 0.05

var modes: Array[String] = []
var maze_index := 0
var speed := "normal"
var grid := "medium"
var items: Array[String] = ItemDefs.SPECIALS.duplicate()
## 0 = zufälliger Seed
var rng_seed := 0


func has_mode(mode: String) -> bool:
	return mode in modes


func toggle_mode(mode: String, on: bool) -> void:
	if on and not has_mode(mode):
		modes.append(mode)
	elif not on:
		modes.erase(mode)


func toggle_item(item: String, on: bool) -> void:
	if on and not item in items:
		items.append(item)
	elif not on:
		items.erase(item)


func grid_size() -> Vector2i:
	return GRIDS.get(grid, GRIDS["medium"])


func base_interval() -> float:
	return SPEEDS.get(speed, SPEEDS["normal"])


## Schlüssel der Modus-Kombination, z. B. "classic", "portal+turbo", "maze2+time_attack".
func mode_key() -> String:
	if modes.is_empty():
		return "classic"
	var parts: Array[String] = []
	for m in MODES:
		if has_mode(m):
			parts.append("maze%d" % (maze_index + 1) if m == MAZE else m)
	return "+".join(parts)


func highscore_key() -> String:
	return mode_key() + "|" + speed


func to_dict() -> Dictionary:
	return {"modes": modes.duplicate(), "maze_index": maze_index, "speed": speed,
			"grid": grid, "items": items.duplicate()}


static func from_dict(d: Dictionary) -> GameConfig:
	var c := GameConfig.new()
	if d.is_empty():
		return c
	c.modes.clear()
	for m in d.get("modes", []):
		if str(m) in MODES:
			c.modes.append(str(m))
	c.maze_index = clampi(int(d.get("maze_index", 0)), 0, MazeLibrary.COUNT - 1)
	var sp := str(d.get("speed", "normal"))
	c.speed = sp if SPEEDS.has(sp) else "normal"
	var gr := str(d.get("grid", "medium"))
	c.grid = gr if GRIDS.has(gr) else "medium"
	if d.has("items"):
		c.items.clear()
		for it in d["items"]:
			if str(it) in ItemDefs.SPECIALS:
				c.items.append(str(it))
	return c


## Lesbarer, übersetzter Name einer Modus-Kombination (für HUD und Highscores).
static func describe_mode_key(key: String) -> String:
	if key == "classic":
		return TranslationServer.translate("MODE_CLASSIC")
	var names: Array[String] = []
	for part in key.split("+"):
		if part.begins_with("maze"):
			var idx := int(part.substr(4)) - 1
			names.append("%s %s" % [TranslationServer.translate("MODE_MAZE"),
					TranslationServer.translate(MazeLibrary.name_key(idx))])
		else:
			names.append(TranslationServer.translate("MODE_" + part.to_upper()))
	return " + ".join(names)
