extends Panel
const TRANSITIONS = preload("res://Scripts/Control/transition.gd")
var transitions = TRANSITIONS.new()
var charStats = preload("res://Scripts/Dungeon/dungeon_gen.gd").new()

@onready var SFX: Array = [get_node("../PlayCard"), get_node("../pauseUI/ButtonClick"), get_node("../EnterDungeon")]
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
var hero1AbilArray :Array = ["", 0]
var hero1Abil2Array :Array = ["", 0]
var hero2Abil2Array :Array = ["", 1]
var hero2AbilArray :Array = ["", 1]
var hero3AbilArray :Array = ["", 2]
var hero3Abil2Array :Array = ["", 2]
var abilText = ""
var abilText2 = ""
var hero1alreadyBought1 = 0
var hero1alreadyBought2 = 0
var hero2alreadyBought1 = 0
var hero2alreadyBought2 = 0
var hero3alreadyBought1 = 0
var hero3alreadyBought2 = 0

var hero1Upgrade = false
var hero2Upgrade = false
var hero3Upgrade = false
var hero1Stats = GameState.current_character_stats[0]
var hero2Stats = GameState.current_character_stats[1]
var hero3Stats = GameState.current_character_stats[2]
var hero1Level = GameState.current_character_levels[0]
var hero2Level = GameState.current_character_levels[1]
var hero3Level = GameState.current_character_levels[2]
var levelLimit = 7
var upgradeToken = 3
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
var hero1StatArray :Array = [hero1Health, hero1Attack, hero1Defense, 0]
var hero2StatArray :Array = [hero2Health, hero2Attack, hero2Defense, 1]
var hero3StatArray :Array = [hero3Health, hero3Attack, hero3Defense, 2]
var heroSelected :float = 0

func _process(_delta: float) -> void:
	alreadyBought()
	abilityChecker()
	$upgradeTokens.text = str(upgradeToken) + " upgrade tokens"
	if(upgradeToken == 0):
		blur.visible = true
		proceed.modulate = Color("00d616ff")
		$upgrades/proceedLabel/proceedButton.visible = true
	else: 
		blur.visible = false
		proceed.modulate = Color("414141")


func alreadyBought() -> void:
	if(currHero == 1 && hero1alreadyBought1 == 1):
		$upgrades/abilityUpgrade1.disabled = true
	elif(currHero == 1 && hero1alreadyBought1 == 0):
		$upgrades/abilityUpgrade1.disabled = false
	if(currHero == 1 && hero1alreadyBought2 == 1):
		$upgrades/abilityUpgrade2.disabled = true	
	elif(currHero == 1 && hero1alreadyBought2 == 0):
		$upgrades/abilityUpgrade2.disabled = false
	if(currHero == 2 && hero2alreadyBought1 == 1):
		$upgrades/abilityUpgrade1.disabled = true
	elif(currHero == 2 && hero2alreadyBought1 == 0):
		$upgrades/abilityUpgrade1.disabled = false
	if(currHero == 2 && hero2alreadyBought2 == 1):
		$upgrades/abilityUpgrade2.disabled = true
	elif(currHero == 2 && hero2alreadyBought2 == 0):
		$upgrades/abilityUpgrade2.disabled = false
	if(currHero == 3 && hero3alreadyBought1 == 1):
		$upgrades/abilityUpgrade1.disabled = true
	elif(currHero == 3 && hero3alreadyBought1 == 0):
		$upgrades/abilityUpgrade1.disabled = false
	if(currHero == 3 && hero3alreadyBought2 == 1):
		$upgrades/abilityUpgrade2.disabled = true
	elif(currHero == 3 && hero3alreadyBought2 == 0):
		$upgrades/abilityUpgrade2.disabled = false


