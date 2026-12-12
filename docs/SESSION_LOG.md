# Sitzungsprotokoll

Format je Eintrag (für die spätere `.odt`-Erzeugung maschinell auswertbar):
- `> **USER:**` – Eingaben des Users (zitiert/zusammengefasst)
- `` `CMD:` `` – ausgeführte Kommandos und MCP-Aufrufe
- `**CLAUDE:**` – Überlegungen, Entscheidungen, Aktionen

---

## Sitzung 1 – 2026-12-12 – Setup & Konzeptklärung

### 1.1 Auftrag
> **USER:** Projektstart Snake-Klon (inspiriert von Google Snake Arcade) in Godot 4.8 im Ordner
> `spiel\`. Schritte: (1) 36 Godot-MCP-Tools prüfen, (2) Git mit lokalem Git einrichten und mit
> `https://github.com/triebma24-alt/clde_hme` verknüpfen, (3) Stopp vor dem Programmieren:
> Anforderungen analysieren, fehlende Export-Templates/Tools (Web, Android) prüfen, Rückfragen
> stellen. Anforderungen: Web/Windows/Linux (Tastatur, Maus) + Android quer (Swipe, D-Pad,
> Gamepad); flüssige interpolierte Schlange, Augen folgen dem Ziel, Titelbild, SFX + Musik;
> mehrere Item-Arten und Modi/Maps; Einstellungen, Highscores je Modus; Roadmap: lokaler
> 2-Spieler- und Online-Modus (nicht bauen); CLAUDE.md + ADRs; dieses Protokoll; am Ende
> `.odt`-Transkript und `.odp`-Präsentation.

### 1.2 MCP-Prüfung
`CMD:` ToolSearch „godot" → keine Treffer
`CMD:` Lesen von `.mcp.json`, `project.godot`, `addons/`
`CMD:` `Test-NetConnection 127.0.0.1 -Port 6550` → **True**

**CLAUDE:** Der Godot-Editor mit Plugin läuft (Port 6550 offen), aber die MCP-Tools sind in
dieser Claude-Sitzung **nicht geladen**. Ursache: Die Sitzung wurde in `D:\Claude` gestartet;
die projektbezogene `.mcp.json` liegt in `spiel\` und wird daher nicht eingelesen. Lösung: neue
Sitzung mit Arbeitsordner `spiel\` starten (und `.mcp.json`-Server beim ersten Start freigeben).

### 1.3 Git
`CMD:` `git init -b main`
`CMD:` `git remote add origin https://github.com/triebma24-alt/clde_hme.git`
`CMD:` `git config core.autocrlf false` (Zeilenenden über `.gitattributes`)
`CMD:` `git ls-remote origin` → erreichbar, Repository leer

**CLAUDE:** Keine globale Git-Identität (`~/.gitconfig` fehlt) → für den ersten Commit werden
Name/E-Mail benötigt. Push erfordert Anmeldung über Git Credential Manager (Browser).
Angelegt: `.gitignore` (erweitert), `.gitattributes`, `CLAUDE.md`, `docs/adr/0000-vorlage.md`,
`docs/adr/0001-adrs-verwenden.md`, dieses Protokoll.

### 1.4 Export-Voraussetzungen
`CMD:` Prüfung `%APPDATA%\Godot\export_templates`, `editor_settings-4.8.tres`, JDK, Android-SDK,
LibreOffice/OpenOffice, ffmpeg, Python

**CLAUDE:** Befund:
- Export-Templates 4.8: **fehlen komplett** (betrifft Web, Windows, Linux, Android).
- Android: JDK 17 und Android-SDK **fehlen** (in den Editor-Settings vorkonfigurierte Pfade
  `%APPDATA%\Godot\java-sdk-17` bzw. `android-sdk` existieren nicht), Debug-Keystore fehlt.
