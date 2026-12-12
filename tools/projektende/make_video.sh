#!/usr/bin/env bash
# Gameplay-Video für das Projektende: nimmt mehrere Szenen per Godot-Movie-Maker auf (AVI, MJPEG + PCM)
# und schneidet sie mit ffmpeg zu einem MP4 (1280×720, H.264/AAC) mit kurzen Überblendungen.
#
# Aufruf aus dem Projektordner (Git Bash):  bash tools/projektende/make_video.sh
# Läuft auch bei geöffnetem Editor, weil GODOT_MCP_RUNTIME=0 gesetzt wird (siehe CLAUDE.md, Abschnitt 8).
# Ausgabe: build/video/*.avi (Rohaufnahmen, nicht versioniert) und docs/projektende/snake-garden-gameplay.mp4
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
GODOT="${GODOT:-/d/Claude/THG/claude-projekt/godot/Godot_v4.8-stable_win64_console.exe}"
FFMPEG="${FFMPEG:-/d/Claude/THG/claude-projekt/ffmpeg/bin/ffmpeg.exe}"
FPS=30
FADE=0.4
RAW="$ROOT/build/video"
OUT="$ROOT/docs/projektende/snake-garden-gameplay.mp4"
cd "$ROOT"
mkdir -p "$RAW" "$(dirname "$OUT")"

# Name | Bilder (bei 30 fps) | Optionen für tests/demo_autoplay.tscn
SCENES=(
	"01-titel|150|scene=res://scenes/menus/title.tscn scheme=garden track=flowerbed"
	"02-setup|120|scene=res://scenes/menus/setup.tscn modes=portal,turbo grid=medium speed=normal scheme=garden track=flowerbed"
	"03-klassisch|600|modes= grid=medium speed=normal scheme=garden track=flowerbed seed=7"
	"04-anleitung|120|scene=res://scenes/menus/help.tscn scheme=garden track=happy"
	"05-neon-portal-labyrinth|450|modes=portal,maze maze=2 grid=medium speed=fast scheme=neon track=sprinter seed=11"
	"06-nacht-zeitangriff|450|modes=time_attack grid=large speed=normal scheme=night track=chiptune seed=5"
	"07-turbo-mauer|450|modes=turbo,growing_wall grid=small speed=fast scheme=garden track=happy seed=3"
)

LIST="$RAW/concat.txt"
: > "$LIST"
for entry in "${SCENES[@]}"; do
	IFS='|' read -r name frames opts <<< "$entry"
	echo "=== Aufnahme $name ($frames Bilder)"
	# shellcheck disable=SC2086
	GODOT_MCP_RUNTIME=0 "$GODOT" --path . res://tests/demo_autoplay.tscn \
		--write-movie "$RAW/$name.avi" --fixed-fps "$FPS" --quit-after "$frames" -- $opts \
		2>&1 | grep -E "^(ERROR|SCRIPT ERROR)" | grep -v "resources still in use" || true
	dur=$(awk "BEGIN { print $frames / $FPS }")
	out_start=$(awk "BEGIN { print $dur - $FADE }")
	"$FFMPEG" -hide_banner -loglevel error -y -i "$RAW/$name.avi" \
		-vf "scale=1280:720:flags=lanczos,fps=$FPS,format=yuv420p,fade=t=in:st=0:d=$FADE,fade=t=out:st=$out_start:d=$FADE" \
		-af "afade=t=in:st=0:d=$FADE,afade=t=out:st=$out_start:d=$FADE" \
		-c:v libx264 -preset slow -crf 20 -c:a aac -b:a 160k -ar 48000 "$RAW/$name.mp4"
	echo "file '$name.mp4'" >> "$LIST"
done

echo "=== Schnitt -> $OUT"
"$FFMPEG" -hide_banner -loglevel error -y -f concat -safe 0 -i "$LIST" -c copy -movflags +faststart "$OUT"
ls -l "$OUT"