func abilityChecker() -> void:
	if(currHero == 1):
		if(GameState.unlocked_cards[0].size() > 0):
			var hero1CardCheck = GameState.unlocked_cards[0][0]
			var hero1CardCheck2 = GameState.unlocked_cards[0][1]
			abilText = $upgrades/abilityUpgrade1.text
			abilText2 = $upgrades/abilityUpgrade2.text
			if(hero1CardCheck == abilText|| hero1CardCheck2 == abilText):
				$upgrades/abilityUpgrade1.disabled = true
			if(hero1CardCheck == abilText2|| hero1CardCheck2 == abilText2):
				$upgrades/abilityUpgrade2.disabled = true
	if(currHero == 2):
		if(GameState.unlocked_cards[1].size() > 0):
			var hero2CardCheck = GameState.unlocked_cards[1][0]
			var hero2CardCheck2 = GameState.unlocked_cards[1][1]
			abilText = $upgrades/abilityUpgrade1.text
			abilText2 = $upgrades/abilityUpgrade2.text
			print(hero2CardCheck + " " + hero2CardCheck2)
			if(hero2CardCheck == abilText || hero2CardCheck2 == abilText):
				$upgrades/abilityUpgrade1.disabled = true
			if(hero2CardCheck == abilText2|| hero2CardCheck2 == abilText2):
				$upgrades/abilityUpgrade2.disabled = true
	if(currHero == 3):
		if(GameState.unlocked_cards[2].size() > 0):
			var hero3CardCheck = GameState.unlocked_cards[2][0]
			var hero3CardCheck2 = GameState.unlocked_cards[2][1]
			abilText = $upgrades/abilityUpgrade1.text
			abilText2 = $upgrades/abilityUpgrade2.text
			if(hero3CardCheck == abilText|| hero3CardCheck2 == abilText):
				$upgrades/abilityUpgrade1.disabled = true
			if(hero3CardCheck == abilText2|| hero3CardCheck2 == abilText2):
				$upgrades/abilityUpgrade2.disabled = true
		
func _on_hero_1_pressed() -> void:
	SFX[0].play()
	$healthStat.text = str(hero1Health)
	$attackStat.text = str(hero1Attack)
	$upgrades/heroLevel.text = "Hero Lvl: " + str(hero1Level)
	if (hero1Level == levelLimit):
		$upgradeHero.text = "Max Level"
	else:
		$upgradeHero.text = "Upgrade hero"
	currHero = 1
	health_stat.show()
	attackStat.show()

func _on_hero_2_pressed() -> void:
	print()
	$upgrades/abilityUpgrade1.disabled = false
	$upgrades/abilityUpgrade2.disabled = false

	SFX[0].play()
	$healthStat.text = str(hero2Health)
	$attackStat.text = str(hero2Attack)
	$upgrades/heroLevel.text = "Hero Lvl: " + str(hero2Level)
	currHero = 2
	if (hero2Level == levelLimit):
		$upgradeHero.text = "Max Level"
	else:
		$upgradeHero.text = "Upgrade hero"
	health_stat.show()
	attackStat.show()

func _on_hero_3_pressed() -> void:
	SFX[0].play()
	$healthStat.text = str(hero3Health)
	$attackStat.text = str(hero3Attack)
	$upgrades/heroLevel.text = "Hero Lvl: " + str(hero3Level)
	currHero = 3
	if (hero3Level == levelLimit):
		$upgradeHero.text = "Max Level"
	else:
		$upgradeHero.text = "Upgrade hero"
	health_stat.show()
	attackStat.show()

