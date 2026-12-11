extends Control

var transitions = preload("res://Scripts/Control/transition.gd").new()

@export var target_texture_rect: TextureRect
@onready var options_menu = $MenuUI/MenuButtonUI/OptionsMenu/pauseUI/optionsMenu

var background_Day: bool = false
var backgroundDay: Texture2D = preload("res://Assets/KeyArt/MainMenuBackground-Day.png")
var backgroundNight: Texture2D = preload("res://Assets/KeyArt/MainMenuBackground.png")
@onready var music_slider = get_node("MenuUI/MenuButtonUI/OptionsMenu/pauseUI/optionsMenu/Panel/musicSlider")
@onready var sfx_slider = get_node("MenuUI/MenuButtonUI/OptionsMenu/pauseUI/optionsMenu/Panel/sfxSlider")
@onready var SFX = get_node("MenuUI/MenuButtonUI/OptionsMenu/pauseUI/ButtonClick")
@onready var SFXHonk: AudioStreamPlayer2D = %HonkButton

func _ready() -> void:
	music_slider.value = GameState.music_slider_value
	sfx_slider.value = GameState.sfx_slider_value

func _on_toggle_time_pressed() -> void:
	SFX.play()
	SFXHonk.play()
	background_Day = !background_Day
	if background_Day:
		target_texture_rect.texture = backgroundDay
	else:
		target_texture_rect.texture = backgroundNight

func _on_resume_button_2_pressed() -> void:
	SFX.play()
	options_menu.visible = false

func _on_options_menu_pressed() -> void:
	SFX.play()
	options_menu.visible = true

func _on_music_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(value))
	GameState.music_slider_value = float(value)
	
func _on_sfx_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(value))
	GameState.sfx_slider_value = float(value)
	
func _on_start_game_pressed() -> void:
	transitions.go_to_character_selection(get_tree())

func _on_quit_game_pressed() -> void:
	get_tree().quit()
