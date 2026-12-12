extends Node
## Audio (ADR 0006): Busse Music/SFX, zur Laufzeit synthetisierte Soundeffekte und ein
## Musik: drei CC0-Stücke (assets/CREDITS.md) oder der selbst erzeugte Chiptune-Loop,
## wählbar in den Einstellungen (GameSettings.music_track).

const RATE := 22050
const POOL_SIZE := 10
## Dateien der CC0-Stücke; "chiptune" (GameSettings.MUSIC_ORDER) = generierter Loop.
const MUSIC_FILES := {
	"flowerbed": "res://assets/audio/music/flowerbed_fields.ogg",
	"happy": "res://assets/audio/music/happy_adveture.mp3",
	"sprinter": "res://assets/audio/music/pixel_sprinter_loop_0.ogg",
}

var _sounds: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _next := 0
var _music: AudioStreamPlayer

# Zustand der stückweisen Musik-Erzeugung (verteilt über mehrere Frames, Web ohne Threads).
var _music_buf := PackedFloat32Array()
var _music_step := 0
var _music_ready := false
var _music_wanted := false
var _generated: AudioStreamWAV


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus("Music")
	_ensure_bus("SFX")
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_pool.append(p)
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)
	_build_sounds()
	_apply_volumes()
	GameSettings.changed.connect(func(key: String) -> void:
		if key.ends_with("_volume"):
			_apply_volumes()
		elif key == "music_track":
			_select_track())
	_select_track()


func play(sound: String, pitch: float = 1.0) -> void:
	if not _sounds.has(sound):
		return
	var p := _pool[_next]
	_next = (_next + 1) % _pool.size()
	p.stream = _sounds[sound]
	p.pitch_scale = pitch
	p.play()


func play_music() -> void:
	_music_wanted = true
	if _music_ready and not _music.playing:
		_music.play()


func stop_music() -> void:
	_music_wanted = false
	_music.stop()


## Lädt das eingestellte Stück als Endlosschleife; läuft gerade Musik, geht es nahtlos weiter.
func _select_track() -> void:
	var track := GameSettings.music_track
	_music.stop()
	_music_ready = false
	if MUSIC_FILES.has(track) and ResourceLoader.exists(MUSIC_FILES[track]):
		var stream: AudioStream = load(MUSIC_FILES[track])
		if "loop" in stream:
			stream.set("loop", true)
		_music.stream = stream
		_music_ready = true
	elif _generated:
		_music.stream = _generated
		_music_ready = true
	else:
		# Generierten Loop stückweise über mehrere Frames rendern (siehe _process).
		_music_step = 0
		_music_buf = PackedFloat32Array()
		_music_buf.resize(int(MUSIC_STEPS * _step_len()))
		set_process(true)
		return
	if _music_wanted:
		_music.play()


func _process(_delta: float) -> void:
	if _music_ready:
		set_process(false)
		return
	# Pro Frame einige Sechzehntel rendern.
	for i in 6:
		if _music_step >= MUSIC_STEPS:
			_finish_music()
			return
		_render_music_step(_music_step)
		_music_step += 1


# --- Busse & Lautstärke ---------------------------------------------------------

func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return
	AudioServer.add_bus()
	var idx := AudioServer.bus_count - 1
	AudioServer.set_bus_name(idx, bus_name)
	AudioServer.set_bus_send(idx, "Master")


func _apply_volumes() -> void:
	_set_bus_volume("Music", GameSettings.music_volume)
	_set_bus_volume("SFX", GameSettings.sfx_volume)


func _set_bus_volume(bus_name: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_mute(idx, linear <= 0.001)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(linear, 0.001)))


# --- Synthese-Grundlagen ------------------------------------------------------

func _osc(wave: String, phase: float) -> float:
	var p := fmod(phase, 1.0)
	match wave:
		"square":
			return 1.0 if p < 0.5 else -1.0
		"triangle":
			return 4.0 * absf(p - 0.5) - 1.0
		"saw":
			return 2.0 * p - 1.0
		"noise":
			return randf() * 2.0 - 1.0
		_:
			return sin(p * TAU)


## Schreibt (additiv) einen Ton mit Frequenzverlauf f0→f1 in buf ab Sample start.
func _tone(buf: PackedFloat32Array, start: int, dur: float, f0: float, f1: float,
		wave: String, vol: float, decay: float = 1.5, lowpass: float = 1.0) -> void:
	var n := int(dur * RATE)
	if buf.size() < start + n:
		buf.resize(start + n)
	var phase := 0.0
	var y := 0.0
	var attack := 0.004 * RATE
	for i in n:
		var t := float(i) / n
		phase += lerpf(f0, f1, t) / RATE
		var x := _osc(wave, phase)
		y += lowpass * (x - y)
		var env := minf(1.0, i / attack) * pow(1.0 - t, decay)
		buf[start + i] += y * vol * env


