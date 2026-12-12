# CLAUDE.md – „Snake Garden“ (Snake-Arcade-Projekt, Godot 4.8)

> Einstiegspunkt für jede neue Claude-Code-Sitzung (Büro: Windows, zu Hause: ggf. Linux).
> Stand: 2026-12-12 – **Projektphase: v1.0 in Entwicklung – v0.1 spielbar (alle Modi, Items, Menüs).**
> Arbeitstitel des Spiels: **Snake Garden** (eigener Name, jederzeit änderbar in `project.godot`).

## 1. Projektziel
Moderner, polierter Snake-Klon, *inspiriert* von Google Snake Arcade (eigene Grafiken, Sounds,
Namen – keine Übernahme fremder Assets). Plattformen: Web (HTML5), Windows, Linux, später Android (Querformat).

## 2. Setup-Besonderheiten

### Windows (Büro-Rechner)
| Komponente | Pfad |
|---|---|
| Godot 4.8 stable | `D:\Claude\THG\claude-projekt\godot\Godot_v4.8-stable_win64.exe` (+ `_console.exe`) |
| Git (portabel) | `D:\Claude\THG\claude-projekt\git\cmd\git.exe` |
| Node.js (portabel, für MCP) | `D:\Claude\THG\claude-projekt\nodejs\` |
| Projekt | `D:\Claude\THG\claude-projekt\spiel\` |
| Export-Templates 4.8 | `%APPDATA%\Godot\export_templates\4.8.stable\` |
| JDK 17 (Temurin 17.0.21.1) | `D:\Claude\THG\claude-projekt\jdk17\` |
| Android-SDK | `D:\Claude\THG\claude-projekt\android-sdk\` (cmdline-tools, platform-tools 37.0.3, build-tools 36.1.0, platforms/android-36) |
| LibreOffice 26.2.7 (administrativ entpackt) | `D:\Claude\THG\claude-projekt\libreoffice\program\soffice.com` – Profil: `…\libreoffice-profile\` |
| ffmpeg 9.1 (gyan.dev essentials) | `D:\Claude\THG\claude-projekt\ffmpeg\bin\` (`ffmpeg`, `ffprobe`) |

Android-Hinweise (2026-12-12):
- Pfade stehen in den **Godot-Editoreinstellungen** (Export → Android → Java/Android SDK Path), nicht im Projekt.
- `sdkmanager` ist veraltet: Jeder Aufruf entpackt die „Android CLI“ (~260 MB) nach `%USERPROFILE%\.android\bin` und `\cli`
  (außerhalb von `D:\`, bewusst dort belassen). Pakete nachinstallieren mit
  `android-cli.exe --no-metrics sdk --sdk=D:\Claude\THG\claude-projekt\android-sdk install <paket>` und `JAVA_HOME` auf `jdk17`.
- In `%USERPROFILE%\.android\` liegen auch `adbkey` und `analytics.settings` – nicht löschen.
- NDK/CMake nicht installiert (nur für Gradle-Builds/AAB nötig). Lizenz-Zustimmung (SDK License) gab der User selbst.

Git-Identität ist **nur lokal im Repo** gesetzt (`user.name=Max`, GitHub-noreply-Adresse).
Remote: `origin = https://github.com/triebma24-alt/clde_hme.git` (Anmeldung über Git Credential Manager).

### Linux (zu Hause)
- Godot 4.8 stable (gleiche Version!) installieren, Repo klonen, Export-Templates 4.8 installieren.
- Git-Identität lokal setzen: `git config user.name "Max"` und noreply-Adresse wie oben.
- `.mcp.json` enthält **Windows-Pfade** zu `npx.cmd`. Unter Linux lokal anpassen (nicht committen):
  `"command": "npx"` und den `env.PATH`-Eintrag entfernen.

