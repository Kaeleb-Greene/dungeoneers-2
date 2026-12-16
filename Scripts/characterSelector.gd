

extends Panel

@onready var char1 = $character1Button
@onready var char2 = $character2Button
@onready var char3 = $character3Button
@onready var SFX = get_node("../ClickCard")
var charFilled = false
var charStats = preload("res://Scripts/Dungeon/dungeon_gen.gd").new()
var characterArray: Array = ["knight", "wizard", "cleric", "barbarian", "archer", "alchemist", "necromancer", "huntsman", "druid", "dwarf", "rogue", "landon"]
var infoStats: Array = []

func _ready() -> void:
	getCharStats()
	
func _process(_delta: float) -> void:
	if(GameState.selected_party[0] != "" && GameState.selected_party[1] != "" && GameState.selected_party[2] != ""):
		$ScrollContainer.modulate = Color("414141")
	else:
		$ScrollContainer.modulate = Color("FFFF")

func getCharStats() -> void:
		for i in characterArray.size():
			var characterName = characterArray[i]
			infoStats = charStats.get_entity_stats(characterArray[i])
			var path = ("ScrollContainer/GridContainer/" + characterName + "/" + characterName + "Info/" + characterName + "Attack")
			var path2 = ("ScrollContainer/GridContainer/" + characterName + "/" + characterName + "Info/" + characterName + "Health")
			var attackText = get_node(path)
			var healthText = get_node(path2)
			healthText.text = str(infoStats[0])
			attackText.text = str(infoStats[1])
			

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

func _on_wizard_button_mouse_entered() -> void:
		$ScrollContainer/GridContainer/wizard/wizardInfo.visible = true
		
func _on_wizard_info_mouse_exited() -> void:
		$ScrollContainer/GridContainer/wizard/wizardInfo.visible = false

func _on_knight_button_mouse_entered() -> void:
		$ScrollContainer/GridContainer/knight/knightInfo.visible = true

func _on_knight_info_mouse_exited() -> void:
		$ScrollContainer/GridContainer/knight/knightInfo.visible = false

func _on_cleric_button_mouse_entered() -> void:
		$ScrollContainer/GridContainer/cleric/clericInfo.visible = true

func _on_cleric_info_mouse_exited() -> void:
		$ScrollContainer/GridContainer/cleric/clericInfo.visible = false
	
func _on_barbarian_button_mouse_entered() -> void:
		$ScrollContainer/GridContainer/barbarian/barbarianInfo.visible = true
		
func _on_barbarian_info_mouse_exited() -> void:
		$ScrollContainer/GridContainer/barbarian/barbarianInfo.visible = false


func _on_archer_button_mouse_entered() -> void:
		$ScrollContainer/GridContainer/archer/archerInfo.visible = true


func _on_archer_info_mouse_exited() -> void:
		$ScrollContainer/GridContainer/archer/archerInfo.visible = false
		
func _on_alchemist_button_mouse_entered() -> void:
	$ScrollContainer/GridContainer/alchemist/alchemistInfo.visible = true

func _on_alchemist_info_mouse_exited() -> void:
	$ScrollContainer/GridContainer/alchemist/alchemistInfo.visible = false


func _on_necromancer_button_mouse_entered() -> void:
	$ScrollContainer/GridContainer/necromancer/necromancerInfo.visible = true

func _on_necromancer_info_mouse_exited() -> void:
	$ScrollContainer/GridContainer/necromancer/necromancerInfo.visible = false


func _on_huntsman_button_mouse_entered() -> void:
	$ScrollContainer/GridContainer/huntsman/huntsmanInfo.visible = true

func _on_huntsman_info_mouse_exited() -> void:
	$ScrollContainer/GridContainer/huntsman/huntsmanInfo.visible = false


func _on_druid_button_mouse_entered() -> void:
	$ScrollContainer/GridContainer/druid/druidInfo.visible = true

func _on_druid_info_mouse_exited() -> void:
	$ScrollContainer/GridContainer/druid/druidInfo.visible = false


func _on_dwarf_button_mouse_entered() -> void:
	$ScrollContainer/GridContainer/dwarf/dwarfInfo.visible = true

func _on_dwarf_info_mouse_exited() -> void:
	$ScrollContainer/GridContainer/dwarf/dwarfInfo.visible = false


func _on_rogue_button_mouse_entered() -> void:
	$ScrollContainer/GridContainer/rogue/rogueInfo.visible = true

