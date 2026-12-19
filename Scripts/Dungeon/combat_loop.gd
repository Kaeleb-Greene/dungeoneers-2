extends Node2D

# preload the scenes
const CHARACTER_SCENE = preload("res://Scenes/dungeon_character.tscn")
const COLLISION_MASK_CHARACTER = 1
const OUTLINE_NONE = Color(0.529, 0.529, 0.529, 1.0)
const OUTLINE_VALID = Color.GREEN
const OUTLINE_INVALID = Color.ORANGE_RED
const OUTLINE_HOVER = Color.WHITE

# preload the script for generation
var transitions = preload("res://Scripts/Control/transition.gd").new()
var dungeon_gen = preload("res://Scripts/Dungeon/dungeon_gen.gd").new()

# get the sliders
@onready var music_slider = get_node("pauseUI/optionsMenu/Panel/musicSlider")
@onready var sfx_slider = get_node("pauseUI/optionsMenu/Panel/sfxSlider")

# get the HUD and card slots
@onready var CONTROL: Node = $HUD
@onready var CAMERA: Node = $Camera2D
@onready var HITSTOP: Timer = $HitStopTimer

#Get the SFX
@onready var SFX: Array = [$WeakStrike, $IntermediateStrike, $HeavyStrike, $Healing, $Parry, $ArrowStrike, $PlayCard, $Mouse, $Explosion, $Error]

#Get the info tooltip scene for descriptions
@onready var info_tooltip = $InfoToolTip

var currently_hovered: Node = null

#init current level data
var current_level_index: int = 0
var current_level_data: Node = null
var current_level_is_boss: bool = false

# Will be used to track party types that will be carried in from the character selection menu
var selected_party: Array[String] = GameState.selected_party

#init transition based variables
var room_transitioning: bool = false

#init combat based variables
enum CombatState {
	IDLE,
	PLAYER_INPUT,
	SELECTING_TARGET,
	ENEMY_DELAY
}

var selected_card_key: String = ""
var selected_card_node: Node
var valid_targets: Array[Node] = []

#Stores original character colors to be restored
var combat_state: CombatState = CombatState.IDLE
var combat_loop = true;

var active_character: Node = null
var active_turn_index: int = 0

var party_queue: Array[Node] = []
var enemy_queue: Array[Node] = []
var turn_queue: Array[Node] = []

var card_key: String

var enemy_turn_timer: Timer

func _ready() -> void:
	music_slider.value = GameState.music_slider_value
	sfx_slider.value = GameState.sfx_slider_value
	
	#Create a timer for enemy turns
	enemy_turn_timer = Timer.new()
	enemy_turn_timer.wait_time = 1
	enemy_turn_timer.one_shot = true
	add_child(enemy_turn_timer)
	
	enemy_turn_timer.timeout.connect(_on_enemy_turn_timer_timeout)
	
	#party spawning
	spawn_party()
	
	#level creation
	init_new_room()
	
	if turn_queue.is_empty():
		combat_state = CombatState.IDLE
		combat_loop = false
		return
	
	active_character = turn_queue[0]
	start_current_turn()

func init_new_room():
	var floorCount: Label = $HUD/floorHUD/floorCounter
	if GameState.current_level <= 9:
		floorCount.text = "0%s" % str(GameState.current_level) 
	else:
		floorCount.text = str(GameState.current_level)
	var biomeDisplay: Label = $HUD/floorHUD/biomeDisplay
	if (GameState.current_room_type == "enchanted_library"):
		biomeDisplay.text = "enchanted library"
	elif (GameState.current_room_type == "hellscape"):
		biomeDisplay.text = "hades depth"
	elif (GameState.current_room_type == "cursed_tomb"):
		biomeDisplay.text = "cursed tomb"
	elif (GameState.current_room_type == "frozen_cavern"):
		biomeDisplay.text = "frostbit tundra"
	elif (GameState.current_room_type == "dragons_den"):
		biomeDisplay.text = "dragons den"
	else:
		biomeDisplay.text = GameState.current_room_type
	
	#get the level index
	current_level_index = GameState.current_level % 5
	current_level_data = get_node("Level"+str(current_level_index))
	
	current_level_is_boss = (GameState.current_level % 5 == 0)
	
	#enemy spawning
	if (current_level_index > 0) && (current_level_index != 0):
		spawn_enemies()
	else:
		spawn_boss()
	
