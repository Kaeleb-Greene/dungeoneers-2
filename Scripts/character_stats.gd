extends Panel
const TRANSITIONS = preload("res://Scripts/Control/transition.gd")
var transitions = TRANSITIONS.new()
var charStats = preload("res://Scripts/Dungeon/dungeon_gen.gd").new()
@onready var upgrade_Hero = $upgradeHero
@onready var health_stat = $healthStat
@onready var attackStat = $attackStat
@onready var abilityText = $upgrades/abilityUpgrade1
@onready var proceed = $upgrades/proceedLabel
@onready var blur = $blurPanel
@onready var abilityText2 = $upgrades/abilityUpgrade2

var hero1Ability1 = false
var hero1Ability2 = false
var hero2Ability1 = false
var hero2Ability2 = false
var hero3Ability1 = false
var hero3Ability2 = false
var hero1AbilArray :Array = ["", GameState.selected_party[0]]
var hero2AbilArray :Array = ["", GameState.selected_party[1]]
var hero3AbilArray :Array = ["", GameState.selected_party[2]]


var hero1Upgrade = false
var hero2Upgrade = false
var hero3Upgrade = false
var hero1Stats = charStats.get_entity_stats(GameState.selected_party[0])
var hero2Stats = charStats.get_entity_stats(GameState.selected_party[1])
var hero3Stats = charStats.get_entity_stats(GameState.selected_party[2])
var upgradeToken = 1
var currHero = 0
var hero1Health :float = hero1Stats[0]
var hero1Attack :float = hero1Stats[1]
var hero1Defense :float = hero1Stats[2]
var hero2Health :float = hero2Stats[0]
var hero2Attack :float = hero2Stats[1]
var hero2Defense :float = hero2Stats[2]
var hero3Health :float = hero3Stats[0]
var hero3Attack :float = hero3Stats[1]
var hero3Defense :float = hero3Stats[2]
var hero1StatArray :Array = [hero1Health, hero1Attack, hero1Defense, GameState.selected_party[0]]
var hero2StatArray :Array = [hero2Health, hero2Attack, hero2Defense, GameState.selected_party[1]]
var hero3StatArray :Array = [hero3Health, hero3Attack, hero3Defense, GameState.selected_party[2]]
var heroSelected :float = 0

func _process(_delta: float) -> void:
	if(upgradeToken == 0):
		blur.visible = true
		proceed.modulate = Color("00d616ff")
		$upgrades/proceedLabel/proceedButton.visible = true
	else: 
		blur.visible = false
		proceed.modulate = Color("414141")
		
func _on_hero_1_pressed() -> void:
	$healthStat.text = str(hero1Health)
	$attackStat.text = str(hero1Attack)
	$upgradeHero.text = "Upgrade hero"
	currHero = 1
	health_stat.show()
	attackStat.show()




func _on_hero_2_pressed() -> void:
	$healthStat.text = str(hero2Health)
	$attackStat.text = str(hero2Attack)
	currHero = 2
	$upgradeHero.text = "Upgrade hero"
	health_stat.show()
	attackStat.show()

func _on_hero_3_pressed() -> void:
	$healthStat.text = str(hero3Health)
	$attackStat.text = str(hero3Attack)
	currHero = 3
	$upgradeHero.text = "Upgrade hero"
	health_stat.show()
	attackStat.show()



