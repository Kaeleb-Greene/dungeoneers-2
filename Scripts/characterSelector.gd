

extends Panel

@onready var char1 = $character1Button
@onready var char2 = $character2Button
@onready var char3 = $character3Button
@onready var SFX = get_node("../ClickCard")
var charFilled = false

func _process(_delta: float) -> void:
	if(GameState.selected_party[0] != "" && GameState.selected_party[1] != "" && GameState.selected_party[2] != ""):
		$ScrollContainer.modulate = Color("414141")
	else:
		$ScrollContainer.modulate = Color("FFFF")

func _on_archer_button_pressed() -> void:
	SFX.play()
	charFilled = false
	print("test")
	if(GameState.selected_party[0] == "" && charFilled == false):
		print("1st if statement")
		print("archer in 1st slot work")
		GameState.selected_party[0] = "archer"
		charFilled = true
		char1.icon = load("res://Assets/Sprites/Characters/archer_Character_Sheet.png")
		print(GameState.selected_party[0])
	if(GameState.selected_party[1] == "" && charFilled == false):
		GameState.selected_party[1] = "archer"
		charFilled = true
		print("archer in 2nd slot work")
		char2.icon = load("res://Assets/Sprites/Characters/archer_Character_Sheet.png")
		print(GameState.selected_party[1])
	if(GameState.selected_party[2] == "" && charFilled == false):
		GameState.selected_party[2] = "archer"
		charFilled = true
		print("archer in 3rd slot work")
		char3.icon = load("res://Assets/Sprites/Characters/archer_Character_Sheet.png")
		print("3rd if statement")
		print(GameState.selected_party[2])

func _on_barbarian_button_pressed() -> void:
	SFX.play()
	charFilled = false
	print("test")
	if(GameState.selected_party[0] == "" && charFilled == false):
		print("1st if statement")
		print("archer in 1st slot work")
		GameState.selected_party[0] = "barbarian"
		charFilled = true
		char1.icon = load("res://Assets/Sprites/Characters/barbarian_Character_Sheet.png")
		print(GameState.selected_party[0])
	if(GameState.selected_party[1] == "" && charFilled == false):
		GameState.selected_party[1] = "barbarian"
		charFilled = true
		print("archer in 2nd slot work")
		char2.icon = load("res://Assets/Sprites/Characters/barbarian_Character_Sheet.png")
		print(GameState.selected_party[1])
	if(GameState.selected_party[2] == "" && charFilled == false):
		GameState.selected_party[2] = "barbarian"
		charFilled = true
		print("archer in 3rd slot work")
		char3.icon = load("res://Assets/Sprites/Characters/barbarian_Character_Sheet.png")
		print("3rd if statement")
		print(GameState.selected_party[2])

func _on_druid_button_pressed() -> void:
	SFX.play()
	charFilled = false
	print("test")
	if(GameState.selected_party[0] == "" && charFilled == false):
		print("1st if statement")
		print("archer in 1st slot work")
		GameState.selected_party[0] = "druid"
		charFilled = true
		char1.icon = load("res://Assets/Sprites/Characters/druid_Character_Sheet.png")
		print(GameState.selected_party[0])
	if(GameState.selected_party[1] == "" && charFilled == false):
		GameState.selected_party[1] = "druid"
		charFilled = true
		print("archer in 2nd slot work")
		char2.icon = load("res://Assets/Sprites/Characters/druid_Character_Sheet.png")
		print(GameState.selected_party[1])
	if(GameState.selected_party[2] == "" && charFilled == false):
		GameState.selected_party[2] = "druid"
		charFilled = true
		print("archer in 3rd slot work")
		char3.icon = load("res://Assets/Sprites/Characters/druid_Character_Sheet.png")
		print("3rd if statement")
		print(GameState.selected_party[2])

