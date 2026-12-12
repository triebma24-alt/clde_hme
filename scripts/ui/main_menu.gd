extends Control
## Hauptmenü.


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(MenuBackground.new())
	var box := UiKit.centered_column(self, 14)
	box.add_child(UiKit.title("Snake Garden", 72))
	box.add_child(UiKit.spacer(16))
	var play := UiKit.button(tr("MENU_PLAY"), func() -> void: SceneRouter.goto(SceneRouter.SETUP))
	box.add_child(play)
	box.add_child(UiKit.button(tr("MENU_HELP"), func() -> void: SceneRouter.goto(SceneRouter.HELP)))
	box.add_child(UiKit.button(tr("MENU_HIGHSCORES"), func() -> void: SceneRouter.goto(SceneRouter.HIGHSCORES)))
	box.add_child(UiKit.button(tr("MENU_SETTINGS"), func() -> void: SceneRouter.goto(SceneRouter.SETTINGS)))
	if not OS.has_feature("web"):
		box.add_child(UiKit.button(tr("MENU_QUIT"), func() -> void: get_tree().quit()))
	var version := UiKit.label("v" + str(ProjectSettings.get_setting("application/config/version", "0.1.0")), 18)
	version.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	version.offset_left = -140
	version.offset_top = -44
	version.offset_right = -20
	version.offset_bottom = -12
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(version)
	play.grab_focus()
	AudioManager.play_music()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		SceneRouter.goto(SceneRouter.TITLE)