func _on_upgrade_hero_pressed() -> void:
	if heroSelected == 0:
		if currHero == 1 && upgradeToken == 1:
			hero1Health = hero1Health * 1.25
			hero1Attack = hero1Attack * 1.25
			hero1Stats[0] = hero1Stats[0] * 1.25
			hero1Stats[1] = hero1Stats[1] * 1.25
			hero1StatArray = [hero1Health, hero1Attack, hero1Defense, GameState.selected_party[0]]
			$attackStat.text = str(hero1Attack)
			$healthStat.text = str(hero1Health)
			upgradeToken = 0
			$upgradeTokens.text = str(upgradeToken) + " upgrade tokens"
			hero1Upgrade = true
		elif currHero == 2 && upgradeToken == 1:
			hero2Attack = hero2Attack * 1.25
			hero2Health = hero2Health * 1.25
			hero2Stats[0] = hero2Stats[0] * 1.25
			hero2Stats[1] = hero2Stats[1] * 1.25
			hero2StatArray = [hero2Health, hero2Attack, hero2Defense, GameState.selected_party[1]]
			$attackStat.text = str(hero2Attack)
			$healthStat.text = str(hero2Health)
			upgradeToken = 0
			$upgradeTokens.text = str(upgradeToken) + " upgrade tokens"
			hero2Upgrade = true
		elif currHero == 3 && upgradeToken == 1:
			hero3Attack = hero3Attack * 1.25
			hero3Health = hero3Health * 1.25
			hero3Stats[0] = hero3Stats[0] * 1.25
			hero3Stats[1] = hero3Stats[1] * 1.25
			hero3StatArray = [hero3Health, hero3Attack, hero3Defense, GameState.selected_party[2]]
			hero3Upgrade = true
			$attackStat.text = str(hero3Attack)
			$healthStat.text = str(hero3Health)
			upgradeToken = 0
			$upgradeTokens.text = str(upgradeToken) + " upgrade tokens"
			#make the upgrade button red or maybe a breaking animation?
		else: 
			$upgradeHero.text = "No tokens left!"
			$upgradeTokens.modulate = Color("c22200")
			$upgradeHero.modulate = Color("c22200")
			await get_tree().create_timer(1.0).timeout 
			$upgradeTokens.modulate = Color("ffff")
			await get_tree().create_timer(1.0).timeout 
			$upgradeTokens.modulate = Color("c22200")
			await get_tree().create_timer(1.0).timeout 
			$upgradeTokens.modulate = Color("ffff")
			$upgradeHero.modulate = Color("ffff")
			$upgradeHero.text = "Upgrade hero"
			pass # raise an error
	else:
		$upgradeHero.text = "Select a Hero!"
	
func _on_upgrade_hero_mouse_entered() -> void:
	if currHero == 1 && upgradeToken == 1:
		$attackStat.text = str(hero1Attack * 1.25)
		$healthStat.text = str(hero1Health * 1.25)
		$attackStat.modulate = Color("00ff8c")
		$healthStat.modulate = Color("00ff8c")
	if currHero == 2 && upgradeToken == 1:
		$attackStat.text = str(hero2Attack * 1.25)
		$healthStat.text = str(hero2Health * 1.25)
		$attackStat.modulate = Color("00ff8c")
		$healthStat.modulate = Color("00ff8c")
	if currHero == 3 && upgradeToken == 1:
		$attackStat.text = str(hero3Attack * 1.25)
		$healthStat.text = str(hero3Health * 1.25)
		$attackStat.modulate = Color("00ff8c")
		$healthStat.modulate = Color("00ff8c")
		


func _on_upgrade_hero_mouse_exited() -> void:
	if currHero == 1:
		$attackStat.text = str(hero1Attack)
		$healthStat.text = str(hero1Health)
		$attackStat.modulate = Color("ffffff")
		$healthStat.modulate = Color("ffffff")
	if currHero == 2:
		$attackStat.text = str(hero2Attack)
		$healthStat.text = str(hero2Health)
		$attackStat.modulate = Color("ffffff")
		$healthStat.modulate = Color("ffffff")
	if currHero == 3:
		$attackStat.text = str(hero3Attack)
		$healthStat.text = str(hero3Health)
		$attackStat.modulate = Color("ffffff")
		$healthStat.modulate = Color("ffffff")