func spawn_party() -> void:
	GameState.current_party.clear()
	
	#party spawning
	for i in selected_party.size():
		#instance the character scene
		var character = dungeon_gen.entity_spawn(CHARACTER_SCENE.instantiate(), true, selected_party[i], false, "")
		
		#Handle New Cards and Stats
		character.level = GameState.current_character_levels[i]
		
		if GameState.current_character_stats.size() > i:
			var saved_stats = GameState.current_character_stats[i]
			character.stats[0] = saved_stats[0]
			character.stats[1] = saved_stats[1]
			character.stats[2] = saved_stats[2]
			
			character.max_health = saved_stats[0]
		else:
			#First time spawning characters
			GameState.current_character_stats.append([
				character.max_health,
				character.stats[1],
				character.stats[2]
			])
		
		#connect clicked signal from character_controller
		var inspect_area = character.get_node("Area2D")
		
		inspect_area.input_pickable = true
		
		character.character_clicked.connect(_on_character_clicked)
		
		#connect death signal from character_controller
		character.died.connect(_on_character_died)		
		add_child(character)
		
		#Add the character to the active queues
		party_queue.append(character)
		turn_queue.append(character)
		
		GameState.current_party.append(character)

func spawn_summon(summon_type: String, group: String, _owner: Node) -> Node:
	#instance the summoned character scene
	var character = null
	
	if (group == "Party"):
		character = dungeon_gen.entity_spawn(CHARACTER_SCENE.instantiate(), true, summon_type, false, summon_type, _owner)
		
		if !is_instance_valid(character):
			push_error("Failed to spawn summon: " + summon_type)
			return null
		
		#connect death signal from character_controller
		character.died.connect(_on_character_died)		
		add_child(character)
		
		#Add the character to the active queues
		party_queue.append(character)
		
	elif (group == "Enemy"):
		character = dungeon_gen.entity_spawn(CHARACTER_SCENE.instantiate(), false, summon_type, false, summon_type, _owner)
		
		if !is_instance_valid(character):
			push_error("Failed to spawn summon: " + summon_type)
			return null
		
		#connect death signal from character_controller
		character.died.connect(_on_character_died)		
		add_child(character)
		
		#Add the character to the active queues
		enemy_queue.append(character)
		
	if (summon_type != "mirage"):
		turn_queue.append(character)
	
	#connect clicked signal from character_controller
	var inspect_area = character.get_node("Area2D")
	
	inspect_area.input_pickable = true
	
	character.character_clicked.connect(_on_character_clicked)
	
	return character
	
func spawn_enemies(_type: String = "", num: int = 3) -> void:
	for i in range(num):
		#instance the character scene
		var enemy = dungeon_gen.entity_spawn(CHARACTER_SCENE.instantiate(), false, _type, false, "")
		
		#connect clicked signal from character_controller
		var inspect_area = enemy.get_node("Area2D")
		
		inspect_area.input_pickable = true
		
		enemy.character_clicked.connect(_on_character_clicked)
		
		#connect death signal from character_controller
		enemy.died.connect(_on_character_died)
		add_child(enemy)
		
		#Add the character to the active queues
		enemy_queue.append(enemy)
		turn_queue.append(enemy)
		
func spawn_boss() -> void:
	#instance the character scene
	var enemy = dungeon_gen.entity_spawn(CHARACTER_SCENE.instantiate(), false, "", true, "")

	#connect clicked signal from character_controller
	var inspect_area = enemy.get_node("Area2D")
		
	inspect_area.input_pickable = true
	
	enemy.character_clicked.connect(_on_character_clicked)
	
	#connect death signal from character_controller
	enemy.died.connect(_on_character_died)
	add_child(enemy)

	#Add the character to the active queues
	enemy_queue.append(enemy)
	turn_queue.append(enemy)

