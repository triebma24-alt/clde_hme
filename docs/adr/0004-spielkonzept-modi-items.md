# ADR 0004: Spielkonzept – kombinierbare Modi und 8 Item-Arten

- **Status:** Angenommen
- **Datum:** 2026-12-12

## Kontext
Vorbild ist die Vielfalt von Google Snake. Der User hat alle vorgeschlagenen Modi und Items für
v1.0 freigegeben und wünscht freie Kombinierbarkeit.

## Entscheidung
**Modi (Flags, beliebig kombinierbar; keiner gewählt = „Klassisch“):**
| Flag | Regel |
|---|---|
| `portal` | Kein tödlicher Rand: Austritt auf der Gegenseite |
| `maze` (+ Map 1–4) | Hindernis-Layouts, skaliert auf die Grid-Größe |
| `turbo` | Tempo steigt mit jeder Frucht (bis Minimum-Intervall) |
| `time_attack` | 60 s Spielzeit, danach Ende (kein Tod nötig) |
| `growing_wall` | Jede gefressene Frucht erzeugt einen Stein auf einem freien Feld |

**Items (einzeln an-/abschaltbar, Apfel immer aktiv):**
| Item | Wirkung |
|---|---|
| Apfel | +1 Länge, +1 Punkt |
| Goldfrucht | erscheint 5 s (Countdown-Ring), +5 Punkte, +1 Länge |
| Chili | 5 s schneller, doppelte Punkte |
| Eiswürfel | 5 s langsamer |
| Schere | Schlange −3 Glieder (min. 3) |
| Magnet | 8 s: Äpfel im Umkreis wandern zum Kopf |
| Geist | 5 s: durch den eigenen Körper fahren |
| Bombe | Falle, 10 s sichtbar: −2 Länge, −3 Punkte (kein Game Over) |

**Schwierigkeit:** 3 Tempostufen (langsam/normal/schnell), 3 Grids (klein 13×11, mittel 17×15,
groß 23×19).

## Konsequenzen
- Highscore-Schlüssel siehe ADR 0005.
- Balancing-Werte liegen zentral in `scripts/items/item_defs.gd` bzw. `game_config.gd`.