func _on_rogue_info_mouse_exited() -> void:
	$ScrollContainer/GridContainer/rogue/rogueInfo.visible = false


func _on_landon_button_mouse_entered() -> void:
	$ScrollContainer/GridContainer/landon/landonInfo.visible = true

func _on_landon_info_mouse_exited() -> void:
	$ScrollContainer/GridContainer/landon/landonInfo.visible = false


func _on_knight_info_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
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

func _on_wizard_info_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			SFX.play()
			charFilled = false
			if(GameState.selected_party[0] == "" && charFilled == false):
				GameState.selected_party[0] = "wizard"
				charFilled = true
				char1.icon = load("res://Assets/Sprites/Characters/wizard_Character_Sheet.png")
			if(GameState.selected_party[1] == "" && charFilled == false):
				GameState.selected_party[1] = "wizard"
				charFilled = true
				char2.icon = load("res://Assets/Sprites/Characters/wizard_Character_Sheet.png")
			if(GameState.selected_party[2] == "" && charFilled == false):
				GameState.selected_party[2] = "wizard"
				charFilled = true
				char3.icon = load("res://Assets/Sprites/Characters/wizard_Character_Sheet.png")


func _on_cleric_info_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			SFX.play()
			charFilled = false
			if(GameState.selected_party[0] == "" && charFilled == false):
				GameState.selected_party[0] = "cleric"
				charFilled = true
				char1.icon = load("res://Assets/Sprites/Characters/cleric_Character_Sheet.png")
			if(GameState.selected_party[1] == "" && charFilled == false):
				GameState.selected_party[1] = "cleric"
				charFilled = true
				char2.icon = load("res://Assets/Sprites/Characters/cleric_Character_Sheet.png")
			if(GameState.selected_party[2] == "" && charFilled == false):
				GameState.selected_party[2] = "cleric"
				charFilled = true
				char3.icon = load("res://Assets/Sprites/Characters/cleric_Character_Sheet.png")


func _on_barbarian_info_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			SFX.play()
			charFilled = false
			if(GameState.selected_party[0] == "" && charFilled == false):
				GameState.selected_party[0] = "barbarian"
				charFilled = true
				char1.icon = load("res://Assets/Sprites/Characters/barbarian_Character_Sheet.png")
			if(GameState.selected_party[1] == "" && charFilled == false):
				GameState.selected_party[1] = "barbarian"
				charFilled = true
				char2.icon = load("res://Assets/Sprites/Characters/barbarian_Character_Sheet.png")
			if(GameState.selected_party[2] == "" && charFilled == false):
				GameState.selected_party[2] = "barbarian"
				charFilled = true
				char3.icon = load("res://Assets/Sprites/Characters/barbarian_Character_Sheet.png")


func _on_archer_info_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			SFX.play()
			charFilled = false
			if(GameState.selected_party[0] == "" && charFilled == false):
				GameState.selected_party[0] = "archer"
				charFilled = true
				char1.icon = load("res://Assets/Sprites/Characters/archer_Character_Sheet.png")
			if(GameState.selected_party[1] == "" && charFilled == false):
				GameState.selected_party[1] = "archer"
				charFilled = true
				char2.icon = load("res://Assets/Sprites/Characters/archer_Character_Sheet.png")
			if(GameState.selected_party[2] == "" && charFilled == false):
				GameState.selected_party[2] = "archer"
				charFilled = true
				char3.icon = load("res://Assets/Sprites/Characters/archer_Character_Sheet.png")


func _on_alchemist_info_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			SFX.play()
			charFilled = false
			if(GameState.selected_party[0] == "" && charFilled == false):
				GameState.selected_party[0] = "alchemist"
				charFilled = true
				char1.icon = load("res://Assets/Sprites/Characters/alchemist_Character_Sheet.png")
			if(GameState.selected_party[1] == "" and charFilled == false):
				GameState.selected_party[1] = "alchemist"
				charFilled = true
				char2.icon = load("res://Assets/Sprites/Characters/alchemist_Character_Sheet.png")
			if(GameState.selected_party[2] == "" and charFilled == false):
				GameState.selected_party[2] = "alchemist"
				charFilled = true
				char3.icon = load("res://Assets/Sprites/Characters/alchemist_Character_Sheet.png")