func get_next_character() -> Node:
	#parse through turn_queue and return only the instances that are valid and not queued for deletion
	turn_queue = turn_queue.filter(
		func(character): return (is_instance_valid(character) && !character.is_queued_for_deletion())
	)
	
	if (turn_queue.is_empty()):
		return null
	
	#get the index of the currently active character according to filtered turn_queue
	var current_index = turn_queue.find(active_character)
	
	#Loop logic, return to start if we have exceeded the total number of values in turn_queue
	if (current_index == -1):
		
		return turn_queue[0]
	
	#increment by one from the current_index 
	var next_index = (current_index + 1) % turn_queue.size()
	return turn_queue[next_index]

func start_current_turn():
	#checks if we are still in combat
	if !combat_loop:
		return
	
	#Find Active Character
	turn_queue = turn_queue.filter(
		func(character): 
		return is_instance_valid(character) \
			and !character.is_queued_for_deletion()
	)
	
	#exit combat if there are no characters in turn_queue
	if (turn_queue.is_empty()):
		active_character = null
		combat_state = CombatState.IDLE
		push_error("There are no more availale characters in the turn queue")
		return
	
	#get the active_turn_index
	active_turn_index = posmod(active_turn_index, turn_queue.size())
	active_character = turn_queue[active_turn_index]
	
	if is_instance_valid(CONTROL) && !GameState.unlocked_cards.is_empty():
		GameState.apply_new_cards(active_character, active_character.slot-1)
	
	#process start of turn modifiers
	CONTROL.process_owner_start_of_turn(active_character, party_queue, enemy_queue)
	CONTROL.process_start_of_turn(active_character, party_queue+enemy_queue)
	
	#check if modifier killed the active character
	if !is_instance_valid(active_character):
		return
	
	if active_character.is_dead || active_character.is_queued_for_deletion():
		return
	
	#check for turn skip modifiers
	if (active_character.skip_turn):
		active_character.skip_turn = false
		
		active_character.state = active_character.CharacterState.IDLE
		active_character.update_position = true
		active_character.update_character_appearance()
		
		advance_turn()
		return
	
	#PLAYER TURN
	if active_character.is_in_group("Party"):
		CONTROL.set_hand(active_character.cards)
		for i in CONTROL.hand_cards:
			i.visible = true
		combat_state = CombatState.PLAYER_INPUT
	
	#ENEMY TURN
	elif active_character.is_in_group("Enemy"):
		for i in CONTROL.hand_cards:
			i.visible = false
		combat_state = CombatState.ENEMY_DELAY
		enemy_turn_timer.start()
		
	else:
		combat_state = CombatState.IDLE
		push_error("Character belongs to neither Party or Enemy combat group")
	
	update_character_outlines()
	
func get_valid_active_character() -> Node:
	#check if the active_character is valid, is not queued for deletion, and that it is in turn_queue
	if (is_instance_valid(active_character)):
		if (!active_character.is_queued_for_deletion()):
			if (turn_queue.has(active_character)):
				return active_character
	
	#If any of the previous are false it will get a new valid character assuming 
	#there are valid ones left in turn_queue
	return get_next_character()

func on_card_clicked(card: Node) -> void:
	#Ingore input outside of player turn
	if combat_state != CombatState.PLAYER_INPUT \
	and combat_state != CombatState.SELECTING_TARGET:
		return
	
	#skip this character turn if not valid or queued for deletion
	if !is_instance_valid(active_character) || active_character.is_queued_for_deletion():
		advance_turn()
		return
	
	#check that this character is in correct group
	if (!active_character.is_in_group("Party")):
		return
	
	if !is_instance_valid(card):
		return
	
	var clicked_card_key: String = str(card.card_key)
	
	if clicked_card_key.is_empty():
		push_error("Clicked card has no card key!")
		return
	
	if combat_state == CombatState.SELECTING_TARGET and clicked_card_key == selected_card_key:
		cancel_card_selection()
		return
	
	SFX[6].play()
	selected_card_key = clicked_card_key
	selected_card_node = card
	card_key = selected_card_key
	
	#Find all valid targets
	valid_targets = get_valid_targets()

	#Exit if valid_targets is not a valid Node
	if (valid_targets.is_empty()):
		push_error("No valid targets.")
		selected_card_key = ""
		selected_card_node = null
		return
	
	#Determine targeting type
	var card_target: String = str(CONTROL.card_def[card_key][3])
	
	match card_target:
		
		"enemy", "ally", "other_ally":
			#Wait for the player to select a character
			begin_target_selection()
			
		"self", "all_allies", "all_enemies":
			#Automatically execute against the appropriate targets
			execute_selected_card(valid_targets)
		
		_:
			push_error("Unknown card targeting type: "+card_target)
			selected_card_key = ""
			selected_card_node = null
			valid_targets.clear()

