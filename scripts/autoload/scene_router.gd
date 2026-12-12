extends Node
## Szenenwechsel mit Überblendung und globales UI-Theme.

const TITLE := "res://scenes/menus/title.tscn"
const MAIN_MENU := "res://scenes/menus/main_menu.tscn"
const SETUP := "res://scenes/menus/setup.tscn"
const SETTINGS := "res://scenes/menus/settings.tscn"
const HIGHSCORES := "res://scenes/menus/highscores.tscn"
const HELP := "res://scenes/menus/help.tscn"
const GAME := "res://scenes/game/game.tscn"

var _fade: ColorRect
var _busy := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_fade)
	apply_theme()
	GameSettings.changed.connect(func(key: String) -> void:
		if key == "color_scheme":
			apply_theme())


func apply_theme() -> void:
	get_tree().root.theme = UiKit.build_theme(GameSettings.scheme())
	RenderingServer.set_default_clear_color(GameSettings.scheme()["frame"])


func goto(path: String) -> void:
	if _busy:
		return
	_busy = true
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var t := create_tween()
	t.tween_property(_fade, "color:a", 1.0, 0.18)
	await t.finished
	get_tree().paused = false
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	t = create_tween()
	t.tween_property(_fade, "color:a", 0.0, 0.22)
	await t.finished
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false


func reload() -> void:
	goto(get_tree().current_scene.scene_file_path)
