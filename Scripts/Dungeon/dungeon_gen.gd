extends Resource

@export var current_level: int = GameState.current_level

# slots that will hold information for each enemy and character instance
var party_slots: Dictionary = {
			 "slot_1": null, #1-3 used for player party
			 "slot_2": null,
			 "slot_3": null,
			 "slot_4": null, # 4-6 used for summons
			 "slot_5": null,
			 "slot_6": null
			}

var enemy_slots: Dictionary = {
			 "slot_1": null, # 1-3 used for main enemies
			 "slot_2": null,
			 "slot_3": null,
			 "slot_4": null, # 4-6 used for summons
			 "slot_5": null,
			 "slot_6": null
			}

# holds the values that will determine what attribute the enemy will have
var room_type: String = GameState.current_room_type

var party_mults: Array[float] = [2.0, 1.0, 0.0]
var enemy_mults: Array[float] = [2.0, 1.0, 0.0]

var is_mirage: bool = false

func reset_enemy_slots():
	enemy_slots = {
		"slot_1": null,
		"slot_2": null,
		"slot_3": null,
		"slot_4": null,
		"slot_5": null,
		"slot_6": null
	}

#region ENTITY INITIATION

# INIT
func entity_spawn(id, _party_spawn: bool, _class_type: String, _is_boss: bool, _summon_type: String, owner: Node = null):
	if _summon_type != "":
		
		if _party_spawn:
			id.add_to_group("Party")
		else:
			id.add_to_group("Enemy")
		
		if !is_instance_valid(owner):
			push_error("Trying to spawn summon, but owner is not valid")
			id.queue_free()
			return null
		
		if (_summon_type == "mirage"):
			is_mirage = true
			id.add_to_group("Mirage")
		
		init_entity_instance(id, {_summon_type: -1}, _is_boss, owner)
		return id
	
	if (_party_spawn):
		id.add_to_group("Party")
		init_entity_instance(id, {_class_type: -1}, _is_boss)
		return id
	
	id.add_to_group("Enemy")
	
	# change to random seed
	randomize();
	
	# determine what monsters are currently available for spawning based on the room type
	# check whether it is a 5th level (every 5 levels is a boss battle)

	# each character is given a rarity (-1 to 5) -1 means it will always spawn 
	# Other numbers are a sum total adding up to 100 when multiplied by 10
	### EXAMPLE ### {"frost_troll": 4.5, "mammoth": 3.5, "sabertooth_tiger": 2}
	### EXAMPLE ### {"frost_troll" = 45%, "mammoth" = 35%, "sabertooth_tiger" = 20%}
	if (!_summon_type):
		if (!_is_boss) && (_class_type == ""):
			match (room_type):
				"crypt":
					init_entity_instance(id, {"skeleton": 3, "zombie": 5, "raider": 2}, _is_boss)
				"swamp":
					init_entity_instance(id, {"goblin": 4, "orc": 3, "troll": 3}, _is_boss)
				"cursed_tomb":
					init_entity_instance(id, {"pharaoh": 2.5, "scarab_beetle": 3.5, "cobra": 4}, _is_boss)
				"enchanted_library":
					init_entity_instance(id, {"golem": 2.5, "evil_librarian": 4.5, "cultist": 3}, _is_boss)
				"hellscape":
					init_entity_instance(id, {"flying_demon": 3.5, "lava_frog": 4.5, "fire_serpent": 2}, _is_boss)
				"frozen_cavern":
					init_entity_instance(id, {"frost_troll": 4.5, "mammoth": 3.5, "sabertooth_tiger": 2}, _is_boss)
				"dragons_den":
					init_entity_instance(id, {["drake_air", "drake_water", "drake_earth", "drake_fire"].pick_random(): 2.5, "kobold": 7.5, "wyvern": 1}, _is_boss)
		elif (!_is_boss) && (_class_type != ""):
			init_entity_instance(id, {_class_type: -1}, _is_boss)
		else:
			match (room_type):
				"crypt":
					init_entity_instance(id, {"mega_knight": -1}, _is_boss)
				"swamp":
					init_entity_instance(id, {"bog_beast": -1}, _is_boss)
				"cursed_tomb":
					init_entity_instance(id, {"anubis_acolyte": -1}, _is_boss)
				"enchanted_library":
					init_entity_instance(id, {"dark_wizard": -1}, _is_boss)
				"hellscape":
					init_entity_instance(id, {"hellhound": -1}, _is_boss)
				"frozen_cavern":
					init_entity_instance(id, {"yeti": -1}, _is_boss)
				"dragons_den":
					init_entity_instance(id, {"dragon": -1}, _is_boss)
	return id

