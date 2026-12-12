extends Node2D
## Spiel-Szene: verbindet SnakeLogic (Ticks) mit den Views, dem HUD, Audio und Highscores.

enum State { READY, PLAYING, PAUSED, DYING, OVER }

const SOUND_FOR_ITEM := {
	ItemDefs.APPLE: "eat", ItemDefs.GOLD: "gold", ItemDefs.CHILI: "speed", ItemDefs.ICE: "slow",
	ItemDefs.SCISSORS: "snip", ItemDefs.MAGNET: "magnet", ItemDefs.GHOST: "ghost", ItemDefs.BOMB: "bomb",
}
const COLOR_FOR_ITEM := {
	ItemDefs.GOLD: Color("ffc93c"), ItemDefs.CHILI: Color("ff5a2a"), ItemDefs.ICE: Color("a8ecff"),
	ItemDefs.SCISSORS: Color("ff5c9a"), ItemDefs.MAGNET: Color("e2343a"), ItemDefs.GHOST: Color("f4f4ff"),
	ItemDefs.BOMB: Color("ffb020"),
}

var cfg: GameConfig
var logic: SnakeLogic
var state := State.READY
var scheme: Dictionary

var _acc := 0.0
var _interval := 0.12
var _cell := 32.0
var _origin := Vector2.ZERO
var _shake := 0.0
var _dying_time := 0.0
var _pause_from := State.READY

var _world: Node2D
var _board: BoardView
var _items: ItemView
var _snake: SnakeView
var _fx: FxView
var _hud: Hud


func _ready() -> void:
	cfg = GameConfig.from_dict(GameSettings.last_config)
	logic = SnakeLogic.new()
	logic.setup(cfg)
	_interval = logic.current_interval()
	scheme = GameSettings.scheme()

	_world = Node2D.new()
	add_child(_world)
	_board = BoardView.new()
	_items = ItemView.new()
	_snake = SnakeView.new()
	_fx = FxView.new()
	for v in [_board, _items, _snake]:
		v.logic = logic
		v.scheme = scheme
		_world.add_child(v)
	_world.add_child(_fx)

	_hud = Hud.new()
	add_child(_hud)
	_hud.build(cfg, SaveManager.best(cfg.highscore_key()))
	_hud.resume_pressed.connect(_resume)
	_hud.restart_pressed.connect(func() -> void: SceneRouter.goto(SceneRouter.GAME))
	_hud.menu_pressed.connect(func() -> void: SceneRouter.goto(SceneRouter.SETUP))
	_hud.pause_button_pressed.connect(_on_pause)

	get_viewport().size_changed.connect(_layout)
	_layout()

	InputRouter.direction_requested.connect(_on_direction)
	InputRouter.pause_requested.connect(_on_pause)
	InputRouter.head_screen_pos = func() -> Vector2:
		return _snake.get_global_transform_with_canvas() * _snake.head_pixel()
	InputRouter.pointer_active = true
	AudioManager.play_music()


func _exit_tree() -> void:
	InputRouter.pointer_active = false
	InputRouter.head_screen_pos = Callable()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and state == State.PLAYING:
		_on_pause()


func _layout() -> void:
	var vp := get_viewport_rect().size
	var top := Hud.BAR_HEIGHT + 24.0
	var margin := 28.0
	var side := margin
	if GameSettings.show_dpad:
		side = DPad.SIZE + 40.0 # Platz für das Steuerkreuz (symmetrisch)
	var avail := vp - Vector2(side * 2.0, top + margin)
	var s := Vector2(logic.size)
	_cell = floorf(minf(avail.x / s.x, avail.y / s.y))
	var board_px := s * _cell
	_origin = Vector2(roundf((vp.x - board_px.x) * 0.5), roundf(top + (avail.y - board_px.y) * 0.5))
	_world.position = _origin
	for v in [_board, _items, _snake]:
		v.cell = _cell
	_board.queue_redraw()


