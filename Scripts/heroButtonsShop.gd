extends Panel
var charName1 = GameState.selected_party[0]
var charName2 = GameState.selected_party[1]
var charName3 = GameState.selected_party[2]

func _ready() -> void:
	print(charName1)
	$hero1.icon = load("res://Assets/Sprites/Characters/" + charName1 + "_Character_Sheet.png")
	$hero2.icon = load("res://Assets/Sprites/Characters/" + charName2 + "_Character_Sheet.png")
	$hero3.icon = load("res://Assets/Sprites/Characters/" + charName3 + "_Character_Sheet.png")
	print(GameState.selected_party[0])


func _on_hero_1_pressed() -> void:
	$hero1/hero1Border.visible = true
	$hero2/hero2Border.visible = false
	$hero3/hero3Border.visible = false
	
func _on_hero_2_pressed() -> void:
	$hero1/hero1Border.visible = false
	$hero2/hero2Border.visible = true
	$hero3/hero3Border.visible = false


func _on_hero_3_pressed() -> void:
	$hero1/hero1Border.visible = false
	$hero2/hero2Border.visible = false
	$hero3/hero3Border.visible = true
