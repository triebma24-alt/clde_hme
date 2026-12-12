extends Control
## Anleitung: alle Items mit Wirkung, alle Modi und die Steuerung.

const ALL_ITEMS := [ItemDefs.APPLE, ItemDefs.GOLD, ItemDefs.CHILI, ItemDefs.ICE,
		ItemDefs.SCISSORS, ItemDefs.MAGNET, ItemDefs.GHOST, ItemDefs.BOMB]


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(MenuBackground.new())
	var outer := UiKit.centered_column(self, 10)
	outer.add_child(UiKit.title(tr("HELP_TITLE"), 40))
	var panel := UiKit.panel(outer)
	var cols := UiKit.hbox(40)
	panel.add_child(cols)

	# --- Items ---
	var items := VBoxContainer.new()
	items.add_theme_constant_override("separation", 6)
	cols.add_child(items)
	items.add_child(UiKit.label(tr("HELP_ITEMS"), 26))
	for it in ALL_ITEMS:
		var row := UiKit.hbox(10)
		row.add_child(ItemIcon.new(it, 38))
		var text := VBoxContainer.new()
		text.add_theme_constant_override("separation", -4)
		text.add_child(UiKit.label(tr(ItemDefs.name_key(it)), 20))
		text.add_child(UiKit.label(tr(ItemDefs.desc_key(it)), 16))
		row.add_child(text)
		items.add_child(row)

	# --- Modi & Steuerung ---
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 6)
	right.custom_minimum_size = Vector2(480, 0)
	cols.add_child(right)
	right.add_child(UiKit.label(tr("HELP_MODES"), 26))
	for m in GameConfig.MODES:
		var l := UiKit.label("%s – %s" % [tr("MODE_" + m.to_upper()), tr("MODE_" + m.to_upper() + "_DESC")], 17)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		right.add_child(l)
	right.add_child(UiKit.spacer(8))
	right.add_child(UiKit.label(tr("HELP_CONTROLS"), 26))
	var controls := UiKit.label(tr("HELP_CONTROLS_TEXT"), 17)
	controls.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(controls)

	var back := UiKit.button(tr("BACK"), func() -> void: SceneRouter.goto(SceneRouter.MAIN_MENU), 260)
	outer.add_child(back)
	back.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		SceneRouter.goto(SceneRouter.MAIN_MENU)
