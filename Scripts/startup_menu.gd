extends Control

const TRANSITIONS = preload("res://Scripts/Control/transition.gd")

@onready var SFX = $ButtonClick

var transitions := TRANSITIONS.new()

func _on_start_game_pressed() -> void:
	SFX.play()
	await get_tree().create_timer(0.15).timeout
	transitions.go_to_character_selection(get_tree())

func _on_options_menu_pressed() -> void:
	SFX.play()
	pass

func _on_quit_game_pressed() -> void:
	SFX.play()
	await get_tree().create_timer(0.25).timeout
	get_tree().quit()

func _on_exit_pressed() -> void:
	SFX.play()
	await get_tree().create_timer(0.25).timeout
	get_tree().quit()