func cancel_card_selection() -> void:
	selected_card_key = ""
	selected_card_node = null
	card_key = ""
	valid_targets.clear()
	
	combat_state = CombatState.PLAYER_INPUT
	
	update_character_outlines()

func _on_character_clicked(character: Node) -> void:
	
	#Only accept clicks while selecting a target
	if combat_state != CombatState.SELECTING_TARGET:
		return
	
	#Use highlighted character
	character = currently_hovered
	
	#Verify the character is valid
	if !is_valid_target(character):
		return
		
	#Verify the character can be targeted by this card
	if (!valid_targets.has(character)):
		return
	
	#Execute the card against the selected character
	execute_selected_card([character])
	update_character_outlines()

func execute_selected_card(targets: Array[Node]) -> void:
	
	if selected_card_key.is_empty():
		return
		
	card_key = selected_card_key
	
	#restore character visuals
	combat_state = CombatState.PLAYER_INPUT
	update_character_outlines()
	
	print(active_character.type, " played ", card_key)
	
	#Execute the card
	var successful_card = CONTROL.use_card(active_character, card_key, targets, enemy_queue, party_queue)
	if (successful_card):
		#Advance the turn
		var card_owner := active_character
		if (!is_instance_valid(card_owner)) || (card_owner.is_queued_for_deletion()):
			return
		card_owner.process_modifier_duration()
		advance_turn()
	else:
		#clear selection information
		print("card was not played")
		SFX[9].play()
		CAMERA.shake(6.0, 10.0)
		selected_card_key = ""
		selected_card_node = null
		card_key = ""
		valid_targets.clear()
		
		combat_state = CombatState.PLAYER_INPUT
		update_character_outlines()

func get_enemy_card_chances(card_types: Dictionary) -> String:
	var total_weight: float = 0.0
	
	#Calculate Total Rarity Weight
	for card in card_types:
		var weight: float = card_types[card]
		
		if weight == -1:
			return card
		
		if weight < 0:
			push_error("Invalid rarity weight for: " + card)
			return ""
		
		total_weight += weight
	if total_weight < 0:
		push_error("Total card rarity weight is 0!")
		return ""
	
	var random: float = randf_range(0.0, total_weight)
	var cum_weight: float = 0.0
	
	for card in card_types:
		cum_weight += card_types[card]
		
		if random <= cum_weight:
			return card
	
	push_error("Could not get a final monster selection!")
	return ""

func _on_enemy_turn_timer_timeout():
	#only count when in combat
	if !combat_loop || combat_state != CombatState.ENEMY_DELAY:
		return
	
	#Verify the enemy still exists
	if !is_instance_valid(active_character) || (active_character.is_queued_for_deletion()):
		advance_turn()
		return
	
	#Set active_character to a local variable
	var enemy: Node = active_character
	print(active_character.enemy_card_dict)
	
	#Choose enemy card based on weighted randomizer
	card_key = get_enemy_card_chances(active_character.enemy_card_dict)
	
	if card_key == "":
		push_error("Enemy Card Key is Invalid")
		advance_turn()
		return
	
	#Find a valid target
	var target: Array[Node] = get_enemy_target()
	
	#Exit if the target is not a valid Node
	if (target.is_empty()):
		push_error("No valid targets.")
		advance_turn()
		return
	
	#Check that we have selected a card
	if (!card_key.is_empty()):
		print(active_character.type, " played ", card_key)
		$HUD/Panel/ScrollContainer/GridContainer/Label.text = str(active_character.type) + " played " + card_key

		var used_card = CONTROL.use_card(enemy, card_key, target, enemy_queue, party_queue)
		
		if used_card == true:
			advance_turn()
			return
		else:
			push_error("Card has not correctly applied itself!")
			advance_turn()
			return
	else:
		push_error("Enemy has no card assigned")

