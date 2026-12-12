class_name UiStrings
extends RefCounted
## Alle UI-Texte: KEY -> [Deutsch, English]. Neue Texte immer in beiden Sprachen ergänzen.

const TABLE := {
	# Allgemein
	"BACK": ["Zurück", "Back"],
	"YES": ["Ja", "Yes"],
	"NO": ["Nein", "No"],

	# Titel & Hauptmenü
	"TITLE_SUBTITLE": ["Ein Arcade-Snake mit Biss", "An arcade snake with bite"],
	"TITLE_PRESS": ["Drücke eine Taste oder tippe", "Press any key or tap"],
	"MENU_PLAY": ["Spielen", "Play"],
	"MENU_HIGHSCORES": ["Bestenliste", "High Scores"],
	"MENU_SETTINGS": ["Einstellungen", "Settings"],
	"MENU_QUIT": ["Beenden", "Quit"],
	"MENU_HELP": ["Anleitung", "How to play"],

	# Anleitung
	"HELP_TITLE": ["So wird gespielt", "How to play"],
	"HELP_ITEMS": ["Items", "Items"],
	"HELP_MODES": ["Modi (frei kombinierbar)", "Modes (combine freely)"],
	"HELP_CONTROLS": ["Steuerung", "Controls"],
	"HELP_CONTROLS_TEXT": ["Pfeiltasten oder WASD · Gamepad: Steuerkreuz/Stick · Maus/Touch: neben den Kopf tippen oder wischen · Touch-Steuerkreuz in den Einstellungen · P/Esc/Start = Pause",
			"Arrow keys or WASD · Gamepad: D-pad/stick · Mouse/touch: tap beside the head or swipe · Touch D-pad in settings · P/Esc/Start = pause"],

	# Setup
	"SETUP_TITLE": ["Neues Spiel", "New Game"],
	"SETUP_MODES": ["Modi", "Modes"],
	"SETUP_MODES_HINT": ["frei kombinierbar – keiner = Klassisch", "combine freely – none = Classic"],
	"SETUP_MAP": ["Karte", "Map"],
	"SETUP_ITEMS": ["Items", "Items"],
	"SETUP_SPEED": ["Tempo", "Speed"],
	"SETUP_GRID": ["Spielfeld", "Board"],
	"SETUP_START": ["Los geht's!", "Let's go!"],
	"SETUP_MODE": ["Modus", "Mode"],
	"SETUP_BEST": ["Rekord", "Best"],

	# Modi
	"MODE_CLASSIC": ["Klassisch", "Classic"],
	"MODE_PORTAL": ["Portal", "Portal"],
	"MODE_PORTAL_DESC": ["Keine tödlichen Wände – raus am Rand, rein auf der Gegenseite.",
			"No deadly walls – exit at one edge, enter at the opposite one."],
	"MODE_MAZE": ["Labyrinth", "Maze"],
	"MODE_MAZE_DESC": ["Hindernisse auf dem Spielfeld (4 Karten).", "Obstacles on the board (4 maps)."],
	"MODE_TURBO": ["Turbo", "Turbo"],
	"MODE_TURBO_DESC": ["Mit jedem Apfel wird die Schlange schneller.", "The snake speeds up with every apple."],
	"MODE_TIME_ATTACK": ["Zeitangriff", "Time Attack"],
	"MODE_TIME_ATTACK_DESC": ["So viele Punkte wie möglich in 60 Sekunden.", "Score as much as you can in 60 seconds."],
	"MODE_GROWING_WALL": ["Wachsende Mauer", "Growing Wall"],
	"MODE_GROWING_WALL_DESC": ["Jeder Apfel lässt einen Stein auf dem Feld erscheinen.",
			"Every apple makes a stone appear on the board."],

	# Labyrinth-Karten
	"MAZE_PILLARS": ["Säulen", "Pillars"],
	"MAZE_CORRIDORS": ["Gänge", "Corridors"],
	"MAZE_CHAMBERS": ["Kammern", "Chambers"],
	"MAZE_FRAME": ["Rahmen", "Frame"],

	# Items
	"ITEM_APPLE": ["Apfel", "Apple"],
	"ITEM_APPLE_DESC": ["+1 Länge, +1 Punkt", "+1 length, +1 point"],
	"ITEM_GOLD": ["Goldfrucht", "Golden Fruit"],
	"ITEM_GOLD_DESC": ["Nur 5 Sekunden sichtbar: +5 Punkte", "Visible for 5 seconds only: +5 points"],
	"ITEM_CHILI": ["Chili", "Chili"],
	"ITEM_CHILI_DESC": ["5 s schneller, doppelte Punkte", "5 s faster, double points"],
	"ITEM_ICE": ["Eiswürfel", "Ice Cube"],
	"ITEM_ICE_DESC": ["5 s langsamer", "5 s slower"],
	"ITEM_SCISSORS": ["Schere", "Scissors"],
	"ITEM_SCISSORS_DESC": ["Schlange wird um 3 Glieder kürzer", "Snake loses 3 segments"],
	"ITEM_MAGNET": ["Magnet", "Magnet"],
	"ITEM_MAGNET_DESC": ["8 s: Äpfel in der Nähe kommen zu dir", "8 s: nearby apples come to you"],
	"ITEM_GHOST": ["Geist", "Ghost"],
	"ITEM_GHOST_DESC": ["5 s durch den eigenen Körper fahren", "5 s: pass through your own body"],
	"ITEM_BOMB": ["Bombe", "Bomb"],
	"ITEM_BOMB_DESC": ["Falle! −2 Länge, −3 Punkte", "Trap! −2 length, −3 points"],

	# Tempo & Grid
	"SPEED_SLOW": ["Gemütlich", "Relaxed"],
	"SPEED_NORMAL": ["Normal", "Normal"],
	"SPEED_FAST": ["Schnell", "Fast"],
	"GRID_SMALL": ["Klein", "Small"],
	"GRID_MEDIUM": ["Mittel", "Medium"],
	"GRID_LARGE": ["Groß", "Large"],

	# HUD & Overlays
	"HUD_READY": ["Pfeiltaste, WASD, Wischen oder Tippen zum Starten",
			"Arrow keys, WASD, swipe or tap to start"],
	"PAUSE_TITLE": ["Pause", "Paused"],
	"PAUSE_RESUME": ["Weiter", "Resume"],
	"PAUSE_RESTART": ["Neustart", "Restart"],
	"PAUSE_MENU": ["Zum Menü", "Menu"],
	"OVER_TITLE": ["Game Over", "Game Over"],
	"OVER_TIME_UP": ["Zeit abgelaufen!", "Time's up!"],
	"OVER_FULL": ["Spielfeld voll – Wahnsinn!", "Board full – incredible!"],
	"OVER_REASON_WALL": ["Gegen ein Hindernis gekracht!", "Crashed into an obstacle!"],
	"OVER_REASON_SELF": ["In den eigenen Schwanz gebissen!", "Bit your own tail!"],
	"OVER_RECORD":["Neuer Rekord!", "New record!"],
	"OVER_RETRY": ["Nochmal", "Play again"],
	"OVER_MENU": ["Zum Menü", "Menu"],

	# Einstellungen
	"SETTINGS_TITLE": ["Einstellungen", "Settings"],
	"SETTINGS_MUSIC": ["Musik", "Music"],
	"SETTINGS_SFX": ["Effekte", "Sound effects"],
	"SETTINGS_LANGUAGE": ["Sprache", "Language"],
	"SETTINGS_SCHEME": ["Farbschema", "Color scheme"],
	"SETTINGS_FULLSCREEN": ["Vollbild", "Fullscreen"],
	"SETTINGS_DPAD": ["Touch-Steuerkreuz", "Touch D-pad"],
	"SETTINGS_TRACK": ["Musikstück", "Music track"],
	"TRACK_FLOWERBED": ["Blumenbeet (Zane Little)", "Flowerbed Fields (Zane Little)"],
	"TRACK_HAPPY": ["Fröhliches Abenteuer (TinyWorlds)", "Happy Adventure (TinyWorlds)"],
	"TRACK_SPRINTER": ["Pixel-Sprinter (Zane Little)", "Pixel Sprinter (Zane Little)"],
	"TRACK_CHIPTUNE": ["Garten-Chiptune (eigene)", "Garden chiptune (built-in)"],
	"SETTINGS_CONTROLS": ["Steuerung", "Controls"],
	"SETTINGS_CONTROLS_HINT": ["Taste anklicken, dann neue Taste drücken.\nGamepad: Steuerkreuz/Stick, Start = Pause.",
			"Click a key, then press the new key.\nGamepad: D-pad/stick, Start = pause."],
	"SETTINGS_RESET_KEYS": ["Standardtasten", "Default keys"],
	"SETTINGS_CLEAR_SCORES": ["Bestenliste löschen", "Clear high scores"],
	"SETTINGS_CLEAR_CONFIRM": ["Alle Highscores wirklich löschen?", "Really delete all high scores?"],
	"SETTINGS_PRESS_KEY": ["Taste…", "Key…"],
	"ACTION_MOVE_UP": ["Hoch", "Up"],
	"ACTION_MOVE_DOWN": ["Runter", "Down"],
	"ACTION_MOVE_LEFT": ["Links", "Left"],
	"ACTION_MOVE_RIGHT": ["Rechts", "Right"],
	"ACTION_PAUSE": ["Pause", "Pause"],
	"SCHEME_GARDEN": ["Garten (hell)", "Garden (light)"],
	"SCHEME_NEON": ["Neon", "Neon"],
	"SCHEME_NIGHT": ["Nacht (dunkel)", "Night (dark)"],

	# Bestenliste
	"SCORES_TITLE": ["Bestenliste", "High Scores"],
	"SCORES_EMPTY": ["Noch keine Einträge – leg los!", "No entries yet – go play!"],
	"SCORES_POINTS": ["Punkte", "Score"],
	"SCORES_LENGTH": ["Länge", "Length"],
	"SCORES_GRID": ["Feld", "Board"],
	"SCORES_DATE": ["Datum", "Date"],
}