func _on_dwarf_button_pressed() -> void:
	SFX.play()
	charFilled = false
	print("test")
	if(GameState.selected_party[0] == "" && charFilled == false):
		print("1st if statement")
		print("archer in 1st slot work")
		GameState.selected_party[0] = "dwarf"
		charFilled = true
		char1.icon = load("res://Assets/Sprites/Characters/dwarf_Character_Sheet.png")
		print(GameState.selected_party[0])
	if(GameState.selected_party[1] == "" && charFilled == false):
		GameState.selected_party[1] = "dwarf"
		charFilled = true
		print("archer in 2nd slot work")
		char2.icon = load("res://Assets/Sprites/Characters/dwarf_Character_Sheet.png")
		print(GameState.selected_party[1])
	if(GameState.selected_party[2] == "" && charFilled == false):
		GameState.selected_party[2] = "dwarf"
		charFilled = true
		print("archer in 3rd slot work")
		char3.icon = load("res://Assets/Sprites/Characters/dwarf_Character_Sheet.png")
		print("3rd if statement")
		print(GameState.selected_party[2])

func _on_necromancer_button_pressed() -> void:
	SFX.play()
	charFilled = false
	print("test")
	if(GameState.selected_party[0] == "" && charFilled == false):
		print("1st if statement")
		print("archer in 1st slot work")
		GameState.selected_party[0] = "necromancer"
		charFilled = true
		char1.icon = load("res://Assets/Sprites/Characters/necromancer_Character_Sheet.png")
		print(GameState.selected_party[0])
	if(GameState.selected_party[1] == "" && charFilled == false):
		GameState.selected_party[1] = "necromancer"
		charFilled = true
		print("archer in 2nd slot work")
		char2.icon = load("res://Assets/Sprites/Characters/necromancer_Character_Sheet.png")
		print(GameState.selected_party[1])
	if(GameState.selected_party[2] == "" && charFilled == false):
		GameState.selected_party[2] = "necromancer"
		charFilled = true
		print("archer in 3rd slot work")
		char3.icon = load("res://Assets/Sprites/Characters/necromancer_Character_Sheet.png")
		print("3rd if statement")
		print(GameState.selected_party[2])

func _on_rogue_button_pressed() -> void:
	SFX.play()
	charFilled = false
	print("test")
	if(GameState.selected_party[0] == "" && charFilled == false):
		print("1st if statement")
		print("archer in 1st slot work")
		GameState.selected_party[0] = "rogue"
		charFilled = true
		char1.icon = load("res://Assets/Sprites/Characters/rogue_Character_Sheet.png")
		print(GameState.selected_party[0])
	if(GameState.selected_party[1] == "" && charFilled == false):
		GameState.selected_party[1] = "rogue"
		charFilled = true
		print("archer in 2nd slot work")
		char2.icon = load("res://Assets/Sprites/Characters/rogue_Character_Sheet.png")
		print(GameState.selected_party[1])
	if(GameState.selected_party[2] == "" && charFilled == false):
		GameState.selected_party[2] = "rogue"
		charFilled = true
		print("archer in 3rd slot work")
		char3.icon = load("res://Assets/Sprites/Characters/rogue_Character_Sheet.png")
		print("3rd if statement")
		print(GameState.selected_party[2])

func _on_wizard_button_pressed() -> void:
	SFX.play()
	charFilled = false
	print("test")
	if(GameState.selected_party[0] == "" && charFilled == false):
		print("1st if statement")
		print("archer in 1st slot work")
		GameState.selected_party[0] = "wizard"
		charFilled = true
		char1.icon = load("res://Assets/Sprites/Characters/wizard_Character_Sheet.png")
		print(GameState.selected_party[0])
	if(GameState.selected_party[1] == "" && charFilled == false):
		GameState.selected_party[1] = "wizard"
		charFilled = true
		print("archer in 2nd slot work")
		char2.icon = load("res://Assets/Sprites/Characters/wizard_Character_Sheet.png")
		print(GameState.selected_party[1])
	if(GameState.selected_party[2] == "" && charFilled == false):
		GameState.selected_party[2] = "wizard"
		charFilled = true
		print("archer in 3rd slot work")
		char3.icon = load("res://Assets/Sprites/Characters/wizard_Character_Sheet.png")
		print("3rd if statement")
		print(GameState.selected_party[2])

func _on_character_1_button_pressed() -> void:
	SFX.play()
	char1.icon = load("")
	GameState.selected_party[0] = ""

func _on_character_2_button_pressed() -> void:
	SFX.play()
	char2.icon = load("")
	GameState.selected_party[1] = ""

func _on_character_3_button_pressed() -> void:
	SFX.play()
	char3.icon = load("")
	GameState.selected_party[2] = ""

