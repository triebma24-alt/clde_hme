extends Control
## Einstellungen: Lautstärke, Sprache, Farbschema, Vollbild, Tastenbelegung.

const ACTIONS := ["move_up", "move_down", "move_left", "move_right", "pause"]

var _waiting_action := ""
var _waiting_slot := 0
var _waiting_button: Button
var _bind_buttons: Dictionary = {}
var _first: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(MenuBackground.new())
	var outer := UiKit.centered_column(self, 10)
	outer.add_child(UiKit.title(tr("SETTINGS_TITLE"), 40))
	var panel := UiKit.panel(outer)
	var cols := UiKit.hbox(48)
	panel.add_child(cols)

	# --- links: Audio & Anzeige ---
	var left := GridContainer.new()
	left.columns = 2
	left.add_theme_constant_override("h_separation", 18)
	left.add_theme_constant_override("v_separation", 14)
	cols.add_child(left)
	left.add_child(UiKit.label(tr("SETTINGS_MUSIC"), 22))
	var music := _slider(GameSettings.music_volume, "music_volume")
	_first = music
	left.add_child(music)
	left.add_child(UiKit.label(tr("SETTINGS_SFX"), 22))
	left.add_child(_slider(GameSettings.sfx_volume, "sfx_volume"))

	left.add_child(UiKit.label(tr("SETTINGS_TRACK"), 22))
	var track := OptionButton.new()
	for id in GameSettings.MUSIC_ORDER:
		track.add_item(tr("TRACK_" + id.to_upper()))
	track.select(GameSettings.MUSIC_ORDER.find(GameSettings.music_track))
	track.item_selected.connect(func(idx: int) -> void:
		GameSettings.set_value("music_track", GameSettings.MUSIC_ORDER[idx]))
	left.add_child(track)

	left.add_child(UiKit.label(tr("SETTINGS_LANGUAGE"), 22))
	var lang := OptionButton.new()
	lang.add_item("Deutsch")
	lang.add_item("English")
	lang.select(0 if GameSettings.language == "de" else 1)
	lang.item_selected.connect(func(idx: int) -> void:
		GameSettings.set_value("language", "de" if idx == 0 else "en")
		SceneRouter.reload())
	left.add_child(lang)

	left.add_child(UiKit.label(tr("SETTINGS_SCHEME"), 22))
	var scheme := OptionButton.new()
	for id in ColorSchemes.ORDER:
		scheme.add_item(tr("SCHEME_" + id.to_upper()))
	scheme.select(ColorSchemes.ORDER.find(GameSettings.color_scheme))
	scheme.item_selected.connect(func(idx: int) -> void:
		GameSettings.set_value("color_scheme", ColorSchemes.ORDER[idx])
		SceneRouter.reload())
	left.add_child(scheme)

	left.add_child(UiKit.label(tr("SETTINGS_DPAD"), 22))
	var dpad := CheckButton.new()
	dpad.button_pressed = GameSettings.show_dpad
	dpad.toggled.connect(func(on: bool) -> void: GameSettings.set_value("show_dpad", on))
	left.add_child(dpad)

	if not OS.has_feature("web") and not OS.has_feature("mobile"):
		left.add_child(UiKit.label(tr("SETTINGS_FULLSCREEN"), 22))
		var fs := CheckButton.new()
		fs.button_pressed = GameSettings.fullscreen
		fs.toggled.connect(func(on: bool) -> void: GameSettings.set_value("fullscreen", on))
		left.add_child(fs)

	# --- rechts: Steuerung ---
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	cols.add_child(right)
	right.add_child(UiKit.label(tr("SETTINGS_CONTROLS"), 26))
	var keys := GridContainer.new()
	keys.columns = 3
	keys.add_theme_constant_override("h_separation", 10)
	keys.add_theme_constant_override("v_separation", 8)
	right.add_child(keys)
	for action in ACTIONS:
		keys.add_child(UiKit.label(tr("ACTION_" + action.to_upper()), 22))
		for slot in 2:
			var b := Button.new()
			b.custom_minimum_size = Vector2(150, 46)
			b.pressed.connect(_begin_rebind.bind(action, slot, b))
			_bind_buttons[action + str(slot)] = b
			keys.add_child(b)
	_refresh_bindings()
	right.add_child(UiKit.label(tr("SETTINGS_CONTROLS_HINT"), 16))
	right.add_child(UiKit.button(tr("SETTINGS_RESET_KEYS"), func() -> void:
		GameSettings.reset_bindings()
		_refresh_bindings(), 300))
	right.add_child(UiKit.button(tr("SETTINGS_CLEAR_SCORES"), _confirm_clear_scores, 300))

	outer.add_child(UiKit.button(tr("BACK"), func() -> void: SceneRouter.goto(SceneRouter.MAIN_MENU), 260))
	_first.grab_focus()


func _slider(value: float, key: String) -> HSlider:
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = value
	s.custom_minimum_size = Vector2(260, 32)
	s.value_changed.connect(func(v: float) -> void: GameSettings.set_value(key, v))
	s.drag_ended.connect(func(_changed: bool) -> void: AudioManager.play("eat"))
	return s


func _refresh_bindings() -> void:
	for action in ACTIONS:
		for slot in 2:
			var list: Array = GameSettings.bindings[action]
			var code: int = int(list[slot]) if slot < list.size() else 0
			_bind_buttons[action + str(slot)].text = InputRouter.key_name(code)


func _begin_rebind(action: String, slot: int, b: Button) -> void:
	AudioManager.play("click")
	_waiting_action = action
	_waiting_slot = slot
	_waiting_button = b
	b.text = tr("SETTINGS_PRESS_KEY")


func _input(event: InputEvent) -> void:
	if _waiting_action.is_empty():
		return
	if event is InputEventKey and event.pressed and not event.is_echo():
		get_viewport().set_input_as_handled()
		var code: int = event.physical_keycode
		if code != KEY_ESCAPE or _waiting_action == "pause":
			GameSettings.set_binding(_waiting_action, _waiting_slot, code)
		_waiting_action = ""
		_refresh_bindings()


func _confirm_clear_scores() -> void:
	var dialog := ConfirmationDialog.new()
	dialog.dialog_text = tr("SETTINGS_CLEAR_CONFIRM")
	dialog.ok_button_text = tr("YES")
	dialog.cancel_button_text = tr("NO")
	dialog.confirmed.connect(func() -> void: SaveManager.clear_scores())
	add_child(dialog)
	dialog.popup_centered()


func _unhandled_input(event: InputEvent) -> void:
	if _waiting_action.is_empty() and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		SceneRouter.goto(SceneRouter.MAIN_MENU)
