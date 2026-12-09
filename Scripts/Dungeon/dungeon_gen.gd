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
					init_entity_instance(id, {"drake": 2.5, "kobald": 7.5}, _is_boss)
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
			return [16, 3, 0.3, ["mighty_blow", "swordsmanship", "knights_defense"]]
		"dwarf":
			return [14, 3, 0.2, ["explosive", "dwarven_weaponry", "dwarven_plating"]]
		"barbarian":
			return [18, 3, 0.1, ["enrage", "taunt", "drunken_rage"]]
		"necromancer":
			return [16, 7, 0.1, ["arise", "soul_reaping", "spirit_sacrifice"]]
		"wizard":
			return [8, 5, 0, ["vegas_fireball", "fireball_maxima", "magical_field"]]
		"archer":
			return [10, 5, 0, ["arrow_barrage", "longshot", "freeze_arrow"]]
		"huntsman":
			return [14, 4, 0, ["mans_best_friend", "buckshot", "hunters_mark"]]
		"rogue":
			return [8, 6, 0, ["shadow_step", "pick_pocket", "backstab"]]
		"alchemist":
			return [12, 3, 0, ["hearty_potion", "robust_potion", "poison_potion"]]
		"cleric":
			return [14, 2, 0, ["blessing", "heavenly_blow", "heavenly_blessing"]]
		"landon":
			return [20, 5, 0.1, ["study_time", "self_improvement", "student_enrollment"]]
		"druid":
			return [14, 2, 0.1, ["thorny_vines", "petals_of_vitality", "gaia_blessing"]]
			
		"skeleton_summon":
			return [1, 1, 1, ["shoot_arrow", "shoot_arrow", "shoot_arrow"]]
		"dog_summon":
			return [1, 1, 1, ["bite", "bite", "bite"]]
		#endregion
		
		#region MONSTER
		
		#CRYPT
		"skeleton":
			return [4, 2, 0, ["shoot_arrow", "shoot_arrow", "shoot_arrow"]]
		"zombie":
			return [6, 2, 0, ["bite", "bite", "bite"]]
		"raider":
			return [10, randi_range(3, 4), 0, ["rally", "raider_axe_throw", "shoot_bolt"]]	
		"mega_knight": 
			return [60, 3, 0, ["intermediate_strike", "chivalry", "mega_heal"]]
		
		#SWAMP
		"goblin":
			return [9, 2, 0, ["dagger_throw", "dagger_throw", "poison_strike"]]
		"orc":
			return [14, randi_range(3, 4), 0, ["hes_got_a_club", "hes_got_a_club", "thick_hide"]]
		"troll":
			return [18, randi_range(3, 4), 0, ["carnage", "piercing_gaze", "intermediate_strike"]]
		"bog_beast": 
			return [120, 4, 0.1, ["entangle", "blunt_rage", "heavy_strike"]]
		
		#CURSED TOMB
		"pharaoh":
			return [9, 2, 0, ["call_of_the_tomb", "sacrificial_tomb", "intermediate_strike"]]
		"mummy":
			return [4, 2, 0, ["weak_strike", "weak_strike", "weak_strike"]]
		"scarab_beetle":
			return [14, randi_range(3, 4), 0, ["burrow", "rough_and_tumble", "intermediate_strike"]]
		"cobra":
			return [15, randi_range(3,4), 0, ["strangle", "fang_strike", "intermediate_strike"]]
		"anubis_acolyte": 
			return [100, 3, 0, ["plague", "bloody_slash", "underworld_consumption"]]
		
		#ENCHANTED LIBRARY
		"cursed_book":
			return [4, 2, 0, ["weak_strike", "weak_strike", "weak_strike"]]
		"evil_librarian":
			return [14, randi_range(3, 4), 0, ["dark_blessing", "dark_restoration", "intermediate_strike"]]
		"cultist":
			return [20, randi_range(3,4), 0, ["deluded_worship", "bloody_sacrifice", "intermediate_strike"]]
		"golem":
			return [35, 2, 0, ["rock_shield", "diamond_crust", "blood_stone"]]
		"dark_wizard":
			return [75, 5, 0, ["expanding_sources", "cursed_knowledge", "dark_fire_ball"]]
			
		#HELLSCAPE
		"flying_demon":
			return [9, 2, 0, ["hot_rain", "wimp", "ashes"]]
		"fire_imp":
			return [4, 2, 0, ["intermediate_strike", "intermediate_strike", "intermediate_strike"]]
		"lava_frog":
			return [14, randi_range(2, 4), 0, ["lava_soup", "lava_splash", "intermediate_strike"]]
		"fire_serpent":
			return [18, randi_range(3,4), 0, ["red_flame", "white_flame", "green_flame"]]
		"hellhound":
			return [100, 2, 0, ["hellfire", "death_omen", "hells_guardian"]]
		
		#FROZEN CAVERN
		"frost_troll":
			return [9, 2, 0, ["even_temper", "dominating_presence", "frozen_fist"]]
		"mammoth":
			return [30, randi_range(2, 3), 0, ["triumphate_cry", "frozen_stomp", "mobile_fortress"]]
		"sabertooth_tiger":
			return [18, randi_range(3,4), 0, ["mirage", "cold_blooded", "frozen_fangs"]]
		"mirage":
			return [1, 0, 0, ["null", "null", "null"]]
		"yeti":
			return [120, 2, 0, ["blizzard", "mountain_guardian", "inhuman_strike"]]
		
		#DRAGONS DEN
		"kobald":
			return [10, randi_range(3,4), 0, ["group_sacrifice", "draconic_trap", "intermediate_strike"]]
		"drake":
			return [30, 2, 0, ["element_burst", "lesser_draconic_aura", "inhuman_strike"]]
		"dragon":
			return [150, 5, .2, ["draconic_aura", "dragon_breathe", "dragon_heart"]]
		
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
	if (_owner != null):
		stats = get_entity_stats(type)
		id.stats[0] = snapped(_owner.stats[0]/4, 0.1)
		id.stats[1] = snapped(_owner.stats[1]/2, 0.1)
		id.stats[2] = _owner.stats[2]
		id.max_health = snapped(_owner.stats[0]/4, 0.1)
	else:
		stats = get_entity_stats(type)
		id.stats[0] = stats[0]
		id.stats[1] = stats[1]
		id.stats[2] = stats[2]
		id.max_health = stats[0]
	
	id.type = type;
	
	id.unlocked_cards = stats[3].duplicate()
	id.unlocked_cards.append("basic_attack") 
	id.cards.clear()
	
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
		
	var starting_cards: Array = []
	
	if id.is_in_group("Party"):
		if id.type == "skeleton_summon" || id.type == "dog_summon":
			starting_cards = [stats[3][0]]
		else:
			if slot <= 3:
				starting_cards = ["basic_attack", stats[3][0]]
				for card in GameState.unlocked_cards[slot-1]:
					if !starting_cards.has(card):
						starting_cards.append(card)
	else:
		starting_cards = stats[3]
		
	for i in range(starting_cards.size()):
		id.cards["card_"+str(i+1)] = starting_cards[i]
	
	
#endregion