### Godot-MCP-Toolkit
- Addon: `addons/godot_mcp_toolkit/` (v1.1.2), Server-Paket `@npgamedev/godot-mcp-server@1.1.2`.
- Editor-Plugin scannt Ports **6550–6560** und trägt sich in eine Registry ein; Autoload
  `MCPRuntimeServer` (Ports 6570–6585) für Laufzeit-Tests. Beim Export wird das Addon automatisch
  entfernt (Export-Stripping des Plugins).
- Claude Code muss **im Ordner `spiel/` gestartet** werden, damit `.mcp.json` geladen wird.
- Editor muss mit geöffnetem Projekt laufen (nicht nur der Projektmanager), sonst `CONNECT_FAILED`.

## 3. Architektur
Details in `docs/adr/`. Kernidee (ADR 0003): **Logik grid-basiert, getrennt von der Darstellung.**

```
           InputRouter (Tastatur/Maus/Touch/Gamepad → Richtung)
                 │ direction_requested(Vector2i)
                 ▼
Game (Node2D) ──step() je Tick──► SnakeLogic (RefCounted, deterministisch, Seed)
   │  prev/cur Zustand + alpha          │ Ereignisse (eat, die, spawn, effect …)
   ▼                                    ▼
BoardView · ItemView · SnakeView     AudioManager · HUD · SaveManager
(nur _draw, interpolieren)
```

| Autoload | Aufgabe |
|---|---|
| `GameSettings` | Lautstärken, Musikstück, Sprache, Farbschema, Tastenbelegung, letzte Spielkonfiguration |
| `SaveManager` | `user://settings.cfg`, `user://highscores.json` (ADR 0005) |
| `AudioManager` | Busse Master/Music/SFX, synthetisierte SFX, Musik (3 CC0-Stücke + generierter Loop) |
| `InputRouter` | InputMap-Aktionen, Klick relativ zum Kopf, Swipe, Gamepad |
| `Loc` | DE/EN-Übersetzungen zur Laufzeit (`strings.gd`) |
| `SceneRouter` | Szenenwechsel mit Überblendung, globales UI-Theme |
| `MCPRuntimeServer` | nur Entwicklung (Addon) |

Klassen (`class_name`): `GameConfig`, `SnakeLogic`, `ItemDefs`, `MazeLibrary`, `ColorSchemes`,
`UiKit` (UI-Bausteine), Views `BoardView`, `SnakeView`, `ItemView`, `Hud`.

**Modi = Flags** (`portal`, `maze`, `turbo`, `time_attack`, `growing_wall`), frei kombinierbar;
**Items** einzeln schaltbar (ADR 0004). Highscore-Schlüssel `modi|tempo` (ADR 0005).

## 4. Projektstruktur
```
spiel/
├── addons/godot_mcp_toolkit/   # MCP-Plugin (nicht verändern)
├── assets/{audio,fonts,icons}/ # Musik (CC0), Launcher-/Projekt-Icons + CREDITS.md
├── scenes/
│   ├── menus/                  # title, main_menu, setup, settings, highscores, help
│   └── game/game.tscn
├── scripts/
│   ├── autoload/               # game_settings, save_manager, audio_manager, input_router, loc, strings, scene_router
│   ├── logic/                  # snake_logic, game_config (reine Spiellogik, RefCounted)
│   ├── data/                   # item_defs, maze_library, color_schemes (statische Definitionen)
│   ├── game/                   # game (Spielszene), hud
│   │   └── views/              # board_view, snake_view, item_view, fx_view, item_painter
│   └── ui/                     # ui_kit, dpad, item_icon (Bausteine)
│       └── menus/              # Menüskripte + menu_background
├── tests/                      # run_tests, demo_autoplay (nicht im Export)
├── docs/adr/                   # Architecture Decision Records
├── docs/SESSION_LOG.md         # Fortlaufendes Sitzungsprotokoll
├── docs/readme/                # Banner, Gameplay-GIF, Social-Preview für README/GitHub
├── docs/screenshots/           # v1.0-Bilder (README); ältere Stände in archiv/
├── export_presets.cfg          # Web (ohne Threads), Windows, Linux, Android (APK, Debug-Signatur)
├── tools/
│   ├── build/                  # export_all.ps1, serve_web.js
│   ├── icons/                  # icon_maker.tscn (Icons neu erzeugen)
│   └── projektende/            # Transkript, Präsentation, Klassendiagramm, Video
└── CLAUDE.md
```
Menüs bauen ihre Controls im Skript (`UiKit`), die `.tscn` enthalten nur den Wurzelknoten –
so bleiben Szenen diff-freundlich und von Claude gut wartbar.

