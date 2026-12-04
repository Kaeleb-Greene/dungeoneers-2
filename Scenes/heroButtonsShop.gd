extends Panel
var charName1 = GameState.selected_party[0].capitalize()
var charName2 = GameState.selected_party[1].capitalize()
var charName3 = GameState.selected_party[2].capitalize()

func _ready() -> void:
	print(charName1)
	$hero1.icon = load("res://Assets/Sprites/Characters/" + charName1 + "_Character_Sheet.png")
	$hero2.icon = load("res://Assets/Sprites/Characters/" + charName2 + "_Character_Sheet.png")
	$hero3.icon = load("res://Assets/Sprites/Characters/" + charName3 + "_Character_Sheet.png")
	print(GameState.selected_party[0])
