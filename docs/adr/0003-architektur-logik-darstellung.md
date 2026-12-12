# ADR 0003: Grid-Logik getrennt von der Darstellung, feste Logik-Ticks

- **Status:** Angenommen
- **Datum:** 2026-12-12

## Kontext
Snake ist rasterbasiert. Gewünscht sind flüssige Bewegung (Interpolation), deterministisches
Verhalten (Tests, Replays, späterer Online-Multiplayer) und kombinierbare Modi/Items.

## Entscheidung
- `SnakeLogic` (reines `RefCounted`, kein Node) hält den kompletten Spielzustand: Raster,
  Schlange, Items, Effekte, Punkte, Zufallsgenerator mit Seed. `step()` rückt genau einen Tick
  vor und liefert eine Liste von Ereignissen (gegessen, gestorben, Item erschienen …).
- Der `Game`-Node akkumuliert Zeit, ruft `step()` im Tick-Takt und übergibt den Views den
  vorherigen und aktuellen Zustand plus Interpolationsfaktor `alpha`.
- Views (`BoardView`, `ItemView`, `SnakeView`) zeichnen nur, sie verändern keinen Zustand.
- Effektdauern laufen in Logik-Sekunden (Summe der Tick-Intervalle), nicht in Echtzeit.
- Modi sind **Regel-Flags** (`GameConfig`), keine Unterklassen → frei kombinierbar.
- Autoloads: `GameSettings`, `SaveManager`, `AudioManager`, `InputRouter`, `Loc`, `SceneRouter`.

## Alternativen
- Physik-/Node-basierte Schlange (Area2D-Kollisionen): nicht deterministisch, schwer testbar.
- Modi als Vererbungshierarchie: Kombinationen würden Klassenexplosion erzeugen.

## Konsequenzen
- Logik ist ohne Szene testbar und später über das Netz synchronisierbar (nur Eingaben senden).
- Etwas mehr Code für Zustands-Snapshots (vorheriger Körper für die Interpolation).
