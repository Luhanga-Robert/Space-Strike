extends Node
## Holds the player's menu choices, sets the game's UI font and handles scene
## changes
## Font: "Kenney Future Narrow"

const MAIN_MENU_SCENE := "res://scenes/menus/main_menu.tscn"
const UI_FONT_PATH := "res://assets/ui/fonts/Kenney_Future_Narrow.ttf"

##Set by the ship selection screen
var selected_ship_stats: ShipStats = null
##Set by the level selection screen
var selected_level_path: String = ""


func _ready() -> void:
	if ResourceLoader.exists(UI_FONT_PATH):
		var font := load(UI_FONT_PATH) as Font
		if font != null:
			ThemeDB.fallback_font = font
	else:
		push_warning("GameState: UI font not found at %s" % UI_FONT_PATH)


func change_scene(path: String) -> void:
	get_tree().paused = false
	var error: Error = get_tree().change_scene_to_file(path)
	if error != OK:
		push_error("GameState: could not load scene '%s' (error %d)" % [path, error])


func go_to_main_menu() -> void:
	change_scene(MAIN_MENU_SCENE)


func reload_current_level() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
