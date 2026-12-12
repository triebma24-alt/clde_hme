class_name ColorSchemes
extends RefCounted
## Farbschemata (ADR 0006). "garden" ist der helle Standard.

const ORDER := ["garden", "neon", "night"]

const SCHEMES := {
	"garden": {
		"frame": Color("4a7c2c"),
		"cell_light": Color("aad75a"),
		"cell_dark": Color("a1ce52"),
		"wall": Color("3e6a27"),
		"wall_top": Color("5a8f38"),
		"stone": Color("8a8075"),
		"snake": Color("4d7cf0"),
		"snake_tail": Color("3156c4"),
		"eye": Color("ffffff"),
		"pupil": Color("1b2240"),
		"apple": Color("e8461f"),
		"hud": Color("3d6a22"),
		"ui_panel": Color("2f5a1ccc"),
		"ui_button": Color("ffffff"),
		"ui_button_hover": Color("fff5c2"),
		"ui_button_text": Color("2f5a1c"),
		"ui_text": Color("ffffff"),
		"ui_accent": Color("ffd23f"),
		"menu_bg_a": Color("aad75a"),
		"menu_bg_b": Color("a1ce52"),
	},
	"neon": {
		"frame": Color("07071a"),
		"cell_light": Color("15153a"),
		"cell_dark": Color("11112f"),
		"wall": Color("ff2bd6"),
		"wall_top": Color("ff7ae8"),
		"stone": Color("5f5f90"),
		"snake": Color("2bffb4"),
		"snake_tail": Color("0ea7d9"),
		"eye": Color("ffffff"),
		"pupil": Color("07071a"),
		"apple": Color("ff3b6b"),
		"hud": Color("0d0d26"),
		"ui_panel": Color("0d0d26e0"),
		"ui_button": Color("1d1d4a"),
		"ui_button_hover": Color("2c2c6e"),
		"ui_button_text": Color("2bffb4"),
		"ui_text": Color("e6e6ff"),
		"ui_accent": Color("ff2bd6"),
		"menu_bg_a": Color("15153a"),
		"menu_bg_b": Color("11112f"),
	},
	"night": {
		"frame": Color("1b1e24"),
		"cell_light": Color("2c313a"),
		"cell_dark": Color("272b33"),
		"wall": Color("4b5363"),
		"wall_top": Color("606a7d"),
		"stone": Color("6b6460"),
		"snake": Color("ff9f43"),
		"snake_tail": Color("d9632a"),
		"eye": Color("ffffff"),
		"pupil": Color("1b1e24"),
		"apple": Color("e94f4f"),
		"hud": Color("15171c"),
		"ui_panel": Color("15171ce0"),
		"ui_button": Color("353b46"),
		"ui_button_hover": Color("444c5a"),
		"ui_button_text": Color("ffcf99"),
		"ui_text": Color("eef0f4"),
		"ui_accent": Color("ff9f43"),
		"menu_bg_a": Color("2c313a"),
		"menu_bg_b": Color("272b33"),
	},
}


static func get_scheme(id: String) -> Dictionary:
	return SCHEMES.get(id, SCHEMES["garden"])
