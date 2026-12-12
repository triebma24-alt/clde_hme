# ADR 0006: Lokalisierung DE/EN, eigene Grafik per Code, Audio

- **Status:** Angenommen
- **Datum:** 2026-12-12

## Kontext
Keine fremden Assets von Google. Deutsch und Englisch umschaltbar. Musik darf CC0 sein.

## Entscheidung
- **Sprache:** Autoload `Loc` erzeugt zur Laufzeit `Translation`-Ressourcen aus einer
  Schlüssel-Tabelle (`scripts/autoload/strings.gd`); UI nutzt Godots `tr()`/Auto-Translate.
- **Grafik:** Spielfeld, Schlange und Items werden per `_draw()` gezeichnet (Vektorformen).
  Farbschemata `garden` (hell, grünes Schachbrett, Standard), `neon`, `night`.
- **SFX:** zur Laufzeit synthetisiert (`AudioStreamWAV`), keine Dateien nötig.
- **Musik:** CC0-Stücke (z. B. OpenGameArt) in `assets/audio/music/` mit Quellen in
  `assets/CREDITS.md`; bis dahin ein generierter Chiptune-Loop als Platzhalter.

## Konsequenzen
- Sehr kleines Download-Volumen (wichtig für Web).
- Neue Texte müssen in beiden Sprachen in `strings.gd` ergänzt werden.