func get_entity_stats(_type: String) -> Array:
	# assigns different stats based on monster type
	# each list holds [health, attack, defense]
	match (_type):
		#region PARTY
		"knight":
			return [20*party_mults[0], 3*party_mults[1], 0.2+party_mults[2], {"mighty_blow": 1, "swordsmanship": 1, "knights_defense": 1}]
		"dwarf":
			return [14*party_mults[0], 3*party_mults[1], 0.3+party_mults[2], {"explosive": 1, "dwarven_weaponry": 1, "dwarven_plating": 1}]
		"barbarian":
			return [18*party_mults[0], 3*party_mults[1], 0.1+party_mults[2], {"enrage": 1, "taunt": 1, "drunken_rage": 1}]
		"necromancer":
			return [20*party_mults[0], 4*party_mults[1], 0.1+party_mults[2], {"arise": 1, "soul_reaping": 1, "spirit_sacrifice": 1}]
		"wizard":
			return [8*party_mults[0], 5*party_mults[1], 0+party_mults[2], {"vegas_fireball": 1, "fireball_maxima": 1, "magical_field": 1}]
		"archer":
			return [11*party_mults[0], 5*party_mults[1], 0+party_mults[2], {"arrow_barrage": 1, "longshot": 1, "freeze_arrow": 1}]
		"huntsman":
			return [15*party_mults[0], 7*party_mults[1], 0+party_mults[2], {"mans_best_friend": 1, "buckshot": 1, "hunters_mark": 1}]
		"rogue":
			return [8*party_mults[0], 6*party_mults[1], 0+party_mults[2], {"shadow_step": 1, "pick_pocket": 1, "backstab": 1}]
		"alchemist":
			return [12*party_mults[0], 3*party_mults[1], 0+party_mults[2], {"hearty_potion": 1, "robust_potion": 1, "poison_potion": 1}]
		"cleric":
			return [14*party_mults[0], 2*party_mults[1], 0+party_mults[2], {"blessing": 1, "heavenly_blow": 1, "heavenly_blessing": 1}]
		"landon":
			return [18*party_mults[0], 5*party_mults[1], 0.1+party_mults[2], {"study_time": 1, "self_improvement": 1, "student_enrollment": 1}]
		"druid":
			return [14*party_mults[0], 2*party_mults[1], 0.1+party_mults[2], {"thorny_vines": 1, "petals_of_vitality": 1, "gaia_blessing": 1}]
			
		"skeleton_summon":
			return [1, 1, 1, {"shoot_arrow": 1}]
		"dog_summon":
			return [1, 1, 1, {"bite": 1}]
		#endregion
		
		#region MONSTER
		
		#CRYPT
		"skeleton":
			return [6*enemy_mults[0], 2*enemy_mults[1], 0+enemy_mults[2], {"shoot_arrow": 1}]
		"zombie":
			return [8*enemy_mults[0], 2*enemy_mults[1], 0+enemy_mults[2], {"bite": 1}]
		"raider":
			return [12*enemy_mults[0], randi_range(3, 4)*enemy_mults[1], 0+enemy_mults[2], {"rally": 2, "raider_axe_throw": 3, "shoot_bolt": 4}]	
		"mega_knight": 
			return [60*enemy_mults[0], 3*enemy_mults[1], 0+enemy_mults[2], {"intermediate_strike": 6, "chivalry": 2, "mega_heal": 1}]
		
		#SWAMP
		"goblin":
			return [9*enemy_mults[0], 2*enemy_mults[1], 0+enemy_mults[2], {"dagger_throw": 4, "poison_strike": 3}]
		"orc":
			return [14*enemy_mults[0], randi_range(3, 4)*enemy_mults[1], 0+enemy_mults[2], {"hes_got_a_club": 4, "thick_hide": 2}]
		"troll":
			return [18*enemy_mults[0], randi_range(3, 4)*enemy_mults[1], 0+enemy_mults[2], {"carnage": 2, "piercing_gaze": 1, "intermediate_strike": 4}]
		"bog_beast": 
			return [120*enemy_mults[0], 4*enemy_mults[1], 0.1+enemy_mults[2], {"entangle": 3, "blunt_rage": 1, "heavy_strike": 3}]
		
		#CURSED TOMB
		"pharaoh":
			return [9*enemy_mults[0], 2*enemy_mults[1], 0+enemy_mults[2], {"call_of_the_tomb": 3, "sacrificial_tomb": 1, "intermediate_strike": 3}]
		"mummy":
			return [4*enemy_mults[0], 2*enemy_mults[1], 0+enemy_mults[2], {"weak_strike": 1}]
		"scarab_beetle":
			return [14*enemy_mults[0], randi_range(3, 4)*enemy_mults[1], 0+enemy_mults[2], {"burrow": 2, "rough_and_tumble": 2, "intermediate_strike": 4}]
		"cobra":
			return [15*enemy_mults[0], randi_range(3,4)*enemy_mults[1], 0+enemy_mults[2], {"strangle": 2, "fang_strike": 2, "intermediate_strike": 4}]
		"anubis_acolyte": 
			return [100*enemy_mults[0], 3*enemy_mults[1], 0+enemy_mults[2], {"plague": 2, "bloody_slash": 4, "underworld_consumption": 3}]
		
		#ENCHANTED LIBRARY
		"cursed_book":
			return [4*enemy_mults[0], 2*enemy_mults[1], 0+enemy_mults[2], {"weak_strike": 1}]
		"evil_librarian":
			return [14*enemy_mults[0], randi_range(3, 4)*enemy_mults[1], 0+enemy_mults[2], {"dark_blessing": 3, "dark_restoration": 2, "intermediate_strike": 4}]
		"cultist":
			return [20*enemy_mults[0], randi_range(3,4)*enemy_mults[1], 0+enemy_mults[2], {"deluded_worship": 2, "bloody_sacrifice": 1, "intermediate_strike": 3}]
		"golem":
			return [35*enemy_mults[0], 2*enemy_mults[1], 0+enemy_mults[2], {"rock_shield": 4, "diamond_crust": 3, "blood_stone": 2}]
		"dark_wizard":
			return [75*enemy_mults[0], 5*enemy_mults[1], 0+enemy_mults[2], {"expanding_sources": 4, "cursed_knowledge": 1, "dark_fire_ball": 3}]
			
		#HELLSCAPE
		"flying_demon":
			return [10*enemy_mults[0], 2*enemy_mults[1], 0+enemy_mults[2], {"hot_rain": 2, "wimp": 4, "ashes": 1}]
		"fire_imp":
			return [4*enemy_mults[0], 2*enemy_mults[1], 0+enemy_mults[2], {"intermediate_strike": 1}]
		"lava_frog":
			return [14*enemy_mults[0], randi_range(2, 4)*enemy_mults[1], 0+enemy_mults[2], {"lava_soup": 3, "lava_splash": 2, "intermediate_strike": 4}]
		"fire_serpent":
			return [18*enemy_mults[0], randi_range(3,4)*enemy_mults[1], 0+enemy_mults[2], {"red_flame": 2, "white_flame": 4, "green_flame": 2}]
		"hellhound":
			return [100*enemy_mults[0], 2*enemy_mults[1], 0+enemy_mults[2], {"hellfire": 3, "death_omen": 1, "hells_guardian": 2}]
		
		#FROZEN CAVERN
		"frost_troll":
			return [18*enemy_mults[0], 2*enemy_mults[1], 0+enemy_mults[2], {"even_temper": 2, "dominating_presence": 1, "frozen_fist": 4}]
		"mammoth":
			return [30*enemy_mults[0], randi_range(2, 3)*enemy_mults[1], 0+enemy_mults[2], {"triumphate_cry": 2, "frozen_stomp": 4, "mobile_fortress": 1}]
		"sabertooth_tiger":
			return [12*enemy_mults[0], randi_range(3,4)*enemy_mults[1], 0+enemy_mults[2], {"mirage": 2, "cold_blooded": 2, "frozen_fangs": 4}] #2, 2, 4
		"mirage":
			return [1, 0, 0, {"null": 1}]
		"yeti":
			return [120*enemy_mults[0], 2*enemy_mults[1], 0+enemy_mults[2], {"blizzard": 1, "mountain_guardian": 2, "inhuman_strike": 4}]
		
		#DRAGONS DEN
		"kobold":
			return [10*enemy_mults[0], randi_range(3,4)*enemy_mults[1], 0+enemy_mults[2], {"draconic_sacrifice": 4, "draconic_trap": 3, "intermediate_strike": 1}]
		"drake_air":
			return [20*enemy_mults[0], 4*enemy_mults[1], 0.1+enemy_mults[2], {"air_burst": 2, "lesser_draconic_aura": 1, "inhuman_strike": 3}]
		"drake_earth":
			return [35*enemy_mults[0], 2*enemy_mults[1], 0.2+enemy_mults[2], {"earth_burst": 2, "lesser_draconic_aura": 1, "inhuman_strike": 3}]
		"drake_water":
			return [25*enemy_mults[0], 3*enemy_mults[1], 0.1+enemy_mults[2], {"water_burst": 2, "lesser_draconic_aura": 1, "inhuman_strike": 4}]
		"drake_fire":
			return [20*enemy_mults[0], 4*enemy_mults[1], 0.1+enemy_mults[2], {"fire_burst": 2, "lesser_draconic_aura": 1, "inhuman_strike": 3}]
		"wyvern":
			return [35*enemy_mults[0], 4*enemy_mults[1], 0.1+enemy_mults[2], {"lesser_dragon_breathe": 2, "lesser_draconic_aura": 1, "inhuman_strike": 3}]
		"dragon":
			return [150*enemy_mults[0], 6*enemy_mults[1], 0.2+enemy_mults[2], {"draconic_aura": 2, "dragon_breathe": 4, "dragon_heart": 2}]
		
		#endregion
		
	return []