func _to_stream(buf: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(buf.size() * 2)
	for i in buf.size():
		bytes.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 32767.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = bytes
	if loop:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = buf.size()
	return s


func _sec(t: float) -> int:
	return int(t * RATE)


# --- Soundeffekte ---------------------------------------------------------------

func _build_sounds() -> void:
	var b := PackedFloat32Array()
	_tone(b, 0, 0.09, 520, 900, "square", 0.25)
	_tone(b, 0, 0.09, 1040, 1800, "sine", 0.15)
	_sounds["eat"] = _to_stream(b)

	b = PackedFloat32Array()
	var notes := [660.0, 880.0, 1100.0, 1320.0, 1760.0]
	for i in notes.size():
		_tone(b, _sec(i * 0.055), 0.12, notes[i], notes[i], "square", 0.18)
	_sounds["gold"] = _to_stream(b)

	b = PackedFloat32Array()
	_tone(b, 0, 0.3, 300, 1300, "saw", 0.16, 1.0, 0.35)
	_sounds["speed"] = _to_stream(b)

	b = PackedFloat32Array()
	_tone(b, 0, 0.35, 1100, 260, "triangle", 0.35, 1.2)
	_tone(b, _sec(0.05), 0.25, 2400, 2000, "sine", 0.08)
	_sounds["slow"] = _to_stream(b)

	b = PackedFloat32Array()
	_tone(b, 0, 0.035, 3000, 3000, "noise", 0.5, 3.0)
	_tone(b, _sec(0.07), 0.035, 3000, 3000, "noise", 0.5, 3.0)
	_tone(b, _sec(0.07), 0.06, 1500, 900, "square", 0.1)
	_sounds["snip"] = _to_stream(b)

	b = PackedFloat32Array()
	for i in 6:
		_tone(b, _sec(i * 0.04), 0.06, 400.0 + i * 120.0, 500.0 + i * 120.0, "sine", 0.25)
	_sounds["magnet"] = _to_stream(b)

	b = PackedFloat32Array()
	_tone(b, 0, 0.45, 520, 380, "triangle", 0.3, 0.8)
	_tone(b, 0, 0.45, 527, 385, "triangle", 0.2, 0.8)
	_sounds["ghost"] = _to_stream(b)

	b = PackedFloat32Array()
	_tone(b, 0, 0.5, 1, 1, "noise", 0.7, 2.0, 0.08)
	_tone(b, 0, 0.3, 120, 40, "sine", 0.6)
	_sounds["bomb"] = _to_stream(b)

	b = PackedFloat32Array()
	_tone(b, 0, 0.55, 440, 90, "square", 0.25, 1.0)
	_tone(b, _sec(0.12), 0.4, 300, 60, "saw", 0.12, 1.0, 0.3)
	_sounds["die"] = _to_stream(b)

	b = PackedFloat32Array()
	_tone(b, 0, 0.035, 1400, 1200, "square", 0.12, 2.0)
	_sounds["click"] = _to_stream(b)

	b = PackedFloat32Array()
	_tone(b, 0, 0.02, 900, 800, "sine", 0.08, 2.0)
	_sounds["turn"] = _to_stream(b)

	b = PackedFloat32Array()
	_tone(b, 0, 0.08, 1500, 1700, "sine", 0.12)
	_sounds["spawn"] = _to_stream(b)

	b = PackedFloat32Array()
	_tone(b, 0, 0.15, 600, 380, "triangle", 0.2)
	_sounds["expire"] = _to_stream(b)

	b = PackedFloat32Array()
	var fanfare := [523.0, 659.0, 784.0, 1047.0]
	for i in fanfare.size():
		_tone(b, _sec(i * 0.1), 0.25 if i < 3 else 0.6, fanfare[i], fanfare[i], "square", 0.16, 1.0)
	_sounds["record"] = _to_stream(b)

	b = PackedFloat32Array()
	_tone(b, 0, 0.12, 660, 660, "square", 0.15)
	_tone(b, _sec(0.12), 0.2, 990, 990, "square", 0.15)
	_sounds["start"] = _to_stream(b)


# --- Generierter Musik-Loop -------------------------------------------------------

const MUSIC_BPM := 112.0
const MUSIC_STEPS := 128 # 8 Takte × 16 Sechzehntel
## Akkorde je 2 Takte: C, Am, F, G (MIDI-Grundton, Moll?)
const CHORDS := [[48, false], [45, true], [41, false], [43, false]]
const LEAD_PATTERN := [0, 1, 2, 1, 0, 2, 1, 2, 0, 1, 2, 3, 2, 1, 0, 1]


func _step_len() -> float:
	return 60.0 / MUSIC_BPM / 4.0 * RATE


func _midi(m: float) -> float:
	return 440.0 * pow(2.0, (m - 69.0) / 12.0)


func _render_music_step(step: int) -> void:
	var start := int(step * _step_len())
	var sixteenth := 60.0 / MUSIC_BPM / 4.0
	var chord: Array = CHORDS[floori(step / 32.0)]
	var root: int = chord[0]
	var tones := [0, 3 if chord[1] else 4, 7, 12]
	# Bass auf Achteln (Grundton / Oktave)
	if step % 2 == 0:
		var bass := root + (12 if step % 4 == 2 else 0)
		_tone(_music_buf, start, sixteenth * 2.0, _midi(bass), _midi(bass), "triangle", 0.28, 0.6)
	# Arpeggio
	var lead := root + 24 + int(tones[LEAD_PATTERN[step % 16]])
	_tone(_music_buf, start, sixteenth * 0.9, _midi(lead), _midi(lead), "square", 0.06, 2.0, 0.5)
	# Kick auf Vierteln, Hi-Hat auf Off-Beats
	if step % 4 == 0:
		_tone(_music_buf, start, 0.12, 130, 45, "sine", 0.35, 1.5)
	elif step % 4 == 2:
		_tone(_music_buf, start, 0.03, 1, 1, "noise", 0.06, 2.0)
	# kleine Melodie im zweiten Durchgang jedes Akkords
	if step % 32 >= 16 and step % 4 == 0:
		var mel := root + 24 + int(tones[floori(step / 4.0) % 3]) + 12
		_tone(_music_buf, start, sixteenth * 3.5, _midi(mel), _midi(mel), "sine", 0.07, 0.8)


func _finish_music() -> void:
	var total := int(MUSIC_STEPS * _step_len())
	_music_buf.resize(total)
	_generated = _to_stream(_music_buf, true)
	_music.stream = _generated
	_music_buf = PackedFloat32Array()
	_music_ready = true
	if _music_wanted:
		_music.play()