## 5. Arbeitsregeln für Claude
- Jede Sitzung: `docs/SESSION_LOG.md` fortführen (`> **USER:**` / `` `CMD:` `` / `**CLAUDE:**` getrennt).
- Größere Entscheidungen als ADR in `docs/adr/NNNN-titel.md` festhalten.
- Neue UI-Texte immer in **beiden** Sprachen in `scripts/autoload/strings.gd`.
- Keine Signatur-Keystores oder Passwörter committen. Downloads (z. B. Musik) nur nach OK des Users.
- Commits nur auf Wunsch des Users.

## 6. Roadmap
- **v1.0:** Einzelspieler, 5 kombinierbare Modi (+4 Labyrinth-Maps), 8 Items, 3 Tempi, 3 Grids,
  Menüs, Einstellungen (Lautstärke, Sprache, Farbschema, Tastenbelegung), Highscores je Modus×Tempo,
  SFX/Musik, Exporte Web/Windows/Linux, danach Android.
- **v1.x (später, NICHT in v1.0):** Lokaler 2-Spieler-Modus (abwechselnd + gleichzeitig).
- **v2.x (später):** Online-Multiplayer über vorhandenen eigenen Server (anderes Projekt).
- **Projektende:** Sitzungs-Transkript `.odt`, Präsentation `.odp` (Screenshots, Klassendiagramme,
  ADR-Auszüge, Gameplay-Video via Movie-Maker + ffmpeg nach OK).

## 7. Offene Punkte
- CC0-Musik: 3 Stücke eingebunden (assets/CREDITS.md), wählbar unter Einstellungen → Musikstück.
- Android: Toolchain eingerichtet (Abschnitt 2), Debug-APK exportiert (2026-12-12), Gerätetest steht aus – bewusst bis zu einem echten Gerät verschoben (kein Emulator); On-Screen-Steuerkreuz ist fertig (Einstellung `show_dpad`, Vorgabe = Touchscreen vorhanden).
- Exporte: `tools/build/export_all.ps1` (nur bei geschlossenem Editor) → `build/`; Web lokal testen mit
  `node tools/build/serve_web.js` → http://localhost:8060. **Linux-Build: ungetestet** (kein Linux-Rechner verfügbar; nur erzeugt).
- Projektende (`docs/projektende/`): Transkript `.odt` aus `docs/SESSION_LOG.md` (`node tools/projektende/make_transcript.js` → `.odt` + Kontroll-PDF;
  Seiten als PNG prüfen: `libreoffice\program\python.exe -I tools/projektende/render_pages.py <pdf> <ordner>`), Präsentation `.odp`,
  Gameplay-Video `.mp4` (`bash tools/projektende/make_video.sh`); Klassendiagramm `node tools/projektende/class_diagram.js`;
  Präsentation `node tools/projektende/make_presentation.js` (schreibt die `.odp` als ZIP mit eingebettetem Video + Kontroll-PDF);
  Exporte in `build/` am 2026-12-12 aus Version 1.0.0 neu erzeugt (APK versionName 1.0.0). LibreOffice headless immer mit
  `-env:UserInstallation=file:///D:/Claude/THG/claude-projekt/libreoffice-profile` (portables Profil); Schriften liegen in
  `libreoffice\share\fonts\truetype\` (aus dem MSI-Ordner `Fonts\` kopiert, nicht in Windows installiert).

## 8. Tests, Demo & Screenshots
- **Logik-Tests + Kompilierprüfung aller Skripte** (headless, ~5 s):
  `Godot_v4.8-stable_win64_console.exe --headless --path . res://tests/run_tests.tscn` → „TESTS: n bestanden, 0 fehlgeschlagen“.
  (Als Szene starten, nicht mit `--script` – sonst fehlen die Autoloads.)