- Web: nur Templates nötig; zum lokalen Testen ein HTTP-Server (Godot-Editor „Remote Debug im
  Browser" genügt). Für Threads-Variante wären COOP/COEP-Header nötig → Empfehlung: Single-Thread-Export.
- Projektende: LibreOffice/OpenOffice, ffmpeg und Python **nicht installiert** (für `.odt`/`.odp`
  und Videoschnitt später nötig bzw. hilfreich).
- `project.godot` enthält BOM-Artefakt-Zeile `"Ã¯Â»Â¿config_version"=5`.

### 1.5 Rückfragen an den User
Siehe Chat-Antwort Sitzung 1 – Antworten werden hier nachgetragen.

---

## Sitzung 2 – 2026-12-12 – Neustart im Ordner `spiel\`, Status & Rückfragen

### 2.1 Auftrag
> **USER:** Gleicher Auftrag wie 1.1, jetzt mit Arbeitsordner `spiel\`: MCP-Tools prüfen,
> Git-Remote einrichten, Export-Voraussetzungen prüfen, Rückfragen vor dem Programmieren stellen.

### 2.2 MCP-Prüfung
`CMD:` ToolSearch „godot" → **36 Tools** `mcp__godot-mcp-toolkit__*` geladen (inkl. `discover_tools` für Zusatzgruppen)
`CMD:` `project_get_settings` → `CONNECT_FAILED` (ECONNREFUSED 127.0.0.1:6550)
`CMD:` `Get-Process` / `Get-NetTCPConnection` → nur Fenster „Godot Engine - Projektmanager“, kein Listen-Port

**CLAUDE:** MCP-Server ist jetzt angebunden. Der Editor mit geöffnetem Projekt läuft aber nicht
(nur Projektmanager) → Plugin lauscht nicht. User muss das Projekt `spiel` im Editor öffnen.

### 2.3 Git
`CMD:` `git remote -v` → `origin` = `https://github.com/triebma24-alt/clde_hme.git` (aus Sitzung 1)
`CMD:` `git ls-remote origin` → erreichbar, leer; `credential.helper=manager`
`CMD:` `sed` – BOM-Artefaktzeile aus `project.godot` entfernt (Editor war geschlossen); `git add`

**CLAUDE:** Initialer Stand ist gestaged, aber noch kein Commit (Git-Identität fehlt, Commit nur
auf Wunsch des Users). Push öffnet beim ersten Mal die Browser-Anmeldung des Git Credential Managers.

### 2.4 Export-Voraussetzungen (Nachprüfung)
`CMD:` `%APPDATA%\Godot\export_templates` → Ordner vorhanden, **leer**; `JAVA_HOME`/`ANDROID_HOME` leer, kein `java`

**CLAUDE:** Unverändert zu 1.4. Zusätzlich: `project.godot` nutzt Renderer **Forward+** – der
Web-Export unterstützt nur **Compatibility** (OpenGL/WebGL2) → Umstellung empfohlen (Rückfrage).

### 2.5 Rückfragen
Siehe Chat-Antwort Sitzung 2 – Antworten werden hier nachgetragen.

### 2.6 Antworten des Users
> **USER:** Projekt ist im Editor geöffnet, Export-Templates werden heruntergeladen.
> (1) Git nur lokal: Name „Max“, E-Mail `traubma24@…` oder GitHub-noreply; danach Commit + Push.
> (2) Compatibility-Renderer + Web ohne Threads als ADR. (3) Android später, nach Web/Win/Linux;
> dann JDK 17 + SDK portabel. (4) Alle 8 Items; Bombe nur moderater Abzug. (5) Alle Modi,
> Labyrinth mit 4 Maps, Modi + Items frei kombinierbar. (6) 3 Tempi, 3 Grids; Highscores nach
> Modus × Tempo, Grid als Info. (7) Hell-grünes Schachbrett als Standard, umschaltbar (Neon/Dunkel);
> CC0-Musik erlaubt, SFX per Code. (8) DE/EN umschaltbar. (9) Klick/Tap relativ zum Kopf + Wischen.
> (10) Movie-Maker + ffmpeg am Ende nach OK. → Entscheidungen festhalten, Commit/Push, loslegen.

### 2.7 Umsetzung Dokumentation & Git
`CMD:` `curl https://api.github.com/users/triebma24-alt` → ID für noreply-Adresse
`CMD:` `git config user.name "Max"`; `git config user.email "<id>+triebma24-alt@users.noreply.github.com"`
`CMD:` ADRs 0002–0007 angelegt, `CLAUDE.md` neu gefasst

**CLAUDE:** Für das öffentliche Repo die **noreply-Adresse** gewählt (schützt die private E-Mail,
Commits werden trotzdem dem GitHub-Konto zugeordnet). Modi als kombinierbare Flags umgesetzt
(„keiner gewählt = Klassisch“) – entspricht dem Mix-Gedanken von Google Snake ohne Klassenexplosion.
Arbeitstitel „Snake Garden“ (eigener Name).

### 2.8 Commit & Push
`CMD:` `git commit` → `1f56afd Initialer Projektstand …`
`CMD:` `git push -u origin main` (im Hintergrund; Browser-Anmeldung über Git Credential Manager) → erfolgreich

### 2.9 MCP-Verbindung
`CMD:` `project_get_settings` → `AUTH_FAILED: no registry entry for D:\Claude\THG\claude-projekt\spiel`
`CMD:` Registry gelesen (`%APPDATA%\godot-mcp-toolkit\entries\*.json`): Eintrag für Port 6550 vorhanden, `projects.json` leer

**CLAUDE:** Der MCP-Server findet den Editor trotz Registry-Eintrag nicht. Statt weiter zu suchen,
habe ich über die Godot-Kommandozeile geprüft (headless Tests, Movie-Maker-Screenshots). Der
headless Import-Lauf hat den Registry-Eintrag zusätzlich überschrieben → Editor-Neustart nötig
(ohnehin wegen Renderer-Wechsel).

### 2.10 Aufbau v0.1
`CMD:` `project.godot` (Name „Snake Garden“, Main-Scene, 1280×720 `canvas_items`/`expand`, Querformat,
Compatibility-Renderer, Autoloads), `export_presets.cfg` (Web ohne Threads, Windows, Linux)
`CMD:` Skripte geschrieben: Autoloads `SaveManager`, `Loc`+`UiStrings`, `GameSettings`, `AudioManager`,
`InputRouter`, `SceneRouter`; Spiel `GameConfig`, `SnakeLogic`, `MazeLibrary`, `ItemDefs`, `ItemPainter`,
`ColorSchemes`, `BoardView`, `SnakeView`, `ItemView`, `FxView`, `game.gd`; UI `UiKit`, `Hud`, `ItemIcon`,
`MenuBackground`, Titel/Hauptmenü/Setup/Einstellungen/Bestenliste; Szenen unter `scenes/`
`CMD:` `Godot_console --headless --path . --import` → 2 Parse-Fehler (leeres Const-Array indiziert,
untypisierte Variable) → behoben
`CMD:` `tests/run_tests.gd` (65 Prüfungen: Kompilierung aller Skripte, Wand-/Selbstkollision, Umkehr,
Portal, alle Items, Magnet, Effektablauf, Highscore-Schlüssel, Determinismus, 300 Zufallspartien,
Labyrinth-Startbereich) → **65/65 bestanden**
`CMD:` `tests/demo_autoplay.tscn --write-movie … --fixed-fps 10` → Screenshots von Spiel und Menüs

**CLAUDE:** Gefundene und behobene Probleme anhand der Screenshots:
- Autopilot kreiste (ungekappte Flutfüllung überwog Abstand) → Fläche gekappt.
- Globales Theme wirkte nicht im HUD (CanvasLayer unterbricht Theme-Vererbung) → Theme am HUD-Root gesetzt.
- Schlange schnitt Ecken diagonal (Interpolation je Segment) → Körper folgt exakt den Rasterzellen,
  nur Kopf und Schwanzende gleiten.
- Menü-Hintergrund hatte Größe 0 (`set_anchors_preset` ohne Offsets) → `set_anchors_and_offsets_preset`.
- Setup-/Einstellungsmenü zu hoch für 720 px → kompakter.
Screenshots unter `docs/screenshots/`. Musik ist ein generierter Platzhalter-Loop (CC0-Download
braucht OK je Datei).

### 2.11 Commit, Push, MCP-Diagnose
> **USER:** Änderungen committen; danach pushen; Editor ist neu gestartet.
`CMD:` `git commit` → `7be9039 v0.1: spielbares Grundgerüst von Snake Garden`; `git push origin main` → ok
`CMD:` `project_get_settings` → weiterhin `AUTH_FAILED: no registry entry`
`CMD:` Server-Code gelesen (`registry.js`: liest `%APPDATA%\godot-mcp-toolkit\projects.json` → `by_path`)
`CMD:` Terminal-Panel (außerhalb der App): echte `projects.json` enthält den Editor-Eintrag (Port 6550)

**CLAUDE:** Ursache: Prozesse, die aus der Claude-App starten (MCP-Server, meine Godot-CLI-Läufe), sehen
unter `%APPDATA%` eine app-eigene Dateikopie. Der headless Godot-Lauf um 14:37 hat dort eine leere
`projects.json` angelegt, die die echte Datei verdeckt. Lösung: diese App-Kopie entfernen/umbenennen,
damit die echte Datei durchscheint. **Künftig keine headless Editor-/Import-Läufe aus der App**, solange
der Editor läuft (oder Ports/Token-Pfad per Env-Variable pinnen).
`CMD:` (nach Freigabe durch den User) App-Kopie `projects.json` → `projects.json.app-copy-backup` umbenannt
`CMD:` `project_get_settings` → ok (Renderer `gl_compatibility`); `game_start main` → Laufzeit-Port 6570,
`runtime_screenshot` → Titelbild, `debugger_get_log` → keine Fehler; `game_stop`

**CLAUDE:** MCP-Verbindung zu Editor und Laufzeit funktioniert.

### 2.12 Regel in CLAUDE.md, Commit & Push
> **USER:** Regel zu Editor-/Import-Läufen in CLAUDE.md eintragen, committen, pushen, weiter ausbauen,
> prüfen, warum Neon aktiv war; Bescheid geben, wenn Export-Templates bereitstehen.

**CLAUDE:** Beim Formulieren korrigiert: Auch Spiel-/Testläufe schreiben die Registry (Autoload
`MCPRuntimeServer`, Laufzeit-Port) – die leere Kopie stammte aus einem Demo-Lauf um 14:37. Regel daher:
aus der App nur mit `GODOT_MCP_RUNTIME=0` starten, keine Editor-/Import-/Export-Läufe bei offenem Editor.
`CMD:` `git commit` → `46107a8 Doku: MCP-Registry-Problem …`; `git push` → ok

### 2.13 Neon-Schema, Export-Templates, Ausbau
`CMD:` MCP `save_list user://`, `save_read user://settings.cfg` → `color_scheme="neon"`, eigene Highscores des Users
`CMD:` Terminal-Panel: `Get-ChildItem …\Godot\export_templates` → leer

**CLAUDE:** Neon stammt aus den gespeicherten Einstellungen des Users (Auswahl im Einstellungsmenü) – kein
Fehler. Export-Templates sind noch nicht installiert.

`CMD:` Neu: `scripts/ui/dpad.gd` (Touch-Steuerkreuz, ein Control, Ziehen wechselt Richtung),
`GameSettings.show_dpad` (+ Schalter in den Einstellungen), Spielfeld lässt Platz für das Kreuz;
Anleitung `scenes/menus/help.tscn` + `scripts/ui/help_menu.gd` (alle Items, Modi, Steuerung);
Todesursache im Game-Over-Fenster; neue Texte DE/EN
`CMD:` MCP `editor_refresh` (Klassen-Cache), `GODOT_MCP_RUNTIME=0 … run_tests.tscn` → **67/67**
`CMD:` MCP `game_start help.tscn` + `runtime_screenshot`; Demo mit `dpad=1` bis Game Over aufgenommen

**CLAUDE:** Alles sichtbar korrekt. Demo-Läufe laufen jetzt mit `GODOT_MCP_RUNTIME=0` – MCP-Verbindung blieb stabil.

### 2.14 Exporte Web / Windows / Linux
> **USER:** Templates sind installiert. → Editor geschlossen (Option „Claude exportiert per Kommandozeile“).
`CMD:` Terminal-Panel: `Get-ChildItem …\export_templates\4.8.stable` → alle Vorlagen inkl. `web_nothreads_*`
`CMD:` Neu `tools/export_all.ps1`; Terminal-Panel: `& .\tools\export_all.ps1` → **EXPORT OK**
(Web: `index.wasm` 32 MB, `index.pck` 127 KB; Windows `SnakeGarden.exe` 102 MB; Linux 76 MB)
`CMD:` `build/.gdignore`, `docs/.gdignore` (Godot importierte PNGs aus build/ und docs/), `tools/*` vom Export ausgeschlossen
`CMD:` `build/windows/SnakeGarden.exe --write-movie … --quit-after 25` → Titelbild, keine Fehler
`CMD:` Neu `tools/serve_web.js` (Node, ohne Abhängigkeiten); `node tools/serve_web.js 8060`; eingebauter Browser
→ Titel, Hauptmenü (ohne „Beenden“), Setup, Partie per Tastatur gespielt (Apfel gegessen, Tod an der Wand)

**CLAUDE:** Alle drei Exporte funktionieren. Linux-Build ist erzeugt, aber auf Windows nicht startbar –
Test zu Hause unter Linux. Hinweis: Im ausgeblendeten Browser-Panel drosselt der Browser die Bildrate.

### 2.15 CC0-Musik
> **USER:** MCP-Rückmeldung nach Editor-Neustart; 2–3 CC0-Stücke mit Titel, Quelle, Größe vorschlagen.
`CMD:` MCP `project_get_settings` → Editor antwortet (Port 6550)
`CMD:` Eingebauter Browser: OpenGameArt, erweiterte Suche (Musik, Lizenz CC0, nach Favoriten);
Detailseiten von „Flowerbed Fields [Loop]“, „Happy Adventure (Loop)“, „Pixel Sprinter“ geprüft (Lizenz, Dateien, Größen)

**CLAUDE:** Vorschlag: flowerbed_fields.ogg (1,7 MB), happy_adveture.mp3 (637 KB), pixel_sprinter_loop_0.ogg (563 KB);
die 37-MB-WAV-Fassung bewusst nicht (Web-Export).

> **USER:** Ja, alle drei laden
`CMD:` `curl` → `assets/audio/music/` (Größen identisch mit OpenGameArt, `file` bestätigt Ogg Vorbis / MP3)
`CMD:` `AudioManager`: `MUSIC_FILES`, `_select_track()` (Stream als Schleife, Wechsel ohne Neustart; Chiptune wird
nur bei Bedarf erzeugt); `GameSettings.music_track` + `MUSIC_ORDER`; Einstellungsmenü „Musikstück“; Texte DE/EN;
`assets/CREDITS.md` mit Titel, Urheber, Quelle, Lizenz
`CMD:` MCP `editor_refresh` (Import), `GODOT_MCP_RUNTIME=0 … run_tests.tscn` → 67/67
`CMD:` MCP `game_start settings.tscn`, `execute_code`: alle vier Stücke umgeschaltet → richtige Datei, `loop=true`, spielt;
`debugger_get_log` → keine Fehler

**CLAUDE:** Musik eingebunden; Standard ist „Blumenbeet“. Ob die Stücke gut klingen, muss der User per Ohr prüfen.