func _process(delta: float) -> void:
	match state:
		State.PLAYING:
			_acc += delta
			var guard := 0
			while _acc >= _interval and state == State.PLAYING and guard < 4:
				_acc -= _interval
				_handle_events(logic.step())
				_interval = logic.current_interval()
				guard += 1
			if guard >= 4:
				_acc = 0.0
		State.DYING:
			_dying_time += delta
			if _dying_time > 1.1:
				_game_over(logic.death_reason)
	var alpha := clampf(_acc / _interval, 0.0, 1.0) if state == State.PLAYING else (1.0 if state != State.READY else 0.0)
	_items.alpha = alpha
	_snake.alpha = alpha
	_snake.queue_redraw()
	_shake = maxf(0.0, _shake - delta * 2.5)
	_world.position = _origin + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake * _cell * 0.3
	_hud.update_state(logic, delta)


func _on_direction(d: Vector2i) -> void:
	match state:
		State.READY:
			logic.queue_direction(d)
			state = State.PLAYING
			_acc = 0.0
			_hud.show_ready(false)
			AudioManager.play("start")
		State.PLAYING:
			if logic.queue_direction(d):
				AudioManager.play("turn")


func _on_pause() -> void:
	match state:
		State.READY, State.PLAYING:
			_pause_from = state
			state = State.PAUSED
			_hud.show_pause(true)
		State.PAUSED:
			_resume()


func _resume() -> void:
	if state != State.PAUSED:
		return
	state = _pause_from
	_hud.show_pause(false)


func _cell_px(c: Vector2i) -> Vector2:
	return (Vector2(c) + Vector2(0.5, 0.5)) * _cell


func _handle_events(events: Array[Dictionary]) -> void:
	for ev in events:
		match ev["type"]:
			"eat":
				var item: String = ev["item"]
				var p := _cell_px(ev["pos"])
				var col: Color = COLOR_FOR_ITEM.get(item, scheme["apple"])
				_fx.burst(p, col, 14 if item == ItemDefs.APPLE else 22, 150.0, _cell * 0.12)
				var pts: int = ev["points"]
				if pts != 0:
					_fx.float_text(p, ("+%d" if pts > 0 else "%d") % pts,
							Color("ff6b5a") if pts < 0 else Color.WHITE, int(_cell * 0.7))
				AudioManager.play(SOUND_FOR_ITEM.get(item, "eat"), randf_range(0.95, 1.08))
				if item == ItemDefs.BOMB:
					_shake = 1.0
				for c: Vector2i in ev.get("cut", []):
					_fx.burst(_cell_px(c), scheme["snake"], 8, 120.0, _cell * 0.1)
			"die":
				state = State.DYING
				_dying_time = 0.0
				_shake = 1.2
				_snake.dead = true
				AudioManager.play("die")
				InputRouter.pointer_active = false
			"spawn":
				AudioManager.play("spawn")
			"expire":
				_fx.burst(_cell_px(ev["pos"]), Color(1, 1, 1, 0.8), 10, 90.0, _cell * 0.08)
				AudioManager.play("expire")
			"stone":
				_board.queue_redraw()
				_fx.burst(_cell_px(ev["pos"]), scheme["stone"], 10, 100.0, _cell * 0.1)
			"time_up", "board_full":
				_game_over(ev["type"])


func _game_over(reason: String) -> void:
	if state == State.OVER:
		return
	state = State.OVER
	InputRouter.pointer_active = false
	var key := cfg.highscore_key()
	var prev_best := SaveManager.best(key)
	SaveManager.submit(key, {
		"score": logic.score,
		"length": logic.body.size(),
		"grid": cfg.grid,
		"items": cfg.items.size(),
		"date": Time.get_date_string_from_system(),
	})
	var record := logic.score > prev_best and prev_best > 0
	var best := maxi(prev_best, logic.score)
	_hud.set_best(best)
	if record:
		AudioManager.play("record")
	_hud.show_game_over(logic.score, best, record, reason)
