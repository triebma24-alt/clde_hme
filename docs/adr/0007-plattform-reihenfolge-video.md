# ADR 0007: Plattform-Reihenfolge und Gameplay-Video

- **Status:** Angenommen
- **Datum:** 2026-12-12

## Entscheidung
1. Zuerst Web, Windows, Linux sauber lauffähig (Tastatur, Maus/Klick, Gamepad).
2. Danach Android (Querformat): JDK 17 + Android-SDK portabel unter `D:\Claude\THG\claude-projekt\`,
   Touch-Swipe und On-Screen-D-Pad, Bluetooth-Gamepad.
3. Gameplay-Video am Projektende über Godots Movie-Maker (`--write-movie`), Schnitt per `ffmpeg`
   erst nach OK des Users.

## Konsequenzen
- Touch-/Swipe-Steuerung wird trotzdem früh in `InputRouter` angelegt (auch Web auf Tablets).
