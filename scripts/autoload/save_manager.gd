extends Node
## Persistenz (ADR 0005): Einstellungen als ConfigFile, Highscores als JSON in user://.

const SETTINGS_PATH := "user://settings.cfg"
const SCORES_PATH := "user://highscores.json"
const MAX_ENTRIES := 10

## key ("modi|tempo") -> Array von {score, length, grid, items, date}
var highscores: Dictionary = {}


func _ready() -> void:
	_load_scores()


# --- Einstellungen ------------------------------------------------------------

func load_settings() -> Dictionary:
	var cfg := ConfigFile.new()
	var result := {}
	if cfg.load(SETTINGS_PATH) != OK:
		return result
	for key in cfg.get_section_keys("settings"):
		result[key] = cfg.get_value("settings", key)
	return result


func save_settings(values: Dictionary) -> void:
	var cfg := ConfigFile.new()
	for key in values:
		cfg.set_value("settings", key, values[key])
	var err := cfg.save(SETTINGS_PATH)
	if err != OK:
		push_warning("Einstellungen konnten nicht gespeichert werden: %s" % error_string(err))


# --- Highscores ---------------------------------------------------------------

func get_scores(key: String) -> Array:
	return highscores.get(key, [])


func best(key: String) -> int:
	var list := get_scores(key)
	return int(list[0]["score"]) if not list.is_empty() else 0


## Trägt einen Eintrag ein. Rückgabe: Rang (0-basiert) oder -1, wenn nicht in den Top 10.
func submit(key: String, entry: Dictionary) -> int:
	if int(entry.get("score", 0)) <= 0:
		return -1
	var list: Array = highscores.get(key, []).duplicate()
	var rank := list.size()
	for i in list.size():
		if int(entry["score"]) > int(list[i]["score"]):
			rank = i
			break
	if rank >= MAX_ENTRIES:
		return -1
	list.insert(rank, entry)
	if list.size() > MAX_ENTRIES:
		list.resize(MAX_ENTRIES)
	highscores[key] = list
	_save_scores()
	return rank


func all_keys() -> Array:
	var keys := highscores.keys()
	keys.sort()
	return keys


func clear_scores() -> void:
	highscores.clear()
	_save_scores()


func _load_scores() -> void:
	if not FileAccess.file_exists(SCORES_PATH):
		return
	var text := FileAccess.get_file_as_string(SCORES_PATH)
	var data = JSON.parse_string(text)
	if data is Dictionary:
		highscores = data
	else:
		push_warning("Highscore-Datei ist beschädigt und wird ignoriert.")


func _save_scores() -> void:
	var file := FileAccess.open(SCORES_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Highscores konnten nicht gespeichert werden.")
		return
	file.store_string(JSON.stringify(highscores, "\t"))