func _on_upgrade_hero_pressed() -> void:
	if heroSelected == 0:
		if currHero == 1 && upgradeToken >= 1 && hero1Level != levelLimit:
			SFX[1].play()
			hero1Health = snapped(hero1Health * 1.25, 0.1)
			hero1Attack = snapped(hero1Attack * 1.25, 0.1)
			hero1Stats[0] = snapped(hero1Stats[0] * 1.25, 0.1)
			hero1Stats[1] = snapped(hero1Stats[1] * 1.25, 0.1)
			hero1Level += 1
			$upgrades/heroLevel.text = "Hero Lvl: " + str(hero1Level)
			hero1StatArray = [hero1Health, hero1Attack, hero1Defense, 0]
			$attackStat.text = str(hero1Attack)
			$healthStat.text = str(hero1Health)
			upgradeToken -= 1
			$upgradeTokens.text = str(upgradeToken) + " upgrade tokens"
			hero1Upgrade = true
		elif currHero == 2 && upgradeToken >= 1 && hero2Level != levelLimit:
			SFX[1].play()
			hero2Attack = snapped(hero2Attack * 1.25, 0.1)
			hero2Health = snapped(hero2Health * 1.25, 0.1)
			hero2Stats[0] = snapped(hero2Stats[0] * 1.25, 0.1)
			hero2Stats[1] = snapped(hero2Stats[1] * 1.25, 0.1)
			hero2Level += 1
			$upgrades/heroLevel.text = "Hero Lvl: " + str(hero2Level)
			hero2StatArray = [hero2Health, hero2Attack, hero2Defense, 1]
			$attackStat.text = str(hero2Attack)
			$healthStat.text = str(hero2Health)
			upgradeToken -= 1
			$upgradeTokens.text = str(upgradeToken) + " upgrade tokens"
			hero2Upgrade = true
		elif currHero == 3 && upgradeToken >= 1 && hero3Level != levelLimit:
			SFX[1].play()
			hero3Attack = snapped(hero3Attack * 1.25, 0.1)
			hero3Health = snapped(hero3Health * 1.25, 0.1)
			hero3Stats[0] = snapped(hero3Stats[0] * 1.25, 0.1)
			hero3Stats[1] = snapped(hero3Stats[1] * 1.25, 0.1)
			hero3Level += 1
			$upgrades/heroLevel.text = "Hero Lvl: " + str(hero3Level)
			hero3StatArray = [hero3Health, hero3Attack, hero3Defense, 2]
			hero3Upgrade = true
			$attackStat.text = str(hero3Attack)
			$healthStat.text = str(hero3Health)
			upgradeToken -= 1
			$upgradeTokens.text = str(upgradeToken) + " upgrade tokens"
			#make the upgrade button red or maybe a breaking animation?
		else: 
			if(hero1Level == levelLimit || hero2Level == levelLimit || hero3Level == levelLimit):
				$upgradeHero.text = "Max hero level!"
				$upgradeHero.modulate = Color("c22200")
				await get_tree().create_timer(1.0).timeout 
				$upgradeHero.modulate = Color("ffff")
				await get_tree().create_timer(1.0).timeout 
				$upgradeHero.modulate = Color("c22200")
				await get_tree().create_timer(1.0).timeout 
				$upgradeHero.modulate = Color("ffff")
				$upgradeHero.text = "Max Level"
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
	if currHero == 1 && upgradeToken >= 1 && hero1Level != levelLimit:
		$attackStat.text = str(snapped(hero1Attack * 1.25, 0.1))
		$healthStat.text = str(snapped(hero1Health * 1.25, 0.1))
		$attackStat.modulate = Color("00ff8c")
		$healthStat.modulate = Color("00ff8c")
	if currHero == 2 && upgradeToken >= 1 && hero2Level != levelLimit:
		$attackStat.text = str(snapped(hero2Attack * 1.25, 0.1))
		$healthStat.text = str(snapped(hero2Health * 1.25, 0.1))
		$attackStat.modulate = Color("00ff8c")
		$healthStat.modulate = Color("00ff8c")
	if currHero == 3 && upgradeToken >= 1 && hero3Level != levelLimit:
		$attackStat.text = str(snapped(hero3Attack * 1.25, 0.1))
		$healthStat.text = str(snapped(hero3Health * 1.25, 0.1))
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
	if currHero == 1 && upgradeToken >= 1 && hero1alreadyBought1 == 0:
		SFX[1].play()
		upgradeToken -= 1
		$upgradeTokens.text = str(upgradeToken) + " upgrade tokens"
		hero1Ability1 = true
		hero1AbilArray[0] = abilityText.text
		hero1alreadyBought1 = 1
		$upgrades/abilityUpgrade1.disabled = true
	elif currHero == 2 && upgradeToken >= 1 && hero2alreadyBought1 == 0:
		SFX[1].play()
		upgradeToken -= 1
		$upgradeTokens.text = str(upgradeToken) + " upgrade tokens"
		hero2Ability1 = true
		hero2AbilArray[0] = abilityText.text
		hero2alreadyBought1 = 1
		$upgrades/abilityUpgrade1.disabled = true
	elif currHero == 3 && upgradeToken >= 1 && hero3alreadyBought1 == 0:
		SFX[1].play()
		upgradeToken -= 1
		$upgradeTokens.text = str(upgradeToken) + " upgrade tokens"
		hero3Ability1 = true
		hero3AbilArray[0] = abilityText.text
		hero3alreadyBought1 = 1
		$upgrades/abilityUpgrade1.disabled = true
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

