class_name SnakeLogic
extends RefCounted
## Deterministische Spiellogik (ADR 0003). Kein Node, keine Darstellung.
## step() rückt genau einen Tick vor und liefert Ereignisse als Dictionaries:
##   {type:"eat", item, pos, points, cut?}  {type:"die", reason}  {type:"spawn", item, pos}
##   {type:"expire", item, pos}  {type:"effect_end", item}  {type:"stone", pos}
##   {type:"portal"}  {type:"time_up"}  {type:"board_full"}

const NO_CELL := Vector2i(-1, -1)

var cfg: GameConfig
var size: Vector2i
var rng := RandomNumberGenerator.new()

## Körper, Kopf zuerst
var body: Array[Vector2i] = []
## Körper vor dem letzten Tick (für die Interpolation)
var prev_body: Array[Vector2i] = []
var dir := Vector2i.RIGHT
var dir_queue: Array[Vector2i] = []
var grow := 0

var walls: Dictionary = {}
var stones: Dictionary = {}
## {id, type, pos, prev_pos, age, lifetime}
var items: Array[Dictionary] = []
## Effekt-Item -> verbleibende Sekunden
var effects: Dictionary = {}

var score := 0
var apples_eaten := 0
var elapsed := 0.0
var ticks := 0
var interval := 0.12
var alive := true
var finished := false
var death_reason := ""

var _spawn_timer := 0.0
var _next_item_id := 1


func setup(config: GameConfig) -> void:
	cfg = config
	size = cfg.grid_size()
	interval = cfg.base_interval()
	rng.seed = cfg.rng_seed if cfg.rng_seed != 0 else randi()
	if cfg.has_mode(GameConfig.MAZE):
		walls = MazeLibrary.build(cfg.maze_index, size)
	var cy := floori(size.y / 2.0)
	body = [Vector2i(4, cy), Vector2i(3, cy), Vector2i(2, cy)]
	prev_body = body.duplicate()
	_spawn_item(ItemDefs.APPLE, Vector2i(floori(size.x * 0.75), cy))
	_spawn_timer = _next_spawn_delay()


func head() -> Vector2i:
	return body[0]


func is_running() -> bool:
	return alive and not finished


func time_left() -> float:
	return maxf(0.0, GameConfig.TIME_ATTACK_SECONDS - elapsed)


func current_interval() -> float:
	var i := interval
	if effects.has(ItemDefs.CHILI):
		i *= ItemDefs.CHILI_SPEED
	if effects.has(ItemDefs.ICE):
		i *= ItemDefs.ICE_SPEED
	return i


func points_multiplier() -> int:
	return 2 if effects.has(ItemDefs.CHILI) else 1


## Reiht eine Richtungsänderung ein (max. 3). Umkehr und Wiederholung werden ignoriert.
func queue_direction(d: Vector2i) -> bool:
	var last: Vector2i = dir_queue.back() if not dir_queue.is_empty() else dir
	if d == last or d == -last or dir_queue.size() >= 3:
		return false
	dir_queue.append(d)
	return true


func step() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if not is_running():
		return events
	var dt := current_interval()
	prev_body = body.duplicate()
	for it in items:
		it["prev_pos"] = it["pos"]
	if not dir_queue.is_empty():
		dir = dir_queue.pop_front()

	var next := body[0] + dir
	if cfg.has_mode(GameConfig.PORTAL):
		var wrapped := Vector2i(posmod(next.x, size.x), posmod(next.y, size.y))
		if wrapped != next:
			events.append({"type": "portal"})
		next = wrapped
	elif not in_bounds(next):
		return _die(events, "wall")
	if walls.has(next) or stones.has(next):
		return _die(events, "wall")
	if not effects.has(ItemDefs.GHOST):
		# Das Schwanzende rückt in diesem Tick weiter, außer die Schlange wächst.
		var limit := body.size() - (1 if grow == 0 else 0)
		for i in limit:
			if body[i] == next:
				return _die(events, "self")

	body.push_front(next)
	if grow > 0:
		grow -= 1
	else:
		body.pop_back()

	if effects.has(ItemDefs.MAGNET):
		_apply_magnet()
	for i in range(items.size() - 1, -1, -1):
		if items[i]["pos"] == next:
			var eaten: Dictionary = items[i]
			items.remove_at(i)
			_eat(eaten, events)

	elapsed += dt
	ticks += 1
	for e in effects.keys():
		effects[e] -= dt
		if effects[e] <= 0.0:
			effects.erase(e)
			events.append({"type": "effect_end", "item": e})
	for i in range(items.size() - 1, -1, -1):
		var it: Dictionary = items[i]
		it["age"] += dt
		if it["lifetime"] > 0.0 and it["age"] >= it["lifetime"]:
			items.remove_at(i)
			events.append({"type": "expire", "item": it["type"], "pos": it["pos"]})

	_spawn_timer -= dt
	if _spawn_timer <= 0.0:
		_spawn_timer = _next_spawn_delay()
		_try_spawn_special(events)
	if not _has_apple() and not finished:
		_spawn_item(ItemDefs.APPLE)
		if not _has_apple():
			finished = true
			events.append({"type": "board_full"})
	if cfg.has_mode(GameConfig.TIME_ATTACK) and elapsed >= GameConfig.TIME_ATTACK_SECONDS:
		finished = true
		events.append({"type": "time_up"})
	return events


