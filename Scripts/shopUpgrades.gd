extends Panel

@onready var ability_menu1 = $abilityUpgrade1
@onready var ability_menu2 = $abilityUpgrade2
@onready var ability_menu3 = $abilityUpgrade3
@onready var levelCounter = $levelCounter
var charAbilities = preload("res://Scripts/Dungeon/Card/card_control.gd").new()
 
#var hero1Array :Array = [charAbilities.get_entity_stats(GameState.selected_party[0])]
#var hero1Abilities = hero1Array[3], hero1Array[4], hero1Array[5]
var hero1Character = GameState.selected_party[0]
var hero2Character = GameState.selected_party[1]
var hero3Character = GameState.selected_party[2]
var rerollTokens = 1



func _ready():
	print(GameState)
	print(GameState.current_level)
	print(GameState.selected_party)
	

func _on_hero_1_pressed() -> void:
	if GameState.current_level == 5:
			ability_menu1.text = hero1Character + " ability"
			ability_menu2.text = hero1Character + " ability"
	if GameState.current_level == 10:
			ability_menu1.text = hero1Character + " ability"
			ability_menu2.text = hero1Character + " ability"
	if GameState.current_level == 15:
			ability_menu1.text = hero1Character + " ability"
			ability_menu2.text = hero1Character + " ability"
	#if level = blah pick 3 abilities from this list random number 1-40 etc.


func _on_hero_2_pressed() -> void:
	if GameState.current_level == 5:
			ability_menu1.text = hero2Character + " ability"
			ability_menu2.text = hero2Character + " ability"
	if GameState.current_level == 10:
			ability_menu1.text = hero2Character + " ability"
			ability_menu2.text = hero2Character + " ability"
	if GameState.current_level == 15:
			ability_menu1.text = hero2Character + " ability"
			ability_menu2.text = hero2Character + " ability"

func _on_hero_3_pressed() -> void:
		if GameState.current_level == 5:
			ability_menu1.text = hero3Character + " ability"
			ability_menu2.text = hero3Character + " ability"
		if GameState.current_level == 10:
			ability_menu1.text = hero3Character + " ability"
			ability_menu2.text = hero3Character + " ability"
		if GameState.current_level == 15:
			ability_menu1.text = hero3Character + " ability"
			ability_menu2.text = hero3Character + " ability"

func _on_reroll_pressed() -> void:
	#for loop to identify character again
	#if level = blah: ability_menu.text = pick from this characterArray[i].txt file
	# reroll tokens = 0
	
	pass
