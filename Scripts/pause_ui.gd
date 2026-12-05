extends CanvasLayer

#@onready var target_texture_rect: TextureRect = $"../../../../MenuBackground"
@export var target_texture_rect: TextureRect
@onready var pause_menu = $pauseMenu
@onready var options_menu = $optionsMenu

var background_Day: bool = false
var backgroundDay: Texture2D = preload("res://Assets/KeyArt/MainMenuBackground-Day.png")
var backgroundNight: Texture2D = preload("res://Assets/KeyArt/MainMenuBackground.png")

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		toggle_pause()

func _on_toggle_time_pressed() -> void:
	background_Day = !background_Day
	if background_Day:
		target_texture_rect.texture = backgroundDay
	else:
		target_texture_rect.texture = backgroundNight

func toggle_pause():
	get_tree().paused = !get_tree().paused
	pause_menu.visible = get_tree().paused
	options_menu.visible = false
		

func _on_resume_button_pressed() -> void:
	pause_menu.visible = false
	
func _on_options_pressed() -> void:
	options_menu.visible = true
	pause_menu.visible = false

func _on_resume_button_2_pressed() -> void:
	options_menu.visible = false

func _on_options_menu_pressed() -> void:
	options_menu.visible = true