func _on_ability_upgrade_2_pressed() -> void:
	if currHero == 1 && upgradeToken >= 1 && hero1alreadyBought2 == 0:
		SFX[1].play()
		upgradeToken -= 1
		$upgradeTokens.text = str(upgradeToken) + " upgrade tokens"
		hero1Ability1 = true
		hero1Abil2Array[0] = abilityText2.text
		hero1alreadyBought2	 = 1
		$upgrades/abilityUpgrade2.disabled = true
	elif currHero == 2 && upgradeToken >= 1 && hero2alreadyBought2 == 0:
		SFX[1].play()
		upgradeToken -= 1
		$upgradeTokens.text = str(upgradeToken) + " upgrade tokens"
		hero2Ability2 = true
		hero2Abil2Array[0] = abilityText2.text
		hero2alreadyBought2 = 1	
		$upgrades/abilityUpgrade2.disabled = true
	elif currHero == 3 && upgradeToken >= 1 && hero3alreadyBought2 == 0:
		SFX[1].play()
		upgradeToken -= 1
		$upgradeTokens.text = str(upgradeToken) + " upgrade tokens"
		hero3Abil2Array[0] = abilityText2.text
		hero3Ability2 = true
		hero3alreadyBought2 = 1
		$upgrades/abilityUpgrade2.disabled = true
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
	if (upgradeToken <= 0):
		SFX[2].play()
		print(upgradeToken)
		if GameState.current_room_type in GameState.available_basic_room_types:
			GameState.available_basic_room_types.erase(GameState.current_room_type)
		else:
			GameState.available_advanced_room_types.erase(GameState.current_room_type)
		var rooms: Array[String]
		if GameState.current_level < 10:
			rooms = GameState.available_basic_room_types
		else:
			rooms = GameState.available_advanced_room_types
			
		
		if rooms.size() >= 0:
			if GameState.current_level <= 25:
				GameState.current_room_type = rooms[randi_range(0, rooms.size()-1)]
			else:
				GameState.current_room_type = "dragons_den"
			
			GameState.current_character_levels = [hero1Level, hero2Level, hero3Level]
			GameState.current_character_stats[0] = [hero1Health, hero1Attack, hero1Defense]
			GameState.current_character_stats[1] = [hero2Health, hero2Attack, hero2Defense]
			GameState.current_character_stats[2] = [hero3Health, hero3Attack, hero3Defense]
			
			if(hero1Ability1 == true || hero1Ability2 == true):
				GameState.new_unlock_cards.append(hero1AbilArray)
				GameState.new_unlock_cards.append(hero1Abil2Array)
			if(hero2Ability1 == true || hero2Ability2 == true):
				GameState.new_unlock_cards.append(hero2AbilArray)
				GameState.new_unlock_cards.append(hero2Abil2Array)
			if(hero3Ability1 == true || hero3Ability2 == true):
				GameState.new_unlock_cards.append(hero3AbilArray)
				GameState.new_unlock_cards.append(hero3Abil2Array)
			if(upgradeToken == 0):
				transitions.start_dungeon(get_tree())
		else:
			push_error("No Available Room Types")
	else:
		push_error("Cannot Proceed Invalid Token Amount")
