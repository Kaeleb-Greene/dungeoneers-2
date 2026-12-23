extends CanvasLayer

@export var target_texture_rect: TextureRect
@onready var pause_menu = $pauseMenu
@onready var options_menu = $optionsMenu

var background_Day: bool = false
@onready var music_slider = get_node("optionsMenu/Panel/musicSlider")
@onready var sfx_slider = get_node("optionsMenu/Panel/sfxSlider")
var backgroundDay: Texture2D = preload("res://Assets/KeyArt/MainMenuBackground-Day.png")
var backgroundNight: Texture2D = preload("res://Assets/KeyArt/MainMenuBackground.png")
@onready var SFX = get_node("ButtonClick")
@onready var SFXHonk: AudioStreamPlayer2D = $HonkButton

func _ready() -> void:
	print(music_slider.value, " | ", GameState.music_slider_value)
	print(sfx_slider.value, " | ", GameState.sfx_slider_value)
	music_slider.value = GameState.music_slider_value
	sfx_slider.value = GameState.sfx_slider_value

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		toggle_pause()

func _on_toggle_time_pressed() -> void:
	SFX.play()
	SFXHonk.play()
	background_Day = !background_Day
	if background_Day:
		target_texture_rect.texture = backgroundDay
	else:
		target_texture_rect.texture = backgroundNight

func toggle_pause():
	get_tree().paused = !get_tree().paused
	pause_menu.visible = true
	options_menu.visible = false
		
func _on_resume_button_pressed() -> void:
	if get_tree().paused == true:
		get_tree().paused = false
	SFX.play()
	pause_menu.visible = false
	
func _on_exit_pressed() -> void:
	SFX.play()
	toggle_pause()
	get_tree().change_scene_to_file("res://Scenes/startup_menu.tscn")
	GameState.reset_stats()
	StartMenuBackgroundMusic.stop()
	StartMenuBackgroundMusic.change_music("menu")
	
func _on_options_pressed() -> void:
	SFX.play()
	options_menu.visible = true
	pause_menu.visible = false

func _on_resume_button_2_pressed() -> void:
	SFX.play()
	options_menu.visible = false
	pause_menu.visible = true

func _on_options_menu_pressed() -> void:
	SFX.play()
	options_menu.visible = true

func _on_music_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(value))
	GameState.music_slider_value = float(value)


func _on_sfx_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(value))
	GameState.sfx_slider_value = float(value)


func _on_exit_2_pressed() -> void:
	toggle_pause()
	get_tree().change_scene_to_file("res://Scenes/startup_menu.tscn")
	GameState.reset_stats()
	StartMenuBackgroundMusic.stop()
	StartMenuBackgroundMusic.change_music("menu")
