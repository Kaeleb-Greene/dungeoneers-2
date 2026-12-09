extends Control

const TRANSITIONS = preload("res://Scripts/Control/transition.gd")
#@onready var enterDungeon: AudioStreamPlayer2D = $EnterDungeon

var transitions = TRANSITIONS.new()

func _process(_delta) -> void:
	if (Input.is_action_just_pressed("Debug_Move_To_Next_Scene")):
		transitions.start_dungeon(get_tree())
	
	if(GameState.selected_party[0] != "" && GameState.selected_party[1] != "" && GameState.selected_party[2] != ""):
		$readyButtonLabel.modulate = Color("00d616ff")
		
		#00d616ff
	else:
		$readyButtonLabel.modulate = Color("414141")


func _on_ready_button_pressed() -> void:
	#enterDungeon.play()
	#await get_tree().create_timer(0.6).timeout
	get_tree().change_scene_to_file("res://Scenes/dungeon.tscn")
