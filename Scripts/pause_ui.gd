extends CanvasLayer

#@onready var target_texture_rect: TextureRect = $"../../../../MenuBackground"
@export var target_texture_rect: TextureRect
@onready var pause_menu = $pauseMenu
@onready var options_menu = $optionsMenu
<<<<<<< Updated upstream

var background_Day: bool = false
var backgroundDay: Texture2D = preload("res://Assets/KeyArt/MainMenuBackground-Day.png")
var backgroundNight: Texture2D = preload("res://Assets/KeyArt/MainMenuBackground.png")
=======
@onready var SFX = get_node("../../../../ButtonClick")
>>>>>>> Stashed changes

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		toggle_pause()
<<<<<<< Updated upstream

func _on_toggle_time_pressed() -> void:
	background_Day = !background_Day
	if background_Day:
		target_texture_rect.texture = backgroundDay
	else:
		target_texture_rect.texture = backgroundNight

=======
		
>>>>>>> Stashed changes
func toggle_pause():
	get_tree().paused = !get_tree().paused
	pause_menu.visible = get_tree().paused
	options_menu.visible = false
		

func _on_resume_button_pressed() -> void:
	SFX.play()
	pause_menu.visible = false
	
<<<<<<< Updated upstream
=======
func _on_exit_pressed() -> void:
	SFX.play()
	await get_tree().create_timer(0.25).timeout
	get_tree().quit()
	
>>>>>>> Stashed changes
func _on_options_pressed() -> void:
	SFX.play()
	options_menu.visible = true
	pause_menu.visible = false
<<<<<<< Updated upstream

=======
	
>>>>>>> Stashed changes
func _on_resume_button_2_pressed() -> void:
	SFX.play()
	options_menu.visible = false

func _on_options_menu_pressed() -> void:
	SFX.play()
	options_menu.visible = true