func advance_turn():
	#Cancel any currently active enemy action
	if (is_instance_valid(enemy_turn_timer)):
		enemy_turn_timer.stop()
			
	#check if we have exited combat and change state accordingly
	if (!combat_loop):
		combat_state = CombatState.IDLE
		return
	
	#exit if turn_queue is empty
	if (turn_queue.is_empty()):
		active_character = null
		combat_state = CombatState.IDLE
		return
	
	var current_index = turn_queue.find(active_character)
	
	# If current_index == -1, the active character was removed.
	# Keep active_turn_index because the next character shifted
	# into that position.
	if current_index != -1:
		active_turn_index = current_index + 1
	
	#Select the next character and begin their turn
	active_character = null
	start_current_turn()
	
func get_valid_targets() -> Array[Node]:
	var targets: Array[Node] = []
	
	#check the active character is validated
	if (!is_instance_valid(active_character)):
		push_error("Connot find targets: active_character is invalid")
		return targets
		
	#Retrieve the card's targeting information
	var card_data: Array = CONTROL.card_def.get(card_key, [])
	
	if (card_data.size() <= 3):
		push_error("Card '%s' does not have target information." % card_key)
		return targets
		
	var card_target: String = str(card_data[3])
	
	#Determine the active_characters affiliation
	var own_group: String
	var enemy_group: String
	
	if (active_character.is_in_group("Party")):
		own_group = "Party"
		enemy_group = "Enemy"
	elif (active_character.is_in_group("Enemy")):
		own_group = "Enemy"
		enemy_group = "Party"
	else:
		push_error("Active character does not belong to Party or Enemy.")
		return targets
	
	for character in party_queue + enemy_queue:
		
		if (!is_instance_valid(character)):
			continue
			
		var is_ally: bool = character.is_in_group(own_group)
		var is_enemy: bool = character.is_in_group(enemy_group)
	
		match card_target:
			"self":
				if (character == active_character):
					targets.append(character)
			
			"enemy":
				if (is_enemy):
					targets.append(character)
				
			"ally":
				if (is_ally):
					targets.append(character)
			
			"other_ally":
				if (is_ally) && (character != active_character):
					targets.append(character)
			
			"all_allies":
				if (is_ally):
					targets.append(character)
					
			"all_enemies":
				if (is_enemy):
					targets.append(character)
					
			_:
				push_error("Unknown card target type: " + card_target)
		
	return targets

func get_enemy_target() -> Array[Node]:
	var possible_targets: Array[Node] = get_valid_targets()
	
	if possible_targets.is_empty():
		return []
	
	var target_type: String = CONTROL.card_def[card_key][3]
	
	match target_type:
		"enemy", "ally", "other_ally":
			return [possible_targets.pick_random()]
			
		"self":
			return [active_character]	
			
		"all_allies", "all_enemies":
			return possible_targets
			
		_:
			push_error("Unknown target type: "+target_type)
			return []
	
func is_valid_target(character: Node) -> bool:
	#Checks whether the passed Node is valid
	if (!is_instance_valid(character)):
		return false
		
	if character.is_queued_for_deletion():
		return false
		
	return true

func begin_target_selection() -> void:
	combat_state = CombatState.SELECTING_TARGET
	
	update_character_outlines()

func hitstop(duration: float = 0.05) -> void:
	if !is_inside_tree():
		push_warning("Hitstop called on a node outside the SceneTree!")
		return
		
	if (!is_instance_valid(HITSTOP)):
		push_warning("Hitstop Timer is invalid!")
		return
	
	
	var remaining_time = HITSTOP.time_left
	
	var final_duration = maxf(duration, remaining_time)
	
	get_tree().paused = true
	HITSTOP.start(final_duration)

