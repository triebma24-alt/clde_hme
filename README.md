<div align="center">

<img src="docs/readme/banner.png" alt="Snake Garden – Ein Arcade-Snake mit Biss" width="100%">

**Snake Garden – ein Arcade-Snake mit Biss** – modern, flüssig und frei kombinierbar.<br>
Gebaut mit Godot 4.8, entwickelt im Dialog mit Claude Code.

[![Version](https://img.shields.io/badge/Version-1.0.0-4a7c2c?style=for-the-badge)](docs/SESSION_LOG.md)
[![Godot](https://img.shields.io/badge/Godot-4.8-478cbf?style=for-the-badge&logo=godotengine&logoColor=white)](https://godotengine.org/)
[![Tests](https://img.shields.io/badge/Tests-67%20bestanden-2f5a1c?style=for-the-badge)](tests/run_tests.gd)<br>
[![Web](https://img.shields.io/badge/Web-HTML5-e34f26?style=flat-square&logo=html5&logoColor=white)](#-spielen)
[![Windows](https://img.shields.io/badge/Windows-x86__64-0078d4?style=flat-square)](#-spielen)
[![Linux](https://img.shields.io/badge/Linux-x86__64-fcc624?style=flat-square&logo=linux&logoColor=black)](#-spielen)
[![Android](https://img.shields.io/badge/Android-Querformat-3ddc84?style=flat-square&logo=android&logoColor=white)](#-spielen)
[![Musik](https://img.shields.io/badge/Musik-CC0-aad75a?style=flat-square)](assets/CREDITS.md)
[![Sprachen](https://img.shields.io/badge/Sprachen-DE%20%C2%B7%20EN-5b6b52?style=flat-square)](scripts/autoload/strings.gd)

[Spielumfang](#-spielumfang) · [Steuerung](#-steuerung) · [Spielen](#-spielen) · [Entwicklung](#-entwicklung) ·
[Architektur](#-architektur) · [Dokumentation](#-dokumentation)

<img src="docs/readme/gameplay.gif" alt="Gameplay: Klassisch, Portal mit Labyrinth im Farbschema Neon, Turbo mit wachsender Mauer" width="560">

<sub>Ganzes Gameplay-Video (78 s, mit Musik): <a href="docs/projektende/snake-garden-gameplay.mp4">snake-garden-gameplay.mp4</a></sub>

</div>

---

## 🎮 Spielumfang

<table>
<tr>
<td width="50%" valign="top">

### 5 Modi – frei kombinierbar

| Modus | Regel |
|---|---|
| **Portal** | raus am Rand, rein auf der Gegenseite |
| **Labyrinth** | 4 Karten: Säulen, Gänge, Kammern, Rahmen |
| **Turbo** | jeder Apfel macht schneller |
| **Zeitangriff** | maximale Punkte in 60 Sekunden |
| **Wachsende Mauer** | jeder Apfel setzt einen Stein |

Keiner gewählt = **Klassisch**. Alle 32 Kombinationen sind spielbar.

</td>
<td width="50%" valign="top">

### 8 Items – einzeln schaltbar

| Item | Wirkung |
|---|---|
| 🍎 **Apfel** | +1 Länge, +1 Punkt |
| 🟡 **Goldfrucht** | 5 s sichtbar, +5 Punkte |
| 🌶️ **Chili** | 5 s schneller, doppelte Punkte |
| 🧊 **Eiswürfel** | 5 s langsamer |
| ✂️ **Schere** | −3 Glieder (mind. 3) |
| 🧲 **Magnet** | 8 s: Äpfel kommen zum Kopf |
| 👻 **Geist** | 5 s durch den eigenen Körper |
| 💣 **Bombe** | Falle: −2 Länge, −3 Punkte |

</td>
</tr>
</table>

Außerdem gibt es:
- **3 Tempi** (Gemütlich, Normal, Schnell) und **3 Spielfelder** (13×11, 17×15, 23×19).
- **Highscores** (Top 10) für jede Kombination aus Modi und Tempo.
- **3 Farbschemata:** Garten, Neon und Nacht.
- **4 Musikstücke:** drei unter CC0-Lizenz und ein im Spiel erzeugter Chiptune.
- Sprachen Deutsch und Englisch, frei belegbare Tasten und ein Steuerkreuz am Bildschirm.

| | |
|:---:|:---:|
| <img src="docs/screenshots/v1.0-setup.png" alt="Setup-Menü mit Modi, Items, Tempo und Spielfeld" width="420"><br><sub>Setup: alles frei kombinierbar</sub> | <img src="docs/screenshots/v1.0-neon.png" alt="Portal und Labyrinth im Farbschema Neon" width="420"><br><sub>Portal + Labyrinth „Gänge“ · Neon</sub> |
| <img src="docs/screenshots/v1.0-nacht.png" alt="Zeitangriff im Farbschema Nacht" width="420"><br><sub>Zeitangriff · Nacht</sub> | <img src="docs/screenshots/v1.0-mauer.png" alt="Turbo mit wachsender Mauer" width="420"><br><sub>Turbo + Wachsende Mauer · Garten</sub> |

## 🕹️ Steuerung

| Eingabe | Bewegen | Pause |
|---|---|---|
| ⌨️ Tastatur | Pfeiltasten oder WASD (frei belegbar) | P oder Esc |
| 🎮 Gamepad | Steuerkreuz oder linker Stick | Start |
| 🖱️ Maus / Touch | neben den Kopf klicken/tippen oder wischen | Pause-Knopf oben rechts |
| 📱 Touchscreen | optionales Steuerkreuz am Bildschirm | Pause-Knopf oben rechts |

## ▶️ Spielen

Die Builds landen in `build/`. Sie sind nicht im Repository und werden mit [`tools/build/export_all.ps1`](tools/build/export_all.ps1) erzeugt.

| Plattform | Datei | Status |
|---|---|---|
| Web (HTML5, ohne Threads) | `build/web/index.html` | ✅ im Browser getestet |
| Windows | `build/windows/SnakeGarden.exe` | ✅ getestet |
| Linux | `build/linux/SnakeGarden.x86_64` | ⚠️ erzeugt, noch nicht getestet |
| Android (APK, Debug-Signatur) | `build/android/SnakeGarden.apk` | ⚠️ geprüft, Gerätetest steht aus |

Web-Build lokal starten (Node.js nötig), danach `http://localhost:8060` öffnen:

```powershell
node tools/build/serve_web.js 8060
```

APK auf ein per USB verbundenes Android-Gerät installieren:

```powershell
adb install build\android\SnakeGarden.apk
```

## 🛠️ Entwicklung

**Voraussetzungen:**
- [Godot 4.8 stable](https://godotengine.org/) und die passenden Export-Templates.
- Für Android zusätzlich JDK 17 und das Android-SDK (build-tools 36.1.0, android-36). Beide Pfade werden in den Editoreinstellungen eingetragen.
- Optional Node.js, LibreOffice und ffmpeg für den Web-Server und die Abschlussdokumente.

```powershell
# Projekt im Editor öffnen
Godot_v4.8-stable_win64.exe --path . --editor

# Logik-Tests und Kompilierprüfung aller Skripte (headless, ~5 s) → "TESTS: 67 bestanden, 0 fehlgeschlagen"
Godot_v4.8-stable_win64_console.exe --headless --path . res://tests/run_tests.tscn

# Alle Exporte erzeugen (bei geschlossenem Editor)
& .\tools\build\export_all.ps1
```

<details>
<summary><b>Autopilot-Demo für Screenshots und Videos</b></summary>

[`tests/demo_autoplay.tscn`](tests/demo_autoplay.tscn) spielt selbst und lässt sich mit Godots Movie Maker aufnehmen:

```powershell
Godot_v4.8-stable_win64_console.exe --path . res://tests/demo_autoplay.tscn --write-movie build/demo/f.png --fixed-fps 10 --quit-after 300 -- modes=portal,maze maze=2 scheme=neon seed=7
```

Optionen nach `--`:

| Option | Bedeutung |
|---|---|
| `modes` | Modi, durch Komma getrennt |
| `maze` | Labyrinth-Karte 1–4 |
| `speed` | Tempo |
| `grid` | Spielfeldgröße |
| `scheme` | Farbschema |
| `lang` | Sprache |
| `track` | Musikstück |
| `dpad` | Steuerkreuz am Bildschirm |
| `seed` | Zufallswert für reproduzierbare Partien |
| `scene` | statt einer Partie eine Menüszene zeigen, z. B. `res://scenes/menus/setup.tscn` |

</details>

<details>
<summary><b>Projektstruktur</b></summary>

```
├── addons/godot_mcp_toolkit/   # MCP-Plugin für die Arbeit mit Claude Code (wird beim Export entfernt)
├── assets/                     # Musik (CC0), Launcher-Icons, CREDITS.md
├── scenes/                     # Menüs und Spielszene (Controls werden im Skript aufgebaut)
├── scripts/
│   ├── autoload/               # globale Dienste: Einstellungen, Speichern, Audio, Eingabe, Sprache, Szenen
│   ├── logic/                  # Spiellogik und Konfiguration (deterministisch, ohne Darstellung)
│   ├── data/                   # Item-Definitionen, Labyrinthe, Farbschemata
│   ├── game/                   # Spielszene und HUD
│   │   └── views/              # Zeichnen von Spielfeld, Schlange, Items, Effekten
│   └── ui/                     # UI-Bausteine, Steuerkreuz
│       └── menus/              # Titel, Hauptmenü, Setup, Einstellungen, Highscores, Anleitung
├── tests/                      # Logik-Tests und Autopilot-Demo (nicht im Export)
├── tools/
│   ├── build/                  # Export-Skript, Web-Testserver
│   ├── icons/                  # Icon-Generator
│   └── projektende/            # Transkript, Präsentation, Klassendiagramm, Video
└── docs/                       # ADRs, Sitzungsprotokoll, Screenshots, Abschlussdokumente
```

</details>

## 🧩 Architektur

Die Spiellogik ist **rasterbasiert, deterministisch und strikt von der Darstellung getrennt** ([ADR 0003](docs/adr/0003-architektur-logik-darstellung.md)):

| Teil | Aufgabe |
|---|---|
| `SnakeLogic` | hält den ganzen Spielzustand; `step()` rückt genau einen Tick vor und liefert Ereignisse |
| `Game` | taktet die Ticks und gibt den Views vorherigen und aktuellen Zustand plus Interpolationsfaktor – so bewegt sich die Schlange flüssig |
| Views | zeichnen nur, alles per Code – keine Bilddateien |
| Modi | kombinierbare Flags in `GameConfig`, keine Unterklassen |
| Autoloads | Einstellungen, Speichern in `user://`, synthetisierte Klangeffekte und Musik, Eingabe, Übersetzung, Szenenwechsel |

<p align="center">
  <img src="docs/projektende/snake-garden-klassendiagramm.svg" alt="Klassendiagramm: Autoloads, Game, SnakeLogic, GameConfig, Views, Hud und Hilfsklassen" width="100%">
</p>

## 📚 Dokumentation

| Dokument | Inhalt |
|---|---|
| [`CLAUDE.md`](CLAUDE.md) | Setup, Architekturüberblick, Arbeitsregeln – Einstieg für Claude-Code-Sitzungen |
| [`docs/adr/`](docs/adr/) | 7 Architekturentscheidungen (siehe unten) |
| [`docs/SESSION_LOG.md`](docs/SESSION_LOG.md) | fortlaufendes Protokoll der Entwicklung |
| [Sitzungstranskript](docs/projektende/snake-garden-transkript.pdf) | Protokoll als `.odt` + PDF, je Kategorie eigene Schrift |
| [Präsentation](docs/projektende/snake-garden-praesentation.pdf) | 14 Folien, `.odp` mit eingebettetem Gameplay-Video + PDF |

Die sieben ADRs:
1. 0001: ADRs verwenden
2. 0002: Renderer und Web
3. 0003: Logik und Darstellung
4. 0004: Modi und Items
5. 0005: Speichern
6. 0006: Sprache und Assets
7. 0007: Plattformen

Die Abschlussdokumente lassen sich jederzeit neu erzeugen:

```powershell
node tools/projektende/make_transcript.js      # Transkript (.odt + PDF)
node tools/projektende/make_presentation.js    # Präsentation (.odp + PDF)
node tools/projektende/class_diagram.js        # Klassendiagramm (SVG)
bash tools/projektende/make_video.sh           # Gameplay-Video
```

## 🗺️ Ausblick

- [x] **v1.0:** Einzelspieler mit 5 Modi, 8 Items, Menüs, Highscores, DE/EN, Exporte für alle vier Plattformen
- [ ] Linux-Build auf einem Linux-Rechner testen
- [ ] Android auf einem echten Gerät testen, danach Play-Store-Release
- [ ] **v1.x:** lokaler 2-Spieler-Modus (abwechselnd und gleichzeitig)
- [ ] **v2.x:** Online-Multiplayer über einen eigenen Server. Weil die Logik deterministisch ist, reicht es, die Eingaben auszutauschen

## 🙏 Credits

- **Grafik, Icons und Klangeffekte:** eigenes Werk. Alles wird per Code gezeichnet bzw. zur Laufzeit synthetisiert.
- **Musik:** drei CC0-Stücke von [OpenGameArt.org](https://opengameart.org/), Details in [`assets/CREDITS.md`](assets/CREDITS.md):
  - „Flowerbed Fields“ und „Pixel Sprinter“ von Zane Little Music
  - „Happy Adventure“ von TinyWorlds
- **Schrift:** die Standardschrift von Godot.
- **[Godot-MCP-Toolkit](addons/godot_mcp_toolkit/):** © NPGameDev, MIT-Lizenz. Es dient nur der Entwicklung und steckt nicht in den Exporten.
- Inspiriert von Google Snake Arcade. Es werden keine Grafiken, Klänge oder Namen von Google verwendet.