- **Autopilot-Demo** `tests/demo_autoplay.tscn` (Optionen nach `--`: `modes=portal,maze maze=1..4 speed=… grid=… scheme=… seed=…`
  oder `scene=res://scenes/menus/setup.tscn`). Mit `--write-movie <pfad>/f.png --fixed-fps 10 --quit-after N`
  entstehen Einzelbilder (Screenshots/Video fürs Projektende). Ablage ausgewählter Bilder: `docs/screenshots/`.
- `tests/` ist vom Export ausgeschlossen (`exclude_filter`).
- **Regel: Solange der Godot-Editor läuft, Godot aus der Claude-App nur mit `GODOT_MCP_RUNTIME=0` starten**
  (z. B. `GODOT_MCP_RUNTIME=0 Godot_…_console.exe --headless --path . res://tests/run_tests.tscn`) und **keine**
  Editor-/Import-/Export-Läufe (`--editor`, `--import`, `--export-*`). Grund: Aus der Claude-Desktop-App
  gestartete Prozesse (auch der MCP-Server) sehen unter `%APPDATA%` eine **app-eigene Dateikopie**. Jeder
  Godot-Lauf mit aktivem MCP-Addon (Editor-Modus oder Autoload `MCPRuntimeServer`) schreibt dort eine eigene
  `%APPDATA%\godot-mcp-toolkit\projects.json`, die die echte Datei des Editors verdeckt → MCP meldet
  `AUTH_FAILED: no registry entry`. `GODOT_MCP_RUNTIME=0` hält einen Spiellauf aus der Registry heraus.
  Exporte: im Editor (Projekt → Exportieren) oder bei **geschlossenem** Editor per Kommandozeile.
- Behebung, falls es doch passiert: die App-Kopie `projects.json` umbenennen (nur nach OK des Users;
  2026-12-12 als `projects.json.app-copy-backup` geschehen), danach ist die echte Datei wieder sichtbar.

## 9. Android-Export
- Preset „Android“: Paket `io.github.triebma24alt.snakegarden` (nach Veröffentlichung unveränderlich), APK aus fertiger
  Vorlage (kein Gradle), arm64-v8a + armeabi-v7a, Vollbild (immersive), Querformat über `display/window/handheld/orientation=4`.
- Signatur: Debug-Keystore des Editors (`%APPDATA%\Godot\keystores\debug.keystore`, Alias `androiddebugkey`) – nichts im Repo.
  Release-Keystore erst für Play Store (AAB braucht Gradle + NDK), niemals committen.
- Icons: `assets/icons/` (192 px Haupticon, 432 px adaptiv Vorder-/Hintergrund/monochrom, 512 px Projekt-Icon),
  erzeugt mit `Godot_…_console.exe --path . res://tools/icons/icon_maker.tscn` (nicht headless; bei offenem Editor `GODOT_MCP_RUNTIME=0`).
- Projekteinstellung `rendering/textures/vram_compression/import_etc2_astc=true` ist Pflicht für Android.
- CLI-Export nur im Terminal-Panel/normaler PowerShell (echte `%APPDATA%`-Editoreinstellungen), z. B. `tools/build/export_all.ps1`.
- Wird `export_presets.cfg` außerhalb des Editors geändert, Editor vor dem Öffnen des Export-Dialogs neu starten –
  sonst überschreibt er die Datei mit seinem alten Stand.
