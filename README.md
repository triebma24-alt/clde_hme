# Snake Garden

**Ein Arcade-Snake mit Biss** – ein moderner, polierter Snake-Klon in **Godot 4.8**, inspiriert von Google Snake Arcade,
aber mit eigenen Grafiken, Klängen und Namen. Entwickelt im Dialog mit Claude Code.

Version **1.0.0** · Plattformen: Web (HTML5), Windows, Linux, Android (Querformat)

![Titelbild von Snake Garden](docs/screenshots/v1.0-titel.png)

## Spielumfang

- **5 Modi, frei kombinierbar** (keiner gewählt = Klassisch):
  - **Portal**: Kein tödlicher Rand – raus am Rand, rein auf der Gegenseite.
  - **Labyrinth**: Hindernisse auf dem Spielfeld, 4 Karten: Säulen, Gänge, Kammern, Rahmen.
  - **Turbo**: Mit jedem Apfel wird die Schlange schneller.
  - **Zeitangriff**: So viele Punkte wie möglich in 60 Sekunden.
  - **Wachsende Mauer**: Jeder Apfel lässt einen Stein erscheinen.
- **8 Items**, einzeln an- und abschaltbar:

  | Item | Wirkung |
  |---|---|
  | Apfel | +1 Länge, +1 Punkt (immer aktiv) |
  | Goldfrucht | nur 5 s sichtbar, +5 Punkte |
  | Chili | 5 s schneller, doppelte Punkte |
  | Eiswürfel | 5 s langsamer |
  | Schere | Schlange −3 Glieder (mindestens 3) |
  | Magnet | 8 s: Äpfel in der Nähe kommen zum Kopf |
  | Geist | 5 s durch den eigenen Körper fahren |
  | Bombe | Falle: −2 Länge, −3 Punkte (kein Game Over) |

- **3 Tempi** (Gemütlich, Normal, Schnell) und **3 Spielfelder** (13×11, 17×15, 23×19).
- **Highscores** (Top 10) getrennt nach Modus-Kombination × Tempo.
- **Einstellungen**:
  - Lautstärke von Musik und Effekten.
  - Musikstück: 3 × CC0 oder der eingebaute Chiptune.
  - Sprache: Deutsch oder Englisch.
  - Farbschema: Garten, Neon oder Nacht.
  - Tastenbelegung.
  - Steuerkreuz am Bildschirm.

| Setup | Portal + Labyrinth (Neon) |
|---|---|
| ![Setup-Menü](docs/screenshots/v1.0-setup.png) | ![Portal und Labyrinth im Farbschema Neon](docs/screenshots/v1.0-neon.png) |
| **Zeitangriff (Nacht)** | **Turbo + Wachsende Mauer** |
| ![Zeitangriff im Farbschema Nacht](docs/screenshots/v1.0-nacht.png) | ![Turbo und Wachsende Mauer](docs/screenshots/v1.0-mauer.png) |

Gameplay-Video (78 s): [`docs/projektende/snake-garden-gameplay.mp4`](docs/projektende/snake-garden-gameplay.mp4)

## Steuerung

| Eingabe | Bewegen | Pause |
|---|---|---|
| Tastatur | Pfeiltasten oder WASD (in den Einstellungen änderbar) | P oder Esc |
| Gamepad | Steuerkreuz oder linker Stick | Start |
| Maus / Touch | neben den Kopf klicken/tippen oder wischen | Pause-Knopf oben rechts |
| Touchscreen | optionales Steuerkreuz am Bildschirm | Pause-Knopf oben rechts |

## Spielen

Die Builds landen in `build/` (nicht im Repository) und werden mit dem Export-Skript erzeugt (siehe unten).

| Plattform | Datei | Status |
|---|---|---|
| Web | `build/web/index.html` | getestet (lokaler Server, siehe unten) |
| Windows | `build/windows/SnakeGarden.exe` | getestet |
| Linux | `build/linux/SnakeGarden.x86_64` | erzeugt, **noch nicht getestet** |
| Android | `build/android/SnakeGarden.apk` (Debug-Signatur) | geprüft, **Gerätetest steht aus** |

Den Web-Build lokal starten (Node.js nötig):

```powershell
node tools/serve_web.js 8060
```

Danach im Browser `http://localhost:8060` öffnen.

Die APK auf ein per USB verbundenes Android-Gerät installieren:

```powershell
adb install build\android\SnakeGarden.apk
```

## Entwicklung

### Voraussetzungen

