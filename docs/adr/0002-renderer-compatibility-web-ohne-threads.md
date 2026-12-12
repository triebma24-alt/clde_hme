# ADR 0002: Renderer „Compatibility“ und Web-Export ohne Threads

- **Status:** Angenommen
- **Datum:** 2026-12-12

## Kontext
Zielplattformen sind Web (HTML5), Windows, Linux und später Android. Godots Web-Export
unterstützt nur den Compatibility-Renderer (OpenGL ES 3 / WebGL 2). Thread-fähige Web-Exporte
benötigen `SharedArrayBuffer` und damit COOP/COEP-Header auf dem Webserver.

## Entscheidung
- `rendering/renderer/rendering_method` = `gl_compatibility` (auch `.mobile`).
- Web-Preset mit `variant/thread_support=false` (Single-Thread-Export).

## Alternativen
- Forward+ / Mobile: kein Web-Export möglich, für reines 2D unnötig.
- Thread-Export: läuft nicht auf einfachen Hostern (z. B. GitHub Pages, itch.io ohne Option).

## Konsequenzen
- Ein Renderer für alle Plattformen → identisches Aussehen, kein Shader-Sonderfall.
- Keine fortgeschrittenen 3D-/Compute-Features (für Snake irrelevant).
- Audio im Web ohne Threads: etwas höhere Latenz, Samples-Playback ist ausreichend.
