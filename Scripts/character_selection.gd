extends Control

const TRANSITIONS = preload("res://Scripts/Control/transition.gd")
@onready var enterDungeon: AudioStreamPlayer2D = $EnterDungeon

var transitions = TRANSITIONS.new()

func _process(_delta) -> void:
	if(GameState.selected_party[0] != "" && GameState.selected_party[1] != "" && GameState.selected_party[2] != ""):
		$readyButtonLabel.modulate = Color("00d616ff")
		
		#00d616ff
	else:
		$readyButtonLabel.modulate = Color("414141")


func _on_ready_button_pressed() -> void:
	if(GameState.selected_party[0] != "" && GameState.selected_party[1] != "" && GameState.selected_party[2] != ""):
		enterDungeon.play()
		transitions.start_dungeon(get_tree())