- [Godot 4.8 stable](https://godotengine.org/), dazu die passenden Export-Templates 4.8 für die Exporte.
- Für Android zusätzlich:
  - JDK 17 und Android-SDK (platform-tools, build-tools 36.1.0, platforms/android-36).
  - Beide Pfade werden in den Godot-Editoreinstellungen eingetragen.
- Optional:
  - Node.js für den Web-Testserver und die Dokument-Generatoren.
  - LibreOffice und ffmpeg für Transkript, Präsentation und Video.

Projekt öffnen: Godot starten und `project.godot` importieren, oder direkt:

```powershell
Godot_v4.8-stable_win64.exe --path . --editor
```

### Tests

Die Logik-Tests prüfen zusätzlich, ob alle Skripte kompilieren. Sie laufen headless in etwa 5 Sekunden:

```powershell
Godot_v4.8-stable_win64_console.exe --headless --path . res://tests/run_tests.tscn
```

Erwartete Ausgabe: `TESTS: 67 bestanden, 0 fehlgeschlagen`.

### Autopilot-Demo

`tests/demo_autoplay.tscn` spielt selbst. Das ist praktisch für Screenshots und Videos mit dem Movie Maker:

```powershell
Godot_v4.8-stable_win64_console.exe --path . res://tests/demo_autoplay.tscn --write-movie build/demo/f.png --fixed-fps 10 --quit-after 300 -- modes=portal,maze maze=2 scheme=neon seed=7
```

Weitere Optionen nach `--`:
- `speed`, `grid`, `lang`, `track`, `dpad`
- `scene=res://scenes/menus/setup.tscn` (zeigt statt einer Partie eine Menüszene)

### Exporte

Diesen Befehl in einer normalen PowerShell ausführen, solange der Godot-Editor **geschlossen** ist:

```powershell
& .\tools\export_all.ps1
```

Das Skript erzeugt Web (ohne Threads), Windows und Linux als Release sowie Android als Debug-APK. Alles landet in `build/`.

## Architektur

Die Spiellogik ist rasterbasiert und deterministisch. Sie ist strikt von der Darstellung getrennt ([ADR 0003](docs/adr/0003-architektur-logik-darstellung.md)):

- **`SnakeLogic`** (`RefCounted`) hält den gesamten Spielzustand. `step()` rückt genau einen Tick vor und liefert Ereignisse.
- **`Game`** taktet die Ticks und gibt den Views den vorherigen und den aktuellen Zustand plus den Interpolationsfaktor.
  Dadurch bewegt sich die Schlange flüssig.
- **Views** (`BoardView`, `ItemView`, `SnakeView`, `FxView`) zeichnen nur, alles per Code, ohne Bilddateien.
- **Modi** sind kombinierbare Flags in `GameConfig`, keine Unterklassen.
- **Autoloads**:

  | Autoload | Aufgabe |
  |---|---|
  | `GameSettings` | Einstellungen |
  | `SaveManager` | Speichern in `user://` |
  | `AudioManager` | Klangeffekte (synthetisiert) und Musik |
  | `InputRouter` | Tastatur, Maus, Touch und Gamepad |
  | `Loc` | Übersetzung Deutsch/Englisch |
  | `SceneRouter` | Szenenwechsel |

![Klassendiagramm](docs/projektende/snake-garden-klassendiagramm.svg)

### Projektstruktur

```
├── addons/godot_mcp_toolkit/   # MCP-Plugin für die Arbeit mit Claude Code (wird beim Export entfernt)
├── assets/                     # Musik (CC0), Launcher-Icons, CREDITS.md
├── scenes/                     # Menüs und Spielszene (Controls werden im Skript aufgebaut)
├── scripts/
│   ├── autoload/               # globale Dienste (Einstellungen, Speichern, Audio, Eingabe, Sprache, Szenen)
│   ├── game/                   # Logik, Konfiguration, Labyrinthe, Farbschemata, Views
│   ├── items/                  # Item-Definitionen
│   └── ui/                     # HUD, Menüs, UI-Bausteine, Steuerkreuz
├── tests/                      # Logik-Tests und Autopilot-Demo (nicht im Export)
├── tools/                      # Export-Skript, Web-Testserver, Icon-Generator, Projektende-Generatoren
└── docs/                       # ADRs, Sitzungsprotokoll, Screenshots, Abschlussdokumente
```

## Dokumentation

- [`CLAUDE.md`](CLAUDE.md): Setup, Architekturüberblick und Arbeitsregeln. Diese Datei ist der Einstieg für Claude-Code-Sitzungen.
- [`docs/adr/`](docs/adr/): Architekturentscheidungen.
  - 0002: Renderer und Web
  - 0003: Logik und Darstellung
  - 0004: Modi und Items
  - 0005: Speichern
  - 0006: Sprache und Assets
  - 0007: Plattformen
- [`docs/SESSION_LOG.md`](docs/SESSION_LOG.md): fortlaufendes Sitzungsprotokoll der Entwicklung.
- [`docs/projektende/`](docs/projektende/): Abschlussdokumente.

  | Dokument | Neu erzeugen mit |
  |---|---|
  | Sitzungstranskript (`.odt` + PDF) | `node tools/projektende/make_transcript.js` |
  | Präsentation (`.odp` mit eingebettetem Video + PDF) | `node tools/projektende/make_presentation.js` |
  | Klassendiagramm (SVG) | `node tools/projektende/class_diagram.js` |
  | Gameplay-Video | `bash tools/projektende/make_video.sh` |

## Ausblick

- **v1.x:** lokaler 2-Spieler-Modus (abwechselnd und gleichzeitig).
- **v2.x:** Online-Multiplayer über einen eigenen Server. Weil die Logik deterministisch ist, müssen nur Eingaben ausgetauscht werden.

## Credits

- **Grafik, Icons und Klangeffekte:** eigenes Werk. Alles wird per Code gezeichnet bzw. zur Laufzeit synthetisiert.
- **Musik:** drei CC0-Stücke von OpenGameArt.org, Details in [`assets/CREDITS.md`](assets/CREDITS.md):
  - „Flowerbed Fields“ und „Pixel Sprinter“ von Zane Little Music
  - „Happy Adventure“ von TinyWorlds
- **Schrift:** die Standardschrift von Godot.
- **Godot-MCP-Toolkit** (`addons/godot_mcp_toolkit/`): © NPGameDev, MIT-Lizenz. Es ist nur für die Entwicklung da und steckt nicht in den Exporten.
- Inspiriert von Google Snake Arcade. Es werden keine Grafiken, Klänge oder Namen von Google verwendet.