func _on_ability_upgrade_1_pressed() -> void:
	if currHero == 1 && upgradeToken == 1:
		upgradeToken = 0
		$upgradeTokens.text = str(upgradeToken) + " upgrade tokens"
		hero1Ability1 = true
		hero1AbilArray[0] = abilityText
	elif currHero == 2 && upgradeToken == 1:
		upgradeToken = 0
		$upgradeTokens.text = str(upgradeToken) + " upgrade tokens"
		hero2Ability1 = true
		hero2AbilArray[0] = abilityText
	elif currHero == 3 && upgradeToken == 1:
		upgradeToken = 0
		$upgradeTokens.text = str(upgradeToken) + " upgrade tokens"
		hero3Ability1 = true
		hero3AbilArray[0] = abilityText
	else:
			var abilitySave = abilityText.text
			abilityText.text = "No tokens left!"
			$upgradeTokens.modulate = Color("c22200")
			abilityText.modulate = Color("c22200")
			await get_tree().create_timer(1.0).timeout 
			$upgradeTokens.modulate = Color("ffff")
			await get_tree().create_timer(1.0).timeout 
			$upgradeTokens.modulate = Color("c22200")
			await get_tree().create_timer(1.0).timeout 
			$upgradeTokens.modulate = Color("ffff")
			abilityText.modulate = Color("ffff")
			abilityText.text =  str(abilitySave) + " "
		
func _on_proceed_button_pressed() -> void:	
	GameState.available_room_types.erase(GameState.current_room_type)
	print(GameState.available_room_types)
	var rooms: Array[String] = GameState.available_room_types
	
	

	
	if rooms.size() > 0:
		if GameState.current_level < 25:
			GameState.current_room_type = rooms[randi_range(0, rooms.size()-1)]
		else:
			GameState.current_room_type = "dragons_den"
		
		print(GameState.current_room_type)
		
		transitions.start_dungeon(get_tree())
		if(hero1Upgrade == true):
			GameState.apply_changes([], hero1StatArray) #health attack defense hero
		if(hero2Upgrade == true):
			GameState.apply_changes([], hero2StatArray) #health attack defense hero
		if(hero3Upgrade == true):
			GameState.apply_changes([], hero3StatArray) #health attack defense hero
		if(hero1Ability1 == true || hero1Ability2 == true):
			GameState.apply_changes(hero1AbilArray, [])
		if(hero2Ability1 == true || hero2Ability2 == true):
			GameState.apply_changes(hero2AbilArray, [])
		if(hero3Ability1 == true || hero3Ability2 == true):
			GameState.apply_changes(hero3AbilArray, [])
	else:
		push_error("No Available Room Types")


func _on_ability_upgrade_2_pressed() -> void:
	if currHero == 1 && upgradeToken == 1:
		upgradeToken = 0
		$upgradeTokens.text = str(upgradeToken) + " upgrade tokens"
		hero1Ability2 = true
		hero1AbilArray[0] = abilityText2
	elif currHero == 2 && upgradeToken == 1:
		upgradeToken = 0
		$upgradeTokens.text = str(upgradeToken) + " upgrade tokens"
		hero2Ability2 = true
		hero2AbilArray[0] = abilityText2
	elif currHero == 3 && upgradeToken == 1:
		upgradeToken = 0
		$upgradeTokens.text = str(upgradeToken) + " upgrade tokens"
		hero3Ability2 = true
		hero3AbilArray[0] = abilityText2
	else:
			var abilitySave = abilityText.text
			abilityText.text = "No tokens left!"
			$upgradeTokens.modulate = Color("c22200")
			abilityText.modulate = Color("c22200")
			await get_tree().create_timer(1.0).timeout 
			$upgradeTokens.modulate = Color("ffff")
			await get_tree().create_timer(1.0).timeout 
			$upgradeTokens.modulate = Color("c22200")
			await get_tree().create_timer(1.0).timeout 
			$upgradeTokens.modulate = Color("ffff")
			abilityText.modulate = Color("ffff")
			abilityText.text =  str(abilitySave) + " "
