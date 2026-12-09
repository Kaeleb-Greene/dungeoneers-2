extends Resource
class_name Transitions

const MAIN_MENU := "res://Scenes/startup_menu.tscn"
const CHARACTER_SELECTION := "res://Scenes/party_maker_menu.tscn"
const DUNGEON := "res://Scenes/dungeon.tscn"
const SHOP := "res://Scenes/shop.tscn"

var screen_alpha = 1
var alpha_change = false

func go_to_main_menu(tree: SceneTree) -> void:
	TransitionScreen.fade_transition_visual()
	await TransitionScreen.on_transition_finished
	StartMenuBackgroundMusic.stop()
	StartMenuBackgroundMusic.change_music("menu")
	tree.change_scene_to_file(MAIN_MENU)
	
func go_to_character_selection(tree: SceneTree) -> void:
	TransitionScreen.fade_transition_visual()
	await TransitionScreen.on_transition_finished
	tree.change_scene_to_file(CHARACTER_SELECTION)
	
func start_dungeon(tree: SceneTree) -> void:
	TransitionScreen.fade_transition_visual()
	await TransitionScreen.on_transition_finished
	tree.paused = false
	StartMenuBackgroundMusic.stop()
	StartMenuBackgroundMusic.change_music("dungeon")
	var error = tree.change_scene_to_file(DUNGEON)

func go_to_shop(tree: SceneTree) -> void:
	TransitionScreen.fade_transition_visual()
	await TransitionScreen.on_transition_finished
	tree.paused = false
	StartMenuBackgroundMusic.stop()
	StartMenuBackgroundMusic.change_music("menu")
	var error = tree.change_scene_to_file(SHOP)
