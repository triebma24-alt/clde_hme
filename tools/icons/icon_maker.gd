extends Node
## Erzeugt die Launcher-Icons (Android + Projekt-Icon) im Stil der Spiel-Schlange.
## Aufruf (nicht headless, braucht einen Renderer; bei laufendem Editor mit GODOT_MCP_RUNTIME=0):
##   Godot_v4.8-stable_win64_console.exe --path . res://tools/icons/icon_maker.tscn
## Ausgabe: res://assets/icons/*.png

const OUT := "res://assets/icons/"
const UNIT := 432.0 # Entwurfsraster = adaptives Icon (xxxhdpi), Safe-Zone-Kreis Ø 264 px

## Ausgaben: Datei, Größe, Modus
const JOBS := [
	["icon_main_192.png", 192, "main"],
	["icon_main_512.png", 512, "main"],
	["icon_adaptive_foreground_432.png", 432, "foreground"],
	["icon_adaptive_background_432.png", 432, "background"],
	["icon_adaptive_monochrome_432.png", 432, "monochrome"],
]


class IconCanvas extends Control:
	var mode := "main"
	var s: Dictionary = ColorSchemes.get_scheme("garden")

	func _draw() -> void:
		var k := size.x / UNIT
		if mode == "main" or mode == "background":
			_checker()
		if mode == "background":
			return
		# Hauptsymbol (Rahmen wird danach per Maske gezeichnet): Motiv größer;
		# adaptiv: Motiv vollständig in der Safe-Zone (Kreis Ø 264 von 432) halten.
		var zoom := 1.18 if mode == "main" else 0.85
		draw_set_transform(Vector2(UNIT, UNIT) * 0.5 * k, 0.0, Vector2(k, k) * zoom)
		_motif(mode == "monochrome")
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _checker() -> void:
		var n := 8
		var cell := size.x / n
		for y in n:
			for x in n:
				draw_rect(Rect2(Vector2(x, y) * cell, Vector2(cell, cell)),
						s["cell_light"] if (x + y) % 2 == 0 else s["cell_dark"])

	## Motiv in Entwurfskoordinaten, Mittelpunkt (0, 0).
	func _motif(mono: bool) -> void:
		var white := Color.WHITE
		var curve := Curve2D.new()
		var pts := [Vector2(-100, 95), Vector2(-45, 112), Vector2(22, 98), Vector2(48, 48),
				Vector2(18, 8), Vector2(-32, -8), Vector2(-52, -48), Vector2(-38, -92)]
		for p in pts:
			curve.add_point(p)
		# weiche Tangenten (Catmull-Rom-artig)
		for i in curve.point_count:
			var prev: Vector2 = pts[maxi(0, i - 1)]
			var next: Vector2 = pts[mini(pts.size() - 1, i + 1)]
			var tan := (next - prev) * 0.25
			curve.set_point_in(i, -tan)
			curve.set_point_out(i, tan)
		curve.bake_interval = 2.0
		var baked := curve.get_baked_points()
		var n := baked.size()
		var head_col: Color = white if mono else s["snake"]
		var tail_col: Color = white if mono else s["snake_tail"]
		# Körper vom Schwanz zum Kopf
		for i in n:
			var t := 1.0 - float(i) / float(n - 1) # 0 = Kopf, 1 = Schwanz
			var w := lerpf(54.0, 28.0, t)
			var col := head_col.lerp(tail_col, t)
			ItemPainter.circle(self, baked[i], w * 0.5, col)
		if not mono:
			for i in range(0, n - 20, 18):
				var t := 1.0 - float(i) / float(n - 1)
				ItemPainter.circle(self, baked[i], lerpf(54.0, 28.0, t) * 0.17,
						head_col.lerp(tail_col, t).lightened(0.18))
		# Kopf
		var h: Vector2 = baked[n - 1]
		var forward := (baked[n - 1] - baked[n - 8]).normalized()
		var side := forward.orthogonal()
		ItemPainter.circle(self, h, 44.0, head_col)
		# Apfel, auf den die Schlange schaut
		var apple := Vector2(52, -78)
		if mono:
			ItemPainter.circle(self, apple, 26.0, white)
		else:
			ItemPainter.draw_item(self, ItemDefs.APPLE, apple, 30.0, 0.0, s)
		# Zunge Richtung Apfel
		var to_apple := (apple - h).normalized()
		if not mono:
			draw_line(h + to_apple * 36.0, h + to_apple * 58.0, Color("e0304a"), 6.0, true)
		# Augen
		var eye_r := 15.0
		for sgn in [-1.0, 1.0]:
			var e: Vector2 = h + forward * 8.0 + side * 19.0 * sgn
			if mono:
				continue
			ItemPainter.circle(self, e, eye_r, s["eye"])
			var look := (apple - e).normalized()
			ItemPainter.circle(self, e + look * eye_r * 0.45, eye_r * 0.5, s["pupil"])
			ItemPainter.circle(self, e + look * eye_r * 0.45 + Vector2(-2.2, -2.2), eye_r * 0.15,
					Color(1, 1, 1, 0.9))


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for job in JOBS:
		var vp := SubViewport.new()
		vp.size = Vector2i(job[1], job[1])
		vp.transparent_bg = true
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		var c := IconCanvas.new()
		c.mode = job[2]
		c.size = Vector2(job[1], job[1])
		vp.add_child(c)
		add_child(vp)
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var img := vp.get_texture().get_image()
		if job[2] == "main":
			_frame(img, s_frame())
		var path := OUT + str(job[0])
		var err := img.save_png(ProjectSettings.globalize_path(path))
		print("%s %s (%dx%d)" % ["OK" if err == OK else "FEHLER", path, img.get_width(), img.get_height()])
		vp.queue_free()
	get_tree().quit()


func s_frame() -> Color:
	return ColorSchemes.get_scheme("garden")["frame"]


## Abgerundetes Quadrat mit Rahmen: außen transparent, Rand in Rahmenfarbe (kantengeglättet).
func _frame(img: Image, col: Color) -> void:
	img.convert(Image.FORMAT_RGBA8)
	var w := float(img.get_width())
	var radius := w * 0.2
	var border := w * 0.055
	var half := Vector2(w, w) * 0.5
	for y in img.get_height():
		for x in img.get_width():
			# Abstand zum Rand des abgerundeten Quadrats (negativ = innen)
			var q := (Vector2(x + 0.5, y + 0.5) - half).abs() - half + Vector2(radius, radius)
			var d := Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0) - radius
			var px := img.get_pixel(x, y)
			var ring := clampf(d + border + 0.5, 0.0, 1.0) # 1 = im Rahmen
			px = px.lerp(col, ring)
			px.a = clampf(0.5 - d, 0.0, 1.0)
			img.set_pixel(x, y, px)