func get_spawn_chances(monster_types: Dictionary) -> String:
	var total_weight: float = 0.0
	
	#Calculate Total Rarity Weight
	for monster in monster_types:
		var weight: float = monster_types[monster]
		
		if weight == -1:
			return monster
		
		if weight < 0:
			push_error("Invalid rarity weight for: " + monster)
			return ""
		
		total_weight += weight
	if total_weight < 0:
		push_error("Total monster rarity weight is 0!")
		return ""
	
	var random: float = randf_range(0.0, total_weight)
	var cum_weight: float = 0.0
	
	for monster in monster_types:
		cum_weight += monster_types[monster]
		
		if random <= cum_weight:
			return monster
	
	push_error("Could not get a final monster selection!")
	return ""

func init_entity_instance(id: Node, _type: Dictionary, is_boss: bool, _owner: Node = null) -> void:
	var type: String = get_spawn_chances(_type)
	
	# assign stats based on monster type to the new isntance of enemy
	var stats: Array 
	stats = get_entity_stats(type)
	if (_owner != null):
		if (is_mirage):
			print("Is Mirage")
			id.stats[0] = stats[0]
			id.stats[1] = stats[1]
			id.stats[2] = stats[2]
			id.max_health = stats[0]
		else:
			id.stats[0] = snapped(_owner.max_health/4, 0.1)
			id.stats[1] = snapped(_owner.stats[1]/2, 0.1)
			id.stats[2] = _owner.stats[2]
			id.max_health = snapped(_owner.max_health/4, 0.1)
	else:
		id.stats[0] = stats[0]
		id.stats[1] = stats[1]
		id.stats[2] = stats[2]
		id.max_health = stats[0]
	
	id.type = type;
	
	# place the enemy in the correct slot
	var slot: int = 0
	if is_boss:
		slot = 2
		enemy_slots["slot_2"] = id
		id.slot = slot
	if (id.is_in_group("Party")): 
		if (party_slots.slot_1 == null): 
			slot = 1
			party_slots.slot_1 = id;
		elif (party_slots["slot_2"] == null): 
			slot = 2
			party_slots["slot_2"] = id;
		elif (party_slots["slot_3"] == null): 
			slot = 3
			party_slots["slot_3"] = id;
		elif (party_slots["slot_4"] == null): 
			slot = 4
			party_slots["slot_4"] = id;
		elif (party_slots["slot_5"] == null): 
			slot = 5
			party_slots["slot_5"] = id;
		elif (party_slots["slot_6"] == null): 
			slot = 6
			party_slots["slot_6"] = id;
		if (slot != 0):
			id.slot = slot
		else:
			push_error("Could not assign a slot to: "+str(type))
			id.queue_free()
		
	elif (id.is_in_group("Enemy")) && !is_boss:
		if (enemy_slots.slot_1 == null): 
			slot = 1
			enemy_slots.slot_1 = id;
		elif (enemy_slots["slot_2"] == null): 
			slot = 2
			enemy_slots["slot_2"] = id;
		elif (enemy_slots["slot_3"] == null): 
			slot = 3
			enemy_slots["slot_3"] = id;
		elif (enemy_slots["slot_4"] == null): 
			slot = 4
			enemy_slots["slot_4"] = id;
		elif (enemy_slots["slot_5"] == null): 
			slot = 5
			enemy_slots["slot_5"] = id;
		elif (enemy_slots["slot_6"] == null): 
			slot = 6
			enemy_slots["slot_6"] = id;
		if (slot != 0):
			id.slot = slot
		else:
			push_error("Could not assign a slot to: "+str(type))
			id.queue_free()
			return
		
	var available_cards: Dictionary = stats[3]
	var starting_cards: Array = []
	
	id.cards.clear()
	id.enemy_card_dict = available_cards
	
	if id.is_in_group("Party"):
		if id.type == "skeleton_summon" || id.type == "dog_summon":
			starting_cards = [available_cards.keys()[0]]
		else:
			if slot <= 3:
				starting_cards = ["basic_attack", available_cards.keys()[0], available_cards.keys()[1], available_cards.keys()[2]]
				for card in GameState.unlocked_cards[slot-1]:
					if !starting_cards.has(card):
						starting_cards.append(card)
	else:
		starting_cards = available_cards.keys()
		
	for i in range(starting_cards.size()):
		id.cards["card_"+str(i+1)] = starting_cards[i]
	id.unlocked_cards = starting_cards.duplicate()
	id.unlocked_cards.append("basic_attack") 
	
	
#endregion
