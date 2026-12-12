extends Node
## Übersetzt Tastatur, Gamepad, Maus und Touch in abstrakte Spiel-Aktionen.
## Zeigersteuerung: Tippen/Klicken relativ zum Schlangenkopf oder Wischen.

signal direction_requested(dir: Vector2i)
signal pause_requested

const ACTION_DIRS := {
	"move_up": Vector2i.UP,
	"move_down": Vector2i.DOWN,
	"move_left": Vector2i.LEFT,
	"move_right": Vector2i.RIGHT,
}
const SWIPE_MIN_PX := 36.0

## Vom Spiel gesetzt: liefert die Bildschirmposition des Kopfes (Vector2).
var head_screen_pos: Callable = Callable()
## Nur während einer laufenden Partie werden Zeiger-Eingaben ausgewertet.
var pointer_active := false

var _press_pos := Vector2.ZERO
var _pressing := false
var _swipe_used := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	apply_bindings()
	GameSettings.changed.connect(func(key: String) -> void:
		if key == "bindings":
			apply_bindings())


func apply_bindings() -> void:
	for action in GameSettings.DEFAULT_BINDINGS:
		if InputMap.has_action(action):
			InputMap.erase_action(action)
		InputMap.add_action(action, 0.5)
		for keycode in GameSettings.bindings[action]:
			if int(keycode) == 0:
				continue
			var ev := InputEventKey.new()
			ev.physical_keycode = int(keycode) as Key
			InputMap.action_add_event(action, ev)
	# Gamepad: Steuerkreuz + linker Stick, Start = Pause
	_add_joy_button("move_up", JOY_BUTTON_DPAD_UP)
	_add_joy_button("move_down", JOY_BUTTON_DPAD_DOWN)
	_add_joy_button("move_left", JOY_BUTTON_DPAD_LEFT)
	_add_joy_button("move_right", JOY_BUTTON_DPAD_RIGHT)
	_add_joy_axis("move_up", JOY_AXIS_LEFT_Y, -1.0)
	_add_joy_axis("move_down", JOY_AXIS_LEFT_Y, 1.0)
	_add_joy_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
	_add_joy_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
	_add_joy_button("pause", JOY_BUTTON_START)


func _add_joy_button(action: String, button: JoyButton) -> void:
	var ev := InputEventJoypadButton.new()
	ev.button_index = button
	InputMap.action_add_event(action, ev)


func _add_joy_axis(action: String, axis: JoyAxis, value: float) -> void:
	var ev := InputEventJoypadMotion.new()
	ev.axis = axis
	ev.axis_value = value
	InputMap.action_add_event(action, ev)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_echo():
		return
	for action in ACTION_DIRS:
		if event.is_action_pressed(action):
			direction_requested.emit(ACTION_DIRS[action])
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("pause"):
		pause_requested.emit()
		get_viewport().set_input_as_handled()
		return
	if pointer_active:
		_handle_pointer(event)


func _handle_pointer(event: InputEvent) -> void:
	# Touch wird von Godot als Maus emuliert (emulate_mouse_from_touch).
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_pressing = true
			_swipe_used = false
			_press_pos = event.position
		elif _pressing:
			_pressing = false
			if not _swipe_used:
				_tap(event.position)
	elif event is InputEventMouseMotion and _pressing and not _swipe_used:
		var d: Vector2 = event.position - _press_pos
		if d.length() >= SWIPE_MIN_PX:
			_swipe_used = true
			direction_requested.emit(_dominant(d))


func _tap(pos: Vector2) -> void:
	if not head_screen_pos.is_valid():
		return
	var head: Vector2 = head_screen_pos.call()
	var d := pos - head
	if d.length() < 8.0:
		return
	direction_requested.emit(_dominant(d))


static func _dominant(d: Vector2) -> Vector2i:
	if absf(d.x) >= absf(d.y):
		return Vector2i.RIGHT if d.x > 0.0 else Vector2i.LEFT
	return Vector2i.DOWN if d.y > 0.0 else Vector2i.UP


## Anzeigename einer Taste für das Einstellungsmenü.
static func key_name(keycode: int) -> String:
	if keycode == 0:
		return "—"
	return OS.get_keycode_string(keycode as Key)
