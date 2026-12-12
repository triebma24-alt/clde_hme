extends Node
## Lokalisierung (ADR 0006): erzeugt aus UiStrings.TABLE zur Laufzeit Translation-Ressourcen.

const LANGUAGES := ["de", "en"]


func _ready() -> void:
	for i in LANGUAGES.size():
		var t := Translation.new()
		t.locale = LANGUAGES[i]
		for key in UiStrings.TABLE:
			t.add_message(key, UiStrings.TABLE[key][i])
		TranslationServer.add_translation(t)


## Systemsprache als Vorgabe: Deutsch, falls das System deutsch ist, sonst Englisch.
func default_language() -> String:
	return "de" if OS.get_locale_language() == "de" else "en"


func set_language(lang: String) -> void:
	TranslationServer.set_locale(lang if lang in LANGUAGES else default_language())
