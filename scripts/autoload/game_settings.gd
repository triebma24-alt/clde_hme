extends Node
## Zentrale Einstellungen; wird über SaveManager in user://settings.cfg gespeichert.

signal changed(key: String)

const DEFAULT_BINDINGS := {
	"move_up": [KEY_UP, KEY_W],
	"move_down": [KEY_DOWN, KEY_S],
	"move_left": [KEY_LEFT, KEY_A],
	"move_right": [KEY_RIGHT, KEY_D],
	"pause": [KEY_P, KEY_ESCAPE],
}

var music_volume := 0.6
var sfx_volume := 0.8
var language := ""
var color_scheme := "garden"
## Musikstück: drei CC0-Stücke oder der generierte Chiptune-Loop (AudioManager).
const MUSIC_ORDER: Array[String] = ["flowerbed", "happy", "sprinter", "chiptune"]
var music_track := "flowerbed"
var fullscreen := false
## On-Screen-Steuerkreuz; Vorgabe: an, wenn das Gerät einen Touchscreen hat.
var show_dpad := false
var bindings: Dictionary = DEFAULT_BINDINGS.duplicate(true)
## Letzte Spielkonfiguration (GameConfig.to_dict()).
var last_config: Dictionary = {}


func _ready() -> void:
	var data := SaveManager.load_settings()
	music_volume = float(data.get("music_volume", music_volume))
	sfx_volume = float(data.get("sfx_volume", sfx_volume))
	language = str(data.get("language", ""))
	color_scheme = str(data.get("color_scheme", color_scheme))
	if not ColorSchemes.SCHEMES.has(color_scheme):
		color_scheme = "garden"
	music_track = str(data.get("music_track", music_track))
	if not MUSIC_ORDER.has(music_track):
		music_track = "flowerbed"
	fullscreen = bool(data.get("fullscreen", false))
	show_dpad = bool(data.get("show_dpad", DisplayServer.is_touchscreen_available()))
	last_config = data.get("last_config", {})
	var saved_bindings = data.get("bindings", {})
	if saved_bindings is Dictionary:
		for action in DEFAULT_BINDINGS:
			if saved_bindings.has(action) and saved_bindings[action] is Array:
				bindings[action] = saved_bindings[action]
	if language.is_empty():
		language = Loc.default_language()
	Loc.set_language(language)
	_apply_fullscreen()


func set_value(key: String, value: Variant) -> void:
	set(key, value)
	match key:
		"language":
			Loc.set_language(language)
		"fullscreen":
			_apply_fullscreen()
	save()
	changed.emit(key)


func set_binding(action: String, slot: int, keycode: int) -> void:
	var list: Array = bindings[action].duplicate()
	while list.size() <= slot:
		list.append(0)
	# Eine Taste darf nur einer Aktion zugeordnet sein.
	for other in bindings:
		var other_list: Array = bindings[other]
		for i in other_list.size():
			if other_list[i] == keycode:
				other_list[i] = 0
	list[slot] = keycode
	bindings[action] = list
	save()
	changed.emit("bindings")


func reset_bindings() -> void:
	bindings = DEFAULT_BINDINGS.duplicate(true)
	save()
	changed.emit("bindings")


func scheme() -> Dictionary:
	return ColorSchemes.get_scheme(color_scheme)


func save() -> void:
	SaveManager.save_settings({
		"music_volume": music_volume,
		"sfx_volume": sfx_volume,
		"language": language,
		"color_scheme": color_scheme,
		"music_track": music_track,
		"fullscreen": fullscreen,
		"show_dpad": show_dpad,
		"bindings": bindings,
		"last_config": last_config,
	})


func _apply_fullscreen() -> void:
	if OS.has_feature("web") or OS.has_feature("mobile"):
		return
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(mode)