func _on_landon_button_pressed() -> void:
	SFX.play()
	charFilled = false
	if(GameState.selected_party[0] == "" && charFilled == false):
		GameState.selected_party[0] = "landon"
		charFilled = true
		char1.icon = load("res://Assets/Sprites/Characters/landon_Character_Sheet.png")
		print(GameState.selected_party[0])
	if(GameState.selected_party[1] == "" && charFilled == false):
		GameState.selected_party[1] = "landon"
		charFilled = true
		char2.icon = load("res://Assets/Sprites/Characters/landon_Character_Sheet.png")
	if(GameState.selected_party[2] == "" && charFilled == false):
		GameState.selected_party[2] = "landon"
		charFilled = true
		char3.icon = load("res://Assets/Sprites/Characters/landon_Character_Sheet.png")
		print(GameState.selected_party[2])

func _on_knight_button_pressed() -> void:
	SFX.play()
	charFilled = false
	if(GameState.selected_party[0] == "" && charFilled == false):
		GameState.selected_party[0] = "knight"
		charFilled = true
		char1.icon = load("res://Assets/Sprites/Characters/knight_Character_Sheet.png")
		print(GameState.selected_party[0])
	if(GameState.selected_party[1] == "" && charFilled == false):
		GameState.selected_party[1] = "knight"
		charFilled = true
		char2.icon = load("res://Assets/Sprites/Characters/knight_Character_Sheet.png")
	if(GameState.selected_party[2] == "" && charFilled == false):
		GameState.selected_party[2] = "knight"
		charFilled = true
		char3.icon = load("res://Assets/Sprites/Characters/knight_Character_Sheet.png")
		print(GameState.selected_party[2])

func _on_huntsman_button_pressed() -> void:
	SFX.play()
	charFilled = false
	if(GameState.selected_party[0] == "" && charFilled == false):
		GameState.selected_party[0] = "huntsman"
		charFilled = true
		char1.icon = load("res://Assets/Sprites/Characters/huntsman_Character_Sheet.png")
		print(GameState.selected_party[0])
	if(GameState.selected_party[1] == "" && charFilled == false):
		GameState.selected_party[1] = "huntsman"
		charFilled = true
		char2.icon = load("res://Assets/Sprites/Characters/huntsman_Character_Sheet.png")
	if(GameState.selected_party[2] == "" && charFilled == false):
		GameState.selected_party[2] = "huntsman"
		charFilled = true
		char3.icon = load("res://Assets/Sprites/Characters/huntsman_Character_Sheet.png")
		print(GameState.selected_party[2])

func _on_alchemist_button_pressed() -> void:
	SFX.play()
	charFilled = false
	if(GameState.selected_party[0] == "" && charFilled == false):
		GameState.selected_party[0] = "alchemist"
		charFilled = true
		char1.icon = load("res://Assets/Sprites/Characters/alchemist_Character_Sheet.png")
		print(GameState.selected_party[0])
	if(GameState.selected_party[1] == "" && charFilled == false):
		GameState.selected_party[1] = "alchemist"
		charFilled = true
		char2.icon = load("res://Assets/Sprites/Characters/alchemist_Character_Sheet.png")
	if(GameState.selected_party[2] == "" && charFilled == false):
		GameState.selected_party[2] = "alchemist"
		charFilled = true
		char3.icon = load("res://Assets/Sprites/Characters/alchemist_Character_Sheet.png")
		print(GameState.selected_party[2])

func _on_cleric_button_pressed() -> void:
	SFX.play()
	charFilled = false
	if(GameState.selected_party[0] == "" && charFilled == false):
		GameState.selected_party[0] = "cleric"
		charFilled = true
		char1.icon = load("res://Assets/Sprites/Characters/cleric_Character_Sheet.png")
		print(GameState.selected_party[0])
	if(GameState.selected_party[1] == "" && charFilled == false):
		GameState.selected_party[1] = "cleric"
		charFilled = true
		char2.icon = load("res://Assets/Sprites/Characters/cleric_Character_Sheet.png")
	if(GameState.selected_party[2] == "" && charFilled == false):
		GameState.selected_party[2] = "cleric"
		charFilled = true
		char3.icon = load("res://Assets/Sprites/Characters/cleric_Character_Sheet.png")
		print(GameState.selected_party[2])