func _on_necromancer_info_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			SFX.play()
			charFilled = false
			if(GameState.selected_party[0] == "" and charFilled == false):
				GameState.selected_party[0] = "necromancer"
				charFilled = true
				char1.icon = load("res://Assets/Sprites/Characters/necromancer_Character_Sheet.png")
			if(GameState.selected_party[1] == "" and charFilled == false):
				GameState.selected_party[1] = "necromancer"
				charFilled = true
				char2.icon = load("res://Assets/Sprites/Characters/necromancer_Character_Sheet.png")
			if(GameState.selected_party[2] == "" and charFilled == false):
				GameState.selected_party[2] = "necromancer"
				charFilled = true
				char3.icon = load("res://Assets/Sprites/Characters/necromancer_Character_Sheet.png")


func _on_huntsman_info_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			SFX.play()
			charFilled = false
			if(GameState.selected_party[0] == "" and charFilled == false):
				GameState.selected_party[0] = "huntsman"
				charFilled = true
				char1.icon = load("res://Assets/Sprites/Characters/huntsman_Character_Sheet.png")
			if(GameState.selected_party[1] == "" and charFilled == false):
				GameState.selected_party[1] = "huntsman"
				charFilled = true
				char2.icon = load("res://Assets/Sprites/Characters/huntsman_Character_Sheet.png")
			if(GameState.selected_party[2] == "" and charFilled == false):
				GameState.selected_party[2] = "huntsman"
				charFilled = true
				char3.icon = load("res://Assets/Sprites/Characters/huntsman_Character_Sheet.png")


func _on_druid_info_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			SFX.play()
			charFilled = false
			if(GameState.selected_party[0] == "" and charFilled == false):
				GameState.selected_party[0] = "druid"
				charFilled = true
				char1.icon = load("res://Assets/Sprites/Characters/druid_Character_Sheet.png")
			if(GameState.selected_party[1] == "" and charFilled == false):
				GameState.selected_party[1] = "druid"
				charFilled = true
				char2.icon = load("res://Assets/Sprites/Characters/druid_Character_Sheet.png")
			if(GameState.selected_party[2] == "" and charFilled == false):
				GameState.selected_party[2] = "druid"
				charFilled = true
				char3.icon = load("res://Assets/Sprites/Characters/druid_Character_Sheet.png")


func _on_dwarf_info_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			SFX.play()
			charFilled = false
			if(GameState.selected_party[0] == "" and charFilled == false):
				GameState.selected_party[0] = "dwarf"
				charFilled = true
				char1.icon = load("res://Assets/Sprites/Characters/dwarf_Character_Sheet.png")
			if(GameState.selected_party[1] == "" and charFilled == false):
				GameState.selected_party[1] = "dwarf"
				charFilled = true
				char2.icon = load("res://Assets/Sprites/Characters/dwarf_Character_Sheet.png")
			if(GameState.selected_party[2] == "" and charFilled == false):
				GameState.selected_party[2] = "dwarf"
				charFilled = true
				char3.icon = load("res://Assets/Sprites/Characters/dwarf_Character_Sheet.png")


func _on_rogue_info_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			SFX.play()
			charFilled = false
			if(GameState.selected_party[0] == "" and charFilled == false):
				GameState.selected_party[0] = "rogue"
				charFilled = true
				char1.icon = load("res://Assets/Sprites/Characters/rogue_Character_Sheet.png")
			if(GameState.selected_party[1] == "" and charFilled == false):
				GameState.selected_party[1] = "rogue"
				charFilled = true
				char2.icon = load("res://Assets/Sprites/Characters/rogue_Character_Sheet.png")
			if(GameState.selected_party[2] == "" and charFilled == false):
				GameState.selected_party[2] = "rogue"
				charFilled = true
				char3.icon = load("res://Assets/Sprites/Characters/rogue_Character_Sheet.png")


func _on_landon_info_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			SFX.play()
			charFilled = false
			if(GameState.selected_party[0] == "" and charFilled == false):
				GameState.selected_party[0] = "landon"
				charFilled = true
				char1.icon = load("res://Assets/Sprites/Characters/landon_Character_Sheet.png")
			if(GameState.selected_party[1] == "" and charFilled == false):
				GameState.selected_party[1] = "landon"
				charFilled = true
				char2.icon = load("res://Assets/Sprites/Characters/landon_Character_Sheet.png")
			if(GameState.selected_party[2] == "" and charFilled == false):
				GameState.selected_party[2] = "landon"
				charFilled = true
				char3.icon = load("res://Assets/Sprites/Characters/landon_Character_Sheet.png")
