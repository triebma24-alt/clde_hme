extends Control
## Highscore-Tabellen je Modus-Kombination × Tempo (ADR 0005).

var _mode_keys: Array = []
var _mode_option: OptionButton
var _speed := "normal"
var _speed_buttons: Dictionary = {}
var _table: GridContainer
var _empty: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(MenuBackground.new())
	var cfg := GameConfig.from_dict(GameSettings.last_config)
	_speed = cfg.speed

	# Alle Modus-Kombinationen mit Einträgen + aktuelle + Klassisch
	var seen := {"classic": true, cfg.mode_key(): true}
	for key: String in SaveManager.all_keys():
		seen[key.split("|")[0]] = true
	_mode_keys = seen.keys()
	_mode_keys.sort()

	var outer := UiKit.centered_column(self, 10)
	outer.add_child(UiKit.title(tr("SCORES_TITLE"), 40))
	var panel := UiKit.panel(outer)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var filter := UiKit.hbox(12)
	box.add_child(filter)
	_mode_option = OptionButton.new()
	_mode_option.custom_minimum_size = Vector2(420, 50)
	_mode_option.fit_to_longest_item = false
	for k in _mode_keys:
		_mode_option.add_item(GameConfig.describe_mode_key(k))
	_mode_option.select(_mode_keys.find(cfg.mode_key()))
	_mode_option.item_selected.connect(func(_i: int) -> void: _refresh())
	filter.add_child(_mode_option)
	var group := ButtonGroup.new()
	for sp in GameConfig.SPEED_ORDER:
		var b := UiKit.toggle(tr("SPEED_" + sp.to_upper()), sp == _speed, func(on: bool) -> void:
			if on:
				_speed = sp
				_refresh(), 150)
		b.button_group = group
		filter.add_child(b)

	_table = GridContainer.new()
	_table.columns = 5
	_table.add_theme_constant_override("h_separation", 40)
	_table.add_theme_constant_override("v_separation", 6)
	box.add_child(_table)
	_empty = UiKit.label(tr("SCORES_EMPTY"), 22, HORIZONTAL_ALIGNMENT_CENTER)
	box.add_child(_empty)

	var back := UiKit.button(tr("BACK"), func() -> void: SceneRouter.goto(SceneRouter.MAIN_MENU), 260)
	outer.add_child(back)
	_refresh()
	back.grab_focus()


func _refresh() -> void:
	for c in _table.get_children():
		c.queue_free()
	var key: String = _mode_keys[maxi(0, _mode_option.selected)] + "|" + _speed
	var list := SaveManager.get_scores(key)
	_empty.visible = list.is_empty()
	_table.visible = not list.is_empty()
	if list.is_empty():
		return
	for h in ["#", tr("SCORES_POINTS"), tr("SCORES_LENGTH"), tr("SCORES_GRID"), tr("SCORES_DATE")]:
		var l := UiKit.label(h, 20)
		l.modulate = Color(1, 1, 1, 0.7)
		_table.add_child(l)
	for i in list.size():
		var e: Dictionary = list[i]
		_table.add_child(UiKit.label(str(i + 1), 22))
		_table.add_child(UiKit.label(str(int(e.get("score", 0))), 22))
		_table.add_child(UiKit.label(str(int(e.get("length", 0))), 22))
		_table.add_child(UiKit.label(tr("GRID_" + str(e.get("grid", "medium")).to_upper()), 22))
		_table.add_child(UiKit.label(str(e.get("date", "")), 22))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		SceneRouter.goto(SceneRouter.MAIN_MENU)
