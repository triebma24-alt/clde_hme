extends Node
## Demo/Autopilot: startet eine Partie und steuert die Schlange automatisch.
## Für Screenshots und das Gameplay-Video (Movie-Maker), z. B.:
##   godot --path . res://tests/demo_autoplay.tscn --write-movie out.png --fixed-fps 30 --quit-after 900 -- modes=portal items=all scheme=garden grid=medium speed=normal
## Optionen: modes=a,b  maze=1..4  speed=slow|normal|fast  grid=small|medium|large  scheme=garden|neon|night  scene=<res-Pfad>
##           track=flowerbed|happy|sprinter|chiptune  lang=de|en  dpad=0|1  seed=<zahl>

var _game: Node
var _last_tick := -1


func _ready() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		if kv.size() == 2:
			args[kv[0]] = kv[1]
	if args.has("scheme"):
		GameSettings.color_scheme = args["scheme"]
		SceneRouter.apply_theme()
	if args.has("dpad"):
		GameSettings.show_dpad = args["dpad"] == "1"
	if args.has("lang"):
		Loc.set_language(args["lang"])
	if args.has("track"):
		# set() statt set_value(): Demo-Läufe speichern keine Einstellungen
		GameSettings.music_track = args["track"]
		GameSettings.changed.emit("music_track")
	# Spielkonfiguration auch für Menü-Szenen setzen (das Setup zeigt sie an)
	var cfg := GameConfig.new()
	if args.has("modes") and args["modes"] != "":
		for m in str(args["modes"]).split(","):
			cfg.toggle_mode(m, true)
	cfg.maze_index = clampi(int(args.get("maze", "1")) - 1, 0, MazeLibrary.COUNT - 1)
	cfg.speed = args.get("speed", "normal")
	cfg.grid = args.get("grid", "medium")
	cfg.rng_seed = int(args.get("seed", "12345"))
	GameSettings.last_config = cfg.to_dict()
	if args.has("scene"):
		var inst: Node = load(args["scene"]).instantiate()
		# Dieser Knoten ist kein Control: die Theme-Vererbung von der Wurzel endet hier,
		# also das globale UI-Theme direkt an die Menü-Szene hängen (wie beim echten Szenenwechsel).
		if inst is Control:
			inst.theme = get_tree().root.theme
		add_child(inst)
		return
	_game = load(SceneRouter.GAME).instantiate()
	add_child(_game)


func _process(_delta: float) -> void:
	if _game == null:
		return
	var logic: SnakeLogic = _game.logic
	if _game.state == 0: # READY
		InputRouter.direction_requested.emit(Vector2i.RIGHT)
		return
	if logic.ticks == _last_tick or not logic.is_running():
		return
	_last_tick = logic.ticks
	var d := _choose(logic)
	if d != logic.dir:
		InputRouter.direction_requested.emit(d)


## Gierig zum nächsten guten Item, mit Flutfüllung gegen Sackgassen.
func _choose(l: SnakeLogic) -> Vector2i:
	var target := Vector2i(-1, -1)
	var best_d := 1 << 30
	for it in l.items:
		if it["type"] == ItemDefs.BOMB:
			continue
		var p: Vector2i = it["pos"]
		var dd := absi(p.x - l.head().x) + absi(p.y - l.head().y)
		if dd < best_d:
			best_d = dd
			target = p
	var best_dir := l.dir
	var best_score := -1e9
	for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if d == -l.dir:
			continue
		var n := _next(l, l.head() + d)
		if not _passable(l, n):
			continue
		var limit := l.body.size() * 2 + 10
		var area := mini(_flood(l, n, limit), limit)
		var dist := absi(n.x - target.x) + absi(n.y - target.y) if target.x >= 0 else 0
		var score := area * 10.0 - dist
		if area < l.body.size():
			score -= 10000.0
		if score > best_score:
			best_score = score
			best_dir = d
	return best_dir


func _next(l: SnakeLogic, c: Vector2i) -> Vector2i:
	if l.cfg.has_mode(GameConfig.PORTAL):
		return Vector2i(posmod(c.x, l.size.x), posmod(c.y, l.size.y))
	return c


func _passable(l: SnakeLogic, c: Vector2i) -> bool:
	if not l.in_bounds(c) or l.walls.has(c) or l.stones.has(c):
		return false
	var idx := l.body.find(c)
	if idx >= 0 and idx < l.body.size() - 1 and not l.effects.has(ItemDefs.GHOST):
		return false
	for it in l.items:
		if it["pos"] == c and it["type"] == ItemDefs.BOMB:
			return false
	return true


func _flood(l: SnakeLogic, start: Vector2i, limit: int) -> int:
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty() and seen.size() < limit:
		var c: Vector2i = queue.pop_front()
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var n := _next(l, c + d)
			if not seen.has(n) and _passable(l, n):
				seen[n] = true
				queue.append(n)
	return seen.size()
