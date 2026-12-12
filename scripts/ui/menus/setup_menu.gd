extends Control
## Spiel-Setup: Modi frei kombinieren, Items an/aus, Tempo, Grid-Größe (ADR 0004).

var cfg: GameConfig
var _summary: Label
var _maze_option: OptionButton
var _speed_buttons: Dictionary = {}
var _grid_buttons: Dictionary = {}
var _start: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cfg = GameConfig.from_dict(GameSettings.last_config)
	add_child(MenuBackground.new())

	var outer := UiKit.centered_column(self, 10)
	outer.add_child(UiKit.title(tr("SETUP_TITLE"), 40))
	var panel := UiKit.panel(outer)
	var cols := UiKit.hbox(36)
	panel.add_child(cols)

	# --- Spalte 1: Modi ---
	var c1 := VBoxContainer.new()
	c1.add_theme_constant_override("separation", 8)
	cols.add_child(c1)
	c1.add_child(UiKit.label(tr("SETUP_MODES"), 26))
	c1.add_child(UiKit.label(tr("SETUP_MODES_HINT"), 16))
	for m in GameConfig.MODES:
		var b := UiKit.toggle(tr("MODE_" + m.to_upper()), cfg.has_mode(m), func(on: bool) -> void:
			cfg.toggle_mode(m, on)
			_refresh(), 280)
		b.tooltip_text = tr("MODE_" + m.to_upper() + "_DESC")
		c1.add_child(b)
		if m == GameConfig.MAZE:
			_maze_option = OptionButton.new()
			for i in MazeLibrary.COUNT:
				_maze_option.add_item("%s %d: %s" % [tr("SETUP_MAP"), i + 1, tr(MazeLibrary.name_key(i))], i)
			_maze_option.select(cfg.maze_index)
			_maze_option.item_selected.connect(func(idx: int) -> void:
				cfg.maze_index = idx
				_refresh())
			c1.add_child(_maze_option)

	# --- Spalte 2: Items ---
	var c2 := VBoxContainer.new()
	c2.add_theme_constant_override("separation", 8)
	cols.add_child(c2)
	c2.add_child(UiKit.label(tr("SETUP_ITEMS"), 26))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	c2.add_child(grid)
	for it in ItemDefs.SPECIALS:
		var row := UiKit.hbox(6)
		row.add_child(ItemIcon.new(it, 40))
		var b := UiKit.toggle(tr(ItemDefs.name_key(it)), it in cfg.items, func(on: bool) -> void:
			cfg.toggle_item(it, on)
			_refresh(), 170)
		b.tooltip_text = tr(ItemDefs.desc_key(it))
		row.add_child(b)
		grid.add_child(row)

	# --- Spalte 3: Tempo & Grid ---
	var c3 := VBoxContainer.new()
	c3.add_theme_constant_override("separation", 8)
	cols.add_child(c3)
	c3.add_child(UiKit.label(tr("SETUP_SPEED"), 26))
	var speed_group := ButtonGroup.new()
	for sp in GameConfig.SPEED_ORDER:
		var b := UiKit.toggle(tr("SPEED_" + sp.to_upper()), cfg.speed == sp, func(on: bool) -> void:
			if on:
				cfg.speed = sp
				_refresh(), 220)
		b.button_group = speed_group
		_speed_buttons[sp] = b
		c3.add_child(b)
	c3.add_child(UiKit.spacer(8))
	c3.add_child(UiKit.label(tr("SETUP_GRID"), 26))
	var grid_group := ButtonGroup.new()
	for g in GameConfig.GRID_ORDER:
		var gsize: Vector2i = GameConfig.GRIDS[g]
		var b := UiKit.toggle("%s (%d×%d)" % [tr("GRID_" + g.to_upper()), gsize.x, gsize.y], cfg.grid == g,
				func(on: bool) -> void:
					if on:
						cfg.grid = g
						_refresh(), 220)
		b.button_group = grid_group
		_grid_buttons[g] = b
		c3.add_child(b)

	# --- Fußzeile ---
	_summary = UiKit.label("", 22, HORIZONTAL_ALIGNMENT_CENTER)
	outer.add_child(_summary)
	var buttons := UiKit.hbox(20)
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_child(UiKit.button(tr("BACK"), func() -> void: SceneRouter.goto(SceneRouter.MAIN_MENU), 220))
	_start = UiKit.button(tr("SETUP_START"), _start_game, 260)
	buttons.add_child(_start)
	outer.add_child(buttons)
	_refresh()
	_start.grab_focus()


func _refresh() -> void:
	_maze_option.disabled = not cfg.has_mode(GameConfig.MAZE)
	_summary.text = "%s: %s   ·   %s: %d" % [tr("SETUP_MODE"), GameConfig.describe_mode_key(cfg.mode_key()),
			tr("SETUP_BEST"), SaveManager.best(cfg.highscore_key())]


func _start_game() -> void:
	GameSettings.last_config = cfg.to_dict()
	GameSettings.save()
	SceneRouter.goto(SceneRouter.GAME)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		SceneRouter.goto(SceneRouter.MAIN_MENU)
