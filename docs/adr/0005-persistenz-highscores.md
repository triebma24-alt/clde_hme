# ADR 0005: Persistenz – Einstellungen und Highscores in `user://`

- **Status:** Angenommen
- **Datum:** 2026-12-12

## Kontext
Highscores sollen lokal gespeichert und übersichtlich nach Modus und Tempo getrennt sein.

## Entscheidung
- `SaveManager` schreibt `user://settings.cfg` (ConfigFile) und `user://highscores.json`.
- Highscore-Tabellen-Schlüssel: `<modus-kombination>|<tempo>`, z. B. `classic|normal`,
  `portal+turbo|fast`. Modus-Kombination = sortierte Flags mit `+`.
- Jede Tabelle: Top 10, Eintrag = `{score, length, grid, items, date}`; Grid wird nur als Info
  angezeigt.
- Web: `user://` liegt in IndexedDB des Browsers (automatisch durch Godot).

## Konsequenzen
- Kein Server nötig; Online-Ranglisten (v2.x) können später dieselbe Struktur nutzen.