func update_character_outlines() -> void:
	for character in party_queue + enemy_queue:
		if !is_instance_valid(character):
			continue
		
		var outline_color: Color = OUTLINE_NONE
		
		#Target selection takes priority over normal hovering
		if combat_state == CombatState.SELECTING_TARGET:
			
			#Keep the active player's turn indicator white
			if character == active_character:
				outline_color = OUTLINE_NONE
				pass
				
			if currently_hovered == character:
				character.scale = Vector2(1.1, 1.1)
				if character in valid_targets:
					outline_color = OUTLINE_VALID
				else:
					outline_color = OUTLINE_INVALID
			else:
				if character != active_character:
					character.scale = Vector2(1, 1)
		else:
			#The active player's turn indicator
			if character == active_character:
				outline_color = OUTLINE_HOVER
				character.scale = Vector2(1.20, 1.20)
				character.state = character.CharacterState.ACTIVE
				character.update_position = true
			elif character == currently_hovered:
				if character.is_in_group("Enemy"):
					pass
					outline_color = OUTLINE_HOVER
				elif character.is_in_group("Party"):
					pass
					outline_color = OUTLINE_HOVER
				character.scale = Vector2(1.1, 1.1)
			else:
				character.scale = Vector2(1, 1)
				if character.state != character.CharacterState.SKIPPED:
					character.state = character.CharacterState.IDLE
					character.update_position = true
				
		character.update_character_appearance(character == currently_hovered)
		character.set_outline(outline_color)

func _on_hit_stop_timer_timeout() -> void:
	get_tree().paused = false

func _on_character_died(character: Node) -> void:
	if currently_hovered == character:
		currently_hovered = null
		info_tooltip.hide_info()
	
	var old_index: int = turn_queue.find(character)
	var was_enemy: bool = character.is_in_group("Enemy")
	var was_active := character == active_character
	
	#Remove the instance queued for deletion from the active queues
	turn_queue.erase(character)
	enemy_queue.erase(character)
	party_queue.erase(character)
	GameState.current_party.erase(character)
	
	update_character_outlines()
	
	for mirage in enemy_queue.duplicate():
		if is_instance_valid(mirage) && mirage.mirage_owner == character:
			mirage.queue_free()
	
	# Only finish the room when the last enemy dies.
	if was_enemy and enemy_queue.is_empty():
		if character.type == "dragon":
			level_finish(true)
		else:
			level_finish(false)
		return
	
	#Stop the enemy from continuing turn if they are dead
	if (was_active) && (is_instance_valid(enemy_turn_timer)):
		enemy_turn_timer.stop()
		
	# If an earlier position was removed, the current
	# character's index shifts left by one.
	if old_index != -1 && old_index < active_turn_index:
		active_turn_index -= 1
		
	#exit combat if no more valid characters are available
	if (turn_queue.is_empty()):
		active_character = null
		combat_state = CombatState.IDLE
		return
	
	if party_queue.is_empty():
		active_character = null
		combat_state = CombatState.IDLE
		game_over()
		return
	
		#Assign correct new index so the array doesn't reset when faced with assignment error (-1 -> 0)
	if (was_active):
		var new_index: int = posmod(old_index, turn_queue.size())
		active_character = turn_queue[new_index]
		call_deferred("start_current_turn")
			
func clear_room():
	#Exit combat
	combat_loop = false
	combat_state = CombatState.IDLE
	
	if (is_instance_valid(enemy_turn_timer)):
		enemy_turn_timer.stop()
	
	#clear enemies from room
	for enemy in enemy_queue:
		if is_instance_valid(enemy):
			enemy.queue_free()
			
	#clear queues
	turn_queue.clear()
	enemy_queue.clear()
	
	#Add party back to turn_queue to allow for persistance between levels
	for character in party_queue:
		if (is_instance_valid(character)):
			if (!character.is_queued_for_deletion()):
				turn_queue.append(character)
				
	#reset interactive values
	active_turn_index = 0
	active_character = null
	card_key = ""