func in_bounds(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < size.x and c.y < size.y


func is_free(c: Vector2i) -> bool:
	if not in_bounds(c) or walls.has(c) or stones.has(c) or c in body:
		return false
	for it in items:
		if it["pos"] == c:
			return false
	return true


## Position des nächstgelegenen Items (für den Blick der Augen), sonst NO_CELL.
func nearest_item() -> Vector2i:
	var best := NO_CELL
	var best_d := 1 << 30
	for it in items:
		var p: Vector2i = it["pos"]
		var d := absi(p.x - body[0].x) + absi(p.y - body[0].y)
		if d < best_d:
			best_d = d
			best = p
	return best


# --- intern --------------------------------------------------------------------

func _die(events: Array[Dictionary], reason: String) -> Array[Dictionary]:
	alive = false
	death_reason = reason
	body = prev_body.duplicate()
	events.append({"type": "die", "reason": reason})
	return events


func _eat(it: Dictionary, events: Array[Dictionary]) -> void:
	var t: String = it["type"]
	var mult := points_multiplier()
	var ev := {"type": "eat", "item": t, "pos": it["pos"], "points": 0}
	var points := 0
	match t:
		ItemDefs.APPLE:
			grow += 1
			points = mult
			apples_eaten += 1
			if cfg.has_mode(GameConfig.TURBO):
				interval = maxf(GameConfig.MIN_INTERVAL, interval * GameConfig.TURBO_FACTOR)
			if cfg.has_mode(GameConfig.GROWING_WALL):
				_add_stone(events)
			_spawn_item(ItemDefs.APPLE)
		ItemDefs.GOLD:
			grow += 1
			points = ItemDefs.GOLD_POINTS * mult
		ItemDefs.CHILI, ItemDefs.ICE, ItemDefs.MAGNET, ItemDefs.GHOST:
			if t == ItemDefs.CHILI:
				effects.erase(ItemDefs.ICE)
			elif t == ItemDefs.ICE:
				effects.erase(ItemDefs.CHILI)
			effects[t] = ItemDefs.effect_duration(t)
			points = 1
		ItemDefs.SCISSORS:
			ev["cut"] = _shrink(ItemDefs.SCISSORS_CUT)
			points = mult
		ItemDefs.BOMB:
			ev["cut"] = _shrink(ItemDefs.BOMB_CUT)
			points = -mini(score, ItemDefs.BOMB_PENALTY)
	score += points
	ev["points"] = points
	events.append(ev)


## Kürzt die Schlange um bis zu n Glieder (Mindestlänge bleibt). Liefert entfernte Zellen.
func _shrink(n: int) -> Array[Vector2i]:
	var removed: Array[Vector2i] = []
	while n > 0 and grow > 0:
		grow -= 1
		n -= 1
	while n > 0 and body.size() > ItemDefs.MIN_LENGTH:
		removed.append(body.pop_back())
		n -= 1
	return removed


func _add_stone(events: Array[Dictionary]) -> void:
	var c := _random_free_cell(4)
	if c != NO_CELL:
		stones[c] = true
		events.append({"type": "stone", "pos": c})


func _apply_magnet() -> void:
	var h := body[0]
	for it in items:
		if it["type"] != ItemDefs.APPLE and it["type"] != ItemDefs.GOLD:
			continue
		var p: Vector2i = it["pos"]
		var d := h - p
		var dist := maxi(absi(d.x), absi(d.y))
		if dist == 0 or dist > ItemDefs.MAGNET_RADIUS:
			continue
		var s := Vector2i(signi(d.x), 0) if absi(d.x) >= absi(d.y) else Vector2i(0, signi(d.y))
		var target := p + s
		if target == h or is_free(target):
			it["pos"] = target


func _has_apple() -> bool:
	for it in items:
		if it["type"] == ItemDefs.APPLE:
			return true
	return false


func _spawn_item(type: String, preferred: Vector2i = NO_CELL) -> Vector2i:
	var pos := preferred if preferred != NO_CELL and is_free(preferred) else _random_free_cell(2)
	if pos == NO_CELL:
		return NO_CELL
	items.append({
		"id": _next_item_id, "type": type, "pos": pos, "prev_pos": pos, "age": 0.0,
		"lifetime": 0.0 if type == ItemDefs.APPLE else ItemDefs.lifetime(type),
	})
	_next_item_id += 1
	return pos


func _try_spawn_special(events: Array[Dictionary]) -> void:
	if cfg.items.is_empty():
		return
	var specials := 0
	for it in items:
		if it["type"] != ItemDefs.APPLE:
			specials += 1
	if specials >= ItemDefs.MAX_SPECIALS:
		return
	var total := 0
	for t in cfg.items:
		total += int(ItemDefs.DATA[t]["weight"])
	var roll := rng.randi_range(1, total)
	for t in cfg.items:
		roll -= int(ItemDefs.DATA[t]["weight"])
		if roll <= 0:
			var p := _spawn_item(t)
			if p != NO_CELL:
				events.append({"type": "spawn", "item": t, "pos": p})
			return


func _random_free_cell(min_head_dist: int) -> Vector2i:
	var near: Array[Vector2i] = []
	var far: Array[Vector2i] = []
	var h := body[0]
	for y in size.y:
		for x in size.x:
			var c := Vector2i(x, y)
			if not is_free(c):
				continue
			if absi(c.x - h.x) + absi(c.y - h.y) >= min_head_dist:
				far.append(c)
			else:
				near.append(c)
	var pool := far if not far.is_empty() else near
	if pool.is_empty():
		return NO_CELL
	return pool[rng.randi_range(0, pool.size() - 1)]


func _next_spawn_delay() -> float:
	return rng.randf_range(ItemDefs.SPAWN_DELAY_MIN, ItemDefs.SPAWN_DELAY_MAX)
