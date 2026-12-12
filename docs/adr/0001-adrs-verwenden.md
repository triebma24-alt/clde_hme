# ADR 0001: Architekturentscheidungen als ADRs dokumentieren

- **Status:** Angenommen
- **Datum:** 2026-12-12

## Kontext
Das Projekt wird an mehreren Rechnern (Windows im Büro, Linux zu Hause) und über mehrere
Claude-Code-Sitzungen hinweg entwickelt. Entscheidungen müssen nachvollziehbar bleiben und
fließen am Projektende in eine Präsentation ein.

## Entscheidung
Wesentliche Entscheidungen werden im Format nach Michael Nygard in `docs/adr/NNNN-titel.md`
festgehalten (Kontext, Entscheidung, Konsequenzen). Ersetzte ADRs bleiben erhalten und werden
als „Ersetzt durch ADR NNNN" markiert.

## Konsequenzen
- Neue Sitzungen können über `CLAUDE.md` + ADRs schnell den Stand erfassen.
- Geringer Zusatzaufwand pro Entscheidung.
