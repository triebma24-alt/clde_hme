class_name Hud
extends CanvasLayer
## Spiel-HUD: Punkteleiste, aktive Effekte, Start-Hinweis, Pause- und Game-Over-Overlay.

signal resume_pressed
signal restart_pressed
signal menu_pressed
signal pause_button_pressed

const BAR_HEIGHT := 64.0

var _score_label: Label
var _best_label: Label
var _mode_label: Label
var _time_box: HBoxContainer
var _time_label: Label
var _effects_box: HBoxContainer
var _effect_icons: Dictionary = {}
var _ready_label: Label
var _pause_layer: Control
var _over_layer: Control
var _over_title: Label
var _over_reason: Label
var _over_score: Label
var _over_best: Label
var _over_record: Label
var _over_retry: Button
var _pause_resume: Button
var _time := 0.0


func build(cfg: GameConfig, best: int) -> void:
	var scheme := GameSettings.scheme()
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = get_tree().root.theme
	add_child(root)

	# --- obere Leiste ---
	var bar := PanelContainer.new()
	var bar_style := StyleBoxFlat.new()
	bar_style.bg_color = scheme["hud"]
	bar_style.content_margin_left = 24
	bar_style.content_margin_right = 16
	bar.add_theme_stylebox_override("panel", bar_style)
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.custom_minimum_size = Vector2(0, BAR_HEIGHT)
	root.add_child(bar)
	var row := UiKit.hbox(10)
	bar.add_child(row)
	row.add_child(ItemIcon.new(ItemDefs.APPLE, 40))
	_score_label = UiKit.label("0", 30)
	_score_label.custom_minimum_size = Vector2(70, 0)
	row.add_child(_score_label)
	row.add_child(ItemIcon.new("trophy", 38))
	_best_label = UiKit.label(str(best), 30)
	_best_label.custom_minimum_size = Vector2(70, 0)
	row.add_child(_best_label)
	_mode_label = UiKit.label(GameConfig.describe_mode_key(cfg.mode_key()) + "  ·  " + tr("SPEED_" + cfg.speed.to_upper()), 20, HORIZONTAL_ALIGNMENT_CENTER)
	_mode_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mode_label.clip_text = true
	_mode_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(_mode_label)
	_effects_box = UiKit.hbox(6)
	row.add_child(_effects_box)
	_time_box = UiKit.hbox(6)
	_time_box.add_child(ItemIcon.new("clock", 36))
	_time_label = UiKit.label("60", 30)
	_time_label.custom_minimum_size = Vector2(48, 0)
	_time_box.add_child(_time_label)
	_time_box.visible = cfg.has_mode(GameConfig.TIME_ATTACK)
	row.add_child(_time_box)
	var pause_btn := Button.new()
	pause_btn.text = "II"
	pause_btn.focus_mode = Control.FOCUS_NONE
	pause_btn.custom_minimum_size = Vector2(56, 48)
	pause_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pause_btn.pressed.connect(func() -> void: pause_button_pressed.emit())
	row.add_child(pause_btn)

	# --- Start-Hinweis ---
	_ready_label = UiKit.label(tr("HUD_READY"), 26, HORIZONTAL_ALIGNMENT_CENTER)
	_ready_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_ready_label.anchor_left = 0.0
	_ready_label.anchor_right = 1.0
	_ready_label.offset_top = -90
	_ready_label.offset_bottom = -40
	_ready_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
	_ready_label.add_theme_constant_override("outline_size", 8)
	root.add_child(_ready_label)

	# --- Touch-Steuerkreuz (rechts unten) ---
	if GameSettings.show_dpad:
		var pad := DPad.new()
		pad.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		pad.offset_left = -DPad.SIZE - 24.0
		pad.offset_top = -DPad.SIZE - 24.0
		pad.offset_right = -24.0
		pad.offset_bottom = -24.0
		root.add_child(pad)

	# --- Overlays ---
	_pause_layer = _overlay(root)
	var pbox := _overlay_box(_pause_layer)
	pbox.add_child(UiKit.title(tr("PAUSE_TITLE"), 52))
	_pause_resume = UiKit.button(tr("PAUSE_RESUME"), func() -> void: resume_pressed.emit())
	pbox.add_child(_pause_resume)
	pbox.add_child(UiKit.button(tr("PAUSE_RESTART"), func() -> void: restart_pressed.emit()))
	pbox.add_child(UiKit.button(tr("PAUSE_MENU"), func() -> void: menu_pressed.emit()))

	_over_layer = _overlay(root)
	var obox := _overlay_box(_over_layer)
	_over_title = UiKit.title(tr("OVER_TITLE"), 52)
	obox.add_child(_over_title)
	_over_reason = UiKit.label("", 22, HORIZONTAL_ALIGNMENT_CENTER)
	obox.add_child(_over_reason)
	_over_record = UiKit.label(tr("OVER_RECORD"), 30, HORIZONTAL_ALIGNMENT_CENTER)
	_over_record.add_theme_color_override("font_color", scheme["ui_accent"])
	obox.add_child(_over_record)
	var score_row := UiKit.hbox(14)
	score_row.alignment = BoxContainer.ALIGNMENT_CENTER
	score_row.add_child(ItemIcon.new(ItemDefs.APPLE, 52))
	_over_score = UiKit.label("0", 44)
	score_row.add_child(_over_score)
	score_row.add_child(UiKit.spacer(0))
	score_row.add_child(ItemIcon.new("trophy", 50))
	_over_best = UiKit.label("0", 44)
	score_row.add_child(_over_best)
	obox.add_child(score_row)
	obox.add_child(UiKit.spacer(8))
	_over_retry = UiKit.button(tr("OVER_RETRY"), func() -> void: restart_pressed.emit())
	obox.add_child(_over_retry)
	obox.add_child(UiKit.button(tr("OVER_MENU"), func() -> void: menu_pressed.emit()))


