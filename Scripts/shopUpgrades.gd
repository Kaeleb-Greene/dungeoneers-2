extends Panel

@onready var ability_menu1 = $abilityUpgrade1
@onready var ability_menu2 = $abilityUpgrade2
@onready var ability_menu3 = $abilityUpgrade3
@onready var levelCounter = $levelCounter
@onready var glub = $glubglub
var charAbilities = preload("res://Scripts/Dungeon/Card/card_control.gd").new()
var hero1Character = GameState.selected_party[0]
var hero2Character = GameState.selected_party[1]
var hero3Character = GameState.selected_party[2]
var rerollTokens = 1
var toolTipReady = 0
var hero1Array: Array = charAbilities.get_cards_for_class(GameState.selected_party[0])
var hero2Array: Array = charAbilities.get_cards_for_class(GameState.selected_party[1])
var hero3Array: Array = charAbilities.get_cards_for_class(GameState.selected_party[2])
# 4 5 6 for the 3 abilities. 
#4 is base ability for each character


func _ready():
	$Shopkeeper/AnimatedSprite2D.animation = "Idle"
	print(GameState)
	print(GameState.current_level)
	print(GameState.selected_party)

	

func _on_hero_1_pressed() -> void:
	ability_menu1.text = hero1Array[5]
	ability_menu2.text = hero1Array[6]
	toolTipReady = 1


func _on_hero_2_pressed() -> void:
	ability_menu1.text = hero2Array[5]
	ability_menu2.text = hero2Array[6]
	toolTipReady = 1



func _on_hero_3_pressed() -> void:
	ability_menu1.text = hero3Array[5]
	ability_menu2.text = hero3Array[6]
	toolTipReady = 1


func _on_reroll_pressed() -> void:
	#for loop to identify character again
	#if level = blah: ability_menu.text = pick from this characterArray[i].txt file
	# reroll tokens = 0
	
	pass


func _on_ability_upgrade_1_mouse_entered() -> void:
	if(toolTipReady == 1):
		$ShopkeeperBubble.visible = true
		$ability1ToolTip.text = (charAbilities.card_def.get($abilityUpgrade1.text)[2])
		glub.pitch_scale = .85
		glub.play()
		$Shopkeeper/AnimatedSprite2D.animation = "Speak"
		await get_tree().create_timer(1.5).timeout 
		glub.pitch_scale = .9
		$Shopkeeper/AnimatedSprite2D.animation = "Idle"

func _on_ability_upgrade_2_mouse_entered() -> void:
	if(toolTipReady == 1):
		$ShopkeeperBubble.visible = true
		$ability2ToolTip.text = (charAbilities.card_def.get($abilityUpgrade2.text)[2])
		glub.pitch_scale = .9
		glub.play()
		$Shopkeeper/AnimatedSprite2D.animation = "Speak"
		await get_tree().create_timer(1.5).timeout 
		glub.pitch_scale = .85
		$Shopkeeper/AnimatedSprite2D.animation = "Idle"
		
func _on_ability_upgrade_1_mouse_exited() -> void:
	if(toolTipReady == 1):
		$ability1ToolTip.text = ""
		$ShopkeeperBubble.visible = false
		
		



func _on_ability_upgrade_2_mouse_exited() -> void:
	if(toolTipReady == 1):
			$ability2ToolTip.text = ""
			$ShopkeeperBubble.visible = false
