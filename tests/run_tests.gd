extends Node
## Headless-Tests der Spiellogik und Kompilierprüfung aller Skripte.
## Aufruf: godot --headless --path . res://tests/run_tests.tscn

var _failed := 0
var _passed := 0


func _ready() -> void:
	_compile_all("res://scripts")
	_test_wall_death_and_apple()
	_test_reverse_ignored()
	_test_portal()
	_test_self_collision_and_ghost()
	_test_items()
	_test_magnet()
	_test_highscore_key()
	_test_determinism()
	_test_fuzz()
	print("\nTESTS: %d bestanden, %d fehlgeschlagen" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		printerr("FEHLER: " + msg)


func _compile_all(dir_path: String) -> void:
	var dir := DirAccess.open(dir_path)
	for f in dir.get_files():
		if f.ends_with(".gd"):
			var s: GDScript = load(dir_path.path_join(f))
			check(s != null and s.can_instantiate(), "kompiliert: " + f)
	for d in dir.get_directories():
		_compile_all(dir_path.path_join(d))


func _new_logic(modes: Array[String] = [], items: Array[String] = [], seed_value: int = 42) -> SnakeLogic:
	var cfg := GameConfig.new()
	cfg.modes = modes
	cfg.items = items
	cfg.rng_seed = seed_value
	var l := SnakeLogic.new()
	l.setup(cfg)
	return l


func _test_wall_death_and_apple() -> void:
	var l := _new_logic()
	check(l.body.size() == 3, "Startlänge 3")
	check(l.items.size() == 1 and l.items[0]["pos"] == Vector2i(12, 7), "erster Apfel vor der Schlange")
	var died_at := -1
	for i in 30:
		for ev in l.step():
			if ev["type"] == "die":
				died_at = i + 1
		if died_at > 0:
			break
	check(l.score == 1, "Apfel gegessen (score=%d)" % l.score)
	check(died_at == 13, "Tod an der rechten Wand nach 13 Ticks (war %d)" % died_at)
	check(l.death_reason == "wall", "Todesursache Wand")


func _test_reverse_ignored() -> void:
	var l := _new_logic()
	check(not l.queue_direction(Vector2i.LEFT), "Umkehr wird ignoriert")
	check(l.queue_direction(Vector2i.UP), "Abbiegen erlaubt")
	check(not l.queue_direction(Vector2i.DOWN), "Umkehr relativ zur letzten eingereihten Richtung")


func _test_portal() -> void:
	var l := _new_logic([GameConfig.PORTAL])
	l.items.clear()
	for i in 20:
		l.step()
	check(l.alive, "Portal: kein Tod am Rand")
	check(l.head().x == posmod(4 + 20, 17), "Portal: Kopf auf der Gegenseite (x=%d)" % l.head().x)


func _test_self_collision_and_ghost() -> void:
	var l := _new_logic()
	l.items.clear()
	var y := 7
	l.body = [Vector2i(6, y), Vector2i(5, y), Vector2i(5, y + 1), Vector2i(6, y + 1), Vector2i(7, y + 1), Vector2i(7, y)]
	l.dir = Vector2i.DOWN
	l.step()
	check(not l.alive and l.death_reason == "self", "Selbstkollision")
	var g := _new_logic()
	g.items.clear()
	g.body = l.prev_body.duplicate()
	g.dir = Vector2i.DOWN
	g.effects[ItemDefs.GHOST] = 5.0
	g.step()
	check(g.alive, "Geist: keine Selbstkollision")


func _place(l: SnakeLogic, type: String) -> void:
	l.items.clear()
	l.items.append({"id": 99, "type": type, "pos": l.head() + l.dir, "prev_pos": l.head() + l.dir,
			"age": 0.0, "lifetime": 10.0})


func _test_items() -> void:
	var l := _new_logic()
	_place(l, ItemDefs.GOLD)
	l.step()
	check(l.score == ItemDefs.GOLD_POINTS, "Goldfrucht +5")
	l = _new_logic()
	_place(l, ItemDefs.CHILI)
	l.step()
	check(l.effects.has(ItemDefs.CHILI) and l.current_interval() < l.interval, "Chili beschleunigt")
	_place(l, ItemDefs.ICE)
	l.step()
	check(l.effects.has(ItemDefs.ICE) and not l.effects.has(ItemDefs.CHILI), "Eis hebt Chili auf")
	l = _new_logic()
	l.body = [Vector2i(8, 7), Vector2i(7, 7), Vector2i(6, 7), Vector2i(5, 7), Vector2i(4, 7), Vector2i(3, 7), Vector2i(2, 7)]
	_place(l, ItemDefs.SCISSORS)
	l.step()
	check(l.body.size() == 4, "Schere −3 (Länge %d)" % l.body.size())
	_place(l, ItemDefs.BOMB)
	l.score = 2
	l.step()
	check(l.body.size() == ItemDefs.MIN_LENGTH and l.score == 0, "Bombe: Mindestlänge, Punkte nicht negativ")
	check(l.alive, "Bombe ist kein Game Over")
	# Effekt läuft ab
	l = _new_logic()
	l.items.clear()
	l.effects[ItemDefs.GHOST] = 0.2
	var ended := false
	for i in 5:
		for ev in l.step():
			if ev["type"] == "effect_end":
				ended = true
	check(ended and not l.effects.has(ItemDefs.GHOST), "Effekt endet")


func _test_magnet() -> void:
	var l := _new_logic()
	l.items.clear()
	l.items.append({"id": 1, "type": ItemDefs.APPLE, "pos": Vector2i(5, 3), "prev_pos": Vector2i(5, 3), "age": 0.0, "lifetime": 0.0})
	l.effects[ItemDefs.MAGNET] = 8.0
	l.step()
	var p: Vector2i = l.items[0]["pos"]
	check(p.y == 4, "Magnet zieht Apfel heran (%s)" % p)


func _test_highscore_key() -> void:
	var c := GameConfig.new()
	check(c.highscore_key() == "classic|normal", "Schlüssel Klassisch")
	c.modes = [GameConfig.TURBO, GameConfig.PORTAL]
	c.speed = "fast"
	check(c.highscore_key() == "portal+turbo|fast", "Schlüssel sortiert (%s)" % c.highscore_key())
	c.modes = [GameConfig.MAZE]
	c.maze_index = 2
	check(c.mode_key() == "maze3", "Schlüssel Labyrinth-Karte")
	var back := GameConfig.from_dict(c.to_dict())
	check(back.mode_key() == c.mode_key() and back.speed == "fast", "to_dict/from_dict")


func _run_random_game(seed_value: int, modes: Array[String]) -> String:
	var l := _new_logic(modes, ItemDefs.SPECIALS.duplicate(), seed_value)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var dirs := [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
	for i in 2000:
		if rng.randf() < 0.3:
			l.queue_direction(dirs[rng.randi_range(0, 3)])
		l.step()
		if not l.is_running():
			break
	return "%d/%d/%d/%s" % [l.score, l.ticks, l.body.size(), l.head()]


func _test_determinism() -> void:
	var a := _run_random_game(7, [GameConfig.PORTAL, GameConfig.GROWING_WALL])
	var b := _run_random_game(7, [GameConfig.PORTAL, GameConfig.GROWING_WALL])
	check(a == b, "deterministisch bei gleichem Seed (%s / %s)" % [a, b])


func _test_fuzz() -> void:
	var combos: Array = [[], [GameConfig.PORTAL], [GameConfig.MAZE], [GameConfig.TURBO, GameConfig.TIME_ATTACK],
			[GameConfig.GROWING_WALL, GameConfig.PORTAL], GameConfig.MODES.duplicate()]
	var ok := true
	for i in 300:
		var modes: Array[String] = []
		modes.assign(combos[i % combos.size()])
		var r := _run_random_game(1000 + i, modes)
		if r.is_empty():
			ok = false
	check(ok, "300 Zufallspartien ohne Fehler")
	for m in MazeLibrary.COUNT:
		for g in GameConfig.GRID_ORDER:
			var walls := MazeLibrary.build(m, GameConfig.GRIDS[g])
			var cy := floori(GameConfig.GRIDS[g].y / 2.0)
			var clear := true
			for x in range(0, 9):
				if walls.has(Vector2i(x, cy)):
					clear = false
			check(clear and not walls.is_empty(), "Karte %d/%s: Startbereich frei" % [m, g])