func _overlay(root: Control) -> Control:
	var layer := ColorRect.new()
	layer.color = Color(0, 0, 0, 0.45)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.visible = false
	root.add_child(layer)
	return layer


func _overlay_box(layer: Control) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(center)
	var p := UiKit.panel(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	p.add_child(box)
	return box


func update_state(logic: SnakeLogic, delta: float) -> void:
	_time += delta
	_score_label.text = str(logic.score)
	if _time_box.visible:
		_time_label.text = str(ceili(logic.time_left()))
		_time_label.modulate = Color(1, 0.5, 0.4) if logic.time_left() < 10.0 else Color.WHITE
	for e in ItemDefs.EFFECTS:
		var active := logic.effects.has(e)
		if active and not _effect_icons.has(e):
			var icon := ItemIcon.new(e, 40)
			_effects_box.add_child(icon)
			_effect_icons[e] = icon
		elif not active and _effect_icons.has(e):
			_effect_icons[e].queue_free()
			_effect_icons.erase(e)
		if active:
			_effect_icons[e].progress = clampf(logic.effects[e] / ItemDefs.effect_duration(e), 0.0, 1.0)
	if _ready_label.visible:
		_ready_label.modulate.a = 0.6 + 0.4 * sin(_time * 4.0)


func set_best(best: int) -> void:
	_best_label.text = str(best)


func show_ready(on: bool) -> void:
	_ready_label.visible = on


func show_pause(on: bool) -> void:
	_pause_layer.visible = on
	if on:
		_pause_resume.grab_focus()


func is_overlay_open() -> bool:
	return _pause_layer.visible or _over_layer.visible


func show_game_over(score: int, best: int, record: bool, reason: String) -> void:
	_over_title.text = tr("OVER_TIME_UP") if reason == "time_up" else (tr("OVER_FULL") if reason == "board_full" else tr("OVER_TITLE"))
	var reason_key := "OVER_REASON_" + reason.to_upper()
	_over_reason.text = tr(reason_key)
	_over_reason.visible = reason in ["wall", "self"]
	_over_score.text = str(score)
	_over_best.text = str(best)
	_over_record.visible = record
	_over_layer.visible = true
	_over_layer.modulate.a = 0.0
	create_tween().tween_property(_over_layer, "modulate:a", 1.0, 0.3)
	_over_retry.grab_focus()