func level_finish(final_level: bool) -> void:
	print_rich("[color=green]level_finish is being run")
	#check to make sure we aren't running code outside of the tree
	if (!is_inside_tree()):
		push_error("Cannot finish level as function is being run outside of node tree")
		return
	
	#if we are already transitioning exit
	if (room_transitioning):
		return
		
	room_transitioning = true;
	var viewport = get_viewport_rect().size
	clear_room()
	
	if (!final_level):
		$FloorCleared/FloorClearedVisual.position = Vector2(viewport.x/2, viewport.y/2)
		$FloorCleared/AnimationPlayer.play("floor_cleared_fade_in")
		await get_tree().create_timer(1.5).timeout
		$FloorCleared/AnimationPlayer.play("floor_cleared_fade_out")
	else:
		$Victory/VictoryVisual.position = Vector2(viewport.x/2, viewport.y/2)
		$Victory/AnimationPlayer.play("victory_fade_in")
		await get_tree().create_timer(1.5).timeout
		transitions.go_to_main_menu(get_tree())
		GameState.current_room_type = "crypt"
		GameState.available_basic_room_types = ["crypt", "swamp", "cursed_tomb"]
		GameState.available_advanced_room_types = ["enchanted_library", "frozen_cavern", "hellscape"]
		GameState.selected_party = ["", "", ""]
		GameState.current_character_stats = []
		GameState.unlocked_cards = [[], [], []]
		GameState.current_level = 1
		GameState.current_character_levels = [1, 1, 1]
		return
	
	#increment the current_level by 1
	GameState.current_level += 1;
	print("Current Level: "+str(GameState.current_level))
	dungeon_gen.reset_enemy_slots()
	
	#go to shop after boss kill
	if (current_level_is_boss):
		transitions.go_to_shop(get_tree())
		return
	
	init_new_room()
	
	#reset loop values
	combat_loop = true
	room_transitioning = false
	
	if turn_queue.is_empty():
		push_error("No characters available to start the next room")
		return
	
	active_turn_index = 0
	active_character = null
	start_current_turn()

func game_over() -> void:
	if (!is_inside_tree()):
		push_error("Cannot finish level as function is being run outside of node tree")
		return
		
	if room_transitioning:
		return
		
	room_transitioning = true
	
	GameState.current_room_type = "crypt"
	GameState.available_basic_room_types = ["crypt", "swamp", "cursed_tomb"]
	GameState.available_advanced_room_types = ["enchanted_library", "frozen_cavern", "hellscape"]
	GameState.selected_party = ["", "", ""]
	GameState.current_character_stats = []
	GameState.unlocked_cards = [[], [], []]
	GameState.current_level = 1
	GameState.current_character_levels = [1, 1, 1]
	
	clear_room()
	
	var viewport = get_viewport_rect().size
	$GameOver/GameOverVisual.position = Vector2(viewport.x/2, viewport.y/2)
	$GameOver/AnimationPlayer.play("game_over_fade_in")
	await get_tree().create_timer(2.5).timeout
	transitions.go_to_main_menu(get_tree())

func get_character_under_mouse() -> Node:
	
	var space_state = get_world_2d().direct_space_state
	
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collide_with_bodies = false
	parameters.collision_mask = COLLISION_MASK_CHARACTER
	
	var results = space_state.intersect_point(parameters)
	
	if results.is_empty():
		return null
	
	var characters: Array[Node] = []
	for result in results:
		var collider = result.collider
		if !is_instance_valid(collider):
			continue
		
		var character = collider.get_parent()
		
		if !is_instance_valid(character):
			continue
		
		#Ignore anything that isn't an active character
		if !party_queue.has(character) && !enemy_queue.has(character):
			continue
		
		if !is_valid_target(character):
			continue
		
		characters.append(character)
	
	if characters.is_empty():
		return null
	
	return get_character_with_highest_priority(characters)

func get_character_with_highest_priority(characters: Array[Node]) -> Node:
	var mouse_position = get_global_mouse_position()
	var selected_character: Node = characters[0]
	var highest_z_index: int = selected_character.z_index
	var closest_distance: float = selected_character.global_position.distance_squared_to(mouse_position)
	
	for i in range(1, characters.size()):
		var character = characters[i]
		var current_z_index = character.z_index
		var current_distance = character.global_position.distance_squared_to(mouse_position)
		
		if current_z_index > highest_z_index:
			selected_character = character
			highest_z_index = current_z_index
			closest_distance = current_distance
		elif current_z_index == highest_z_index && current_distance < closest_distance:
			selected_character = character
			highest_z_index = current_z_index
			closest_distance = current_distance
			
	return selected_character

func _process(_delta: float):
	var new_hovered: Node = get_character_under_mouse()
	
	#Nothing has Changed
	if new_hovered == currently_hovered:
		return
		
	#Update the currently hovered character
	currently_hovered = new_hovered
	
	#Update Outlines
	update_character_outlines()
	
	#No character underneath the mouse
	if currently_hovered == null:
		info_tooltip.hide_info()
		return
		
	#Display the newly selected character's information
	if currently_hovered.has_method("get_inspection_data"):
		info_tooltip.show_info(currently_hovered.get_inspection_data())

func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			SFX[7].play()
