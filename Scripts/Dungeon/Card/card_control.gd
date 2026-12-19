extends Node2D

#Load the modifier script
var modifier_system = preload("res://Scripts/Dungeon/modifier_control.gd").new()
@onready var COMBAT = get_parent()
@onready var CAMERA = get_node("../Camera2D")
@onready var hand: Node = $Hand
@onready var tooltip = get_node("../InfoToolTip")

const card_scene = preload("res://Scenes/dungeon_card.tscn")
const COLLISION_MASK_CARD = 1

var hand_cards: Array[Node] = []

#[card type, value of card, description, intended target, class/type, locked status]
var card_def: Dictionary = {
	
	### UNIVERSAL ###
	
	"null": ["special", 1.0, "Empty Turn", "self", "none", true],
	
	"basic_attack": ["attack", 1, "Attacks the enemy for 1x damage", "enemy", "none", true, "Basic Attack"],
	"heavy_attack": ["attack", 2, "Attacks the enemy for 6 damage", "enemy", "none", true, "Heavy Attack"],
	"basic_heal": ["heal", 4, "Heals the target 4 health", "self", "none", true, "Basic Heal"],
	
	#region PLAYER
	
	#region TANK
	
	### KNIGHT ###
		"decisive_blow": ["attack", 1, "Strike a heavy blow to an enemy dealing 1x dmg, if target is below half hp deal 3x dmg.", "enemy", "knight", true, "Decisive Blow"],
		"swordsmanship": ["buff", 1.5, "Parry the next attack towards you and deal 1x dmg to the Attacker, if the attackers dmg stat is higher than it fails.", "self", "knight", false, "Noble Swordsman"],
		"knights_defense": ["buff", 1, "Shield a party member absorbing the damage for them for 1 turn.", "other_ally", "knight", false, "Knights Defense"],
	
	### DWARF ###
		"explosive": ["curse", 3.0, "Build a bomb that does 3x dmg to the enemy at the end of its next turn", "enemy", "dwarf", true, "Explosive"],
		"dwarven_weaponry": ["buff", 1.3, "Increase a party members attack by 30% for 1 turn.", "ally", "dwarf", false, "Dwarven Weaponry"],
		"dwarven_plating": ["buff", .5, "Increase a party members defense by 50% for 1 turn", "ally", "dwarf", false, "Dwarven Plating"],
		
	### BARBARIAN ###
		"taunt": ["curse", .75, "Gain the attention of the enemies giving them a 75% chance to target you.", "all_enemies", "barbarian", true, "Taunt"],
		"enrage": ["attack", 1.5, "Attack with 1.5x damage and a 30% chance to attack a second time.", "enemy", "barbarian", false, "Enrage"],
		"drunken_rage": ["curse", 2, "Go berserk dealing 2x dmg for the next 2 attacks, but become petrified afterwards", "self", "barbarian", false, "Drunken Rage"],
		
	### NECROMANCER ###
		"arise": ["special", .5, "Summon a skeleton with .5x your dmg on your turn that attacks for 1x damage (cannot exceed 6 total party members)", "self", "necromancer", true, "Arise"],
		"soul_reaping": ["attack", .5, "Deal .5x dmg to an enemy stealing health for yourself", "enemy", "necromancer", false, "Soul Reaping"],
		"spirit_sacrifice": ["attack", 1, "Destroy all active skeletons attacking for 1x damage + 1.5x dmg per skeleton", "enemy", "necromancer", false, "Spirit Sacrifice"],
	
	#endregion
	
	#region DAMAGE

	### WIZARD ###
	"vegas_fireball": ["attack", 3, "Cast a fireball that does either 1 damage or 3x dmg", "enemy", "wizard", true, "Vegas Fireball"],
	"fireball_maxima": ["attack", 2.5, "Cast a fireball that does .5x dmg to all enemies or has a 20% chance to do 2.5x base damage to all enemies", "all_enemies", "wizard", false, "Fireball Maxima"],
	"magical_field": ["buff", 1, "Shield yourself or an ally in a magical bubble for 1 turn that reflects all incoming attack", "ally", "wizard", false, "Magical Field"],
	
	### ARCHER ###
	"arrow_barrage": ["attack", .25, "Rain down arrows on the enemy with a 20% chance to deal 2x dmg on each enemy. Else: 1.25x damage", "all_enemies", "archer", true, "Arrow Barrage"],
	"longshot": ["attack", 3, "Draw your bow back for a heavy shot dealing 3x dmg", "enemy", "archer", false, "Longshot"],
	"freeze_arrow": ["attack", 1, "Does 1x dmg, 25% chance to freeze the enemy for their next turn", "enemy", "archer", false, "Freezing Arrow"],
	
	### HUNTSMAN ###
	"mans_best_friend": ["special", 1, "Summon a companion dog with .5x huntsmans max hp that deals 1x dmg every turn to a random enemy", "self", "huntsman", true, "Man's Best Friend"],
	"buckshot": ["attack", 2, "Fire a heavy blow from your rifle dealing 2x base damage", "enemy", "huntsman", false, "Buckshot"],
	"hunters_mark": ["curse", 1.5, "Marked enemy will take 1.5x more dmg from the dog until the enemy is defeated.", "enemy", "huntsman", false, "Hunters Mark"],
	
	### ROGUE ###
	"shadow_step": ["attack", .75, "Deal .75x base damage to all enemies", "all_enemies", "rogue", true, "Shadow Step"],
	"pick_pocket": ["attack", 1, "Deal 1x base damage and distract an enemy skipping their next turn", "enemy", "rogue", false, "Pick Pocket"],
	"backstab": ["buff", 2.5, "Vanish for a turn, then next turn hit one enemy for 2.5x dmg. If hit before your next turn and enemy damage is amplified by 1.5x", "self", "rogue", false, "Backstab"],
	
	#endregion
	
	#region SUPPORT

	### CLERIC ###
	"blessing": ["heal", 1.3, "Heal a party member for 30% of their max hp", "ally", "cleric", true, "Blessing"],
	"heavenly_blow": ["attack", 1, "Strike the enemy dealing a multiple of damage based on total party members above half health", "enemy", "cleric", false, "Heavenly Blow"],
	"heavenly_blessing": ["heal", 1.2, "Heal your whole party for 20% of each max health", "all_allies", "cleric", false, "Heavenly Blessing"],
	
	### ALCHEMIST ###
	"hearty_potion": ["heal", 1.30, "Heal target for 30% of their max hp", "ally", "alchemist", true, "Hearty Potion"],
	"robust_potion": ["buff", 1.25, "Increase a party members next attack by 25%", "ally", "alchemist", false, "Robust Potion"],
	"poison_potion": ["attack", 1.5, "throw a potion at an enemy dealing 1.5x and giving the target poison for 3 turns", "enemy", "alchemist", false, "Poison Potion"],
	
	### DRUID ###
	"thorny_vines": ["attack", .75, "Attempt to ensnare an enemy in vines dealing .75x dmg and skipping their next turn", "enemy", "druid", true, "Thorny Vines"],
	"petals_of_vitality": ["heal", 1.3, "Heal a party member for 30% of their max health", "ally", "druid", false, "Petals of Vitality"],
	"gaia_blessing": ["buff", 1.3, "Increase your entire parties dmg by 30% for 1 turns", "all_allies", "druid", false, "Gaia's Blessing"],
	
	### LANDON ###
	"study_time": ["special", 2.0, "Use a random attack ability with double damage.", "enemy", "landon", true, "Study Time"],
	"self_improvement": ["buff", 1.5, "Increase your attack and defense by 30% for 2 turns.", "self", "landon", false, "Self Improvement"],
	"student_enrollment": ["buff", 1.3, "Enroll a party member as your student increasing all their stats by 30% for 2 turns.", "other_ally", "landon", false, "Student Enrollment"],
	
	#endregion
	
	#endregion
	
	#region MONSTER
	
	"weak_strike": ["attack", 1.0, "Strikes a party member inflicting 1x damage.", "enemy", "none", true, "Weak Strike"],
	"intermediate_strike": ["attack", 1.75, "Strikes a party member inflicting 1.75x damage.", "enemy", "none", true, "Intermediate Strike"],
	"heavy_strike": ["attack", 2.25, "Strikes a party member inflicting 2.25x damage.", "enemy", "none", true, "Heavy Strike"],
	"inhuman_strike": ["attack", 3.0, "Strikes a party member inflicting 3x damage.", "enemy", "none", true, "Inhuman Strike"],
	
	#region CRYPT
	
	### ZOMBIE ###
	"bite": ["attack", 1.0, "Bites a party member inflicting 1x damage.", "enemy", "none", true, "Bite"],
	"scratch": ["attack", 1.5, "Bites a party member inflicting 1.5x damage.", "enemy", "none", true, "Scratch"],
	
	### SKELETON ###
	"shoot_arrow": ["attack", 1.75, "Shoot an arrow at a party member inflicting 1.75x damage.", "enemy", "none", true, "Shoot Arrow"],
	
	### RAIDER ###
	"shoot_bolt": ["attack", 1.25, "Shoot a bolt at a party member inflicting 1.25x damage.", "enemy", "none", true, "Shoot Bolt"],
	"raider_axe_throw": ["attack", 1.25, "Throw an axe at a party member inflicting 1.75x damage.", "enemy", "none", true, "Raider Axe Throw"],
	"rally": ["buff", 1.25, "Organizes other monsters raising their attack by 1.25x.", "all_allies", "none", true, "Rally"],
	
	### MEGA KNIGHT ###
	"maga_strike": ["attack", 2.0, "Attack all party members for 2x damage.", "all_party", "none", true, "Mega Strike"],
	"chivalry": ["buff", .1, "Increases attack and defense by .1 for every 10% of health lost for 2 turns.", "self", "none", true, "Chivalry"],
	"mega_heal": ["heal", 1.10, "Heal for 10% of max health.", "self", "none", true, "Mega Heal"],
	
	#endregion
	
	#region SWAMP
	
	### GOBLIN ###
	"dagger_throw": ["attack", 1.75, "Strikes a party member inflicting 1.75x damage.", "enemy", "none", true, "Dagger Throw"],
	"poison_strike": ["attack", 1, "Attack for 1x damage and apply poison for 2 turns.", "enemy", "none", true, "Poison Dagger"],
	
	### ORC ###
	"hes_got_a_club": ["attack", 2.0, "Attack a party member for 2x damage.", "enemy", "none", true, "He's Got a Club"],
	"thick_hide": ["buff", 0.25, "Raise defense by 25% for the next 2 turns.", "self", "none", true, "Thick Hide"],
	
	### TROLL ###
	"carnage": ["buff", 2.0, "Increase attack by 2x for 2 turns.", "self", "none", true, "Carnage"],
	"piercing_gaze": ["curse", 1.0, "Petrify party member for 1 turn.", "enemy", "none", true, "Piercing Gaze"],
	
	### BOG BEAST ###
	"entangle": ["attack", 1.0, "Wrap vines around a player attacking for 1x damage and stopping their next turn.", "enemy", "none", true, "Entangle"],
	"blunt_rage": ["buff", 1.5, "Increases attack by 1.5x for 1 turn.", "self", "none", true, "Blunt Rage"],
	
	#endregion
	
	#region CURSED_TOMB
	
	### PHARAOH ###
	"call_of_the_tomb": ["special", 1.0, "Summons a mummy as a minion.", "self", "none", true, "Call of The Tomb"],
	"sacrificial_tomb": ["attack", 1.0, "Kill all minions apply damage to all enemies (.5x damage per minion) and wither for 1 turn.", "all_enemies", "none", true, "Sacrificial Tomb"],
	
	### SCARAB BEETLE ###
	"burrow": ["buff", 0.4, "Raise defense by 40% for 2 turns.", "self", "none", true, "Burrow"],
	"rough_and_tumble": ["attack", 1.75, "Attack for 1.75x damage and apply confusion for 1 turn.", "enemy", "none", true, "Rough and Tumble"],
	
	### COBRA ###
	"fang_strike": ["attack", 1.25, "Attack for 1.25x damage and apply poison for 2 turns.", "enemy", "none", true, "Fang Strike"],
	"strangle": ["attack", 1.0, "Attack for 1x damage and apply confusion for 1 turn.", "enemy", "none", true, "Strangle"], 
	
	### ANUBIS ACOLYTE ###
	"plague": ["curse", 1.0, "Forces a random curse onto the entire party for 1 turn.", "all_enemies", "none", true, "Plague"],
	"bloody_slash": ["attack", 2.0, "Attacks for 2x damage and heals half the damage dealt.", "enemy", "none", true, "Bloody Slash"],
	"underworld_consumption": ["attack", 1.25, "Attack for 1.25x damage and apply the curse of the undrworld until the end of combat.", "enemy", "none", true, "Underworld Consumption"],
	
	#endregion 
	
	#region ENCHANTED_LIBRARY
		
	### GOLEM ### 
	"rock_shield": ["buff", .4, "Raise defense by 40% for 1 turn.", "self", "none", true, "Rock Shield"],
	"diamond_crust": ["buff", .3, "Raise an allies defense by 30% for 1 turn.", "ally", "none", true, "Diamond Crust"],
	"blood_stone": ["attack", 1.0, "Attack for 1x damage, heal for .5x of damage.", "enemy", "none", true, "Blood Stone"],
	
	### EVIL LIBRARIAN ###
	"dark_blessing": ["heal", 1.25, "Read ancient literature that restores health to allies for 25% of max health, and apply weakness for 2 turns.", "all_allies", "none", true, "Dark Blessing"],
	"dark_restoration": ["special", .5, "Read ancient literature that kills itself to fully heal the enemy with the lowest hp and give it 50% damage and defense increase for 3 turns.", "other_ally", "none", true, "Dark Restoration"],
	
	### CULTIST ###
	"deluded_worship": ["buff", .25, "Raise all ally attack by 75% and apply vulnerable for 2 turns.", "all_allies", "none", true, "Deluded Worship"],
	"bloody_sacrifice": ["attack", 0.5, "Kill this enemy and apply half of all remaining health as damage to a random party member.", "enemy", "none", true, "Bloody Sacrifice"],
	 
	### DARK WIZARD ###
	"expanding_sources": ["special", 1.0, "Summons 1-2 cursed book minions.", "self", "none", true, "Expanding Source"],
	"cursed_knowledge": ["attack", 0.5, "Destroys all cursed book minions and applies a minor curse to the entire player party.", "all_enemies", "none", true, "Cursed Knowledge"],
	"dark_fire_ball": ["attack", 2, "Attack for 2x damage and apply burn for 1 turn.", "enemy", "none", true, "Dark Fire Ball"],
	
	#endregion
	
	#region HELLSCAPE
	
	### FLYING DEMON ###
	"hot_rain": ["attack", 1.5, "Shoot fire from above, attack for 1.5x damage to all party members and apply burn.", "all_enemies", "none", true, "Hot Rain"],
	"wimp": ["special", 1, "Summon a fire imp as a minion.", "self", "none", true, "Wimp"],
	"ashes": ["attack", 1.5, "Consumes all minions attack with .5x damage + 0.5 per minion consumed and apply burn.", "enemy", "none", true, "Ashes"],
	
	### LAVA FROG ###
	"lava_soup": ["heal", 1.5, "Drink lava from where you dwell, heal self for half max health.", "self", "none", true, "Lava Soup"],
	"lava_splash": ["attack", 0.75, "Attack the entire party for 0.75x damage and apply burn.", "all_enemies", "none", true, "Lava Splash"],
	
	### FIRE SERPENT ###
	"red_flame": ["attack", 1.25, "Shoot hot red flames at enemy party dealing 1.25x damage to every enemy and applying burn.", "all_enemies", "none", true, "Red Flame"],
	"white_flame": ["attack", 2, "Shoot white flames at one enemy dealing 2x damage and applying burn.", "enemy", "none", true, "White Flame"],
	"green_flame": ["heal", 1.25, "Shoot green flames at an ally and heal them for a 25% of their total health.", "ally", "none", true, "Green Flame"],
	
	### Hellhound ###
	"hellfire": ["attack", 2, "Attack for 2x damage and apply burn for 2 turns.", "enemy", "none", true, "Hellfire"],
	"death_omen": ["curse", 1.5, "Apply 1.5x vunerable to all party members for 2 turns.", "all_enemies", "none", true, "Death Omen"],
	"hells_guardian": ["buff", .5, "Increase defense by .5 for 2 turns.", "self", "none", true, "Hells Guardian"],
	
	#endregion
	
	#region FROZEN CAVERN
	
	### FROST TROLLS ###
	"even_temper": ["buff", 2, "Increase attack by 2x for 2 turns.", "self", "none", true, "Even Temper"],
	"dominating_presence": ["curse", 1, "Petrify all party members for 1 turn.", "all_enemies", "none", true, "Dominating Presence"],
	"frozen_fist": ["attack", 1.5, "Attack for 1.5x damage apply frozen for 1 turn.", "enemy", "none", true, "Frozen Fist"],
	
	### MAMMOTH ###
	"triumphate_cry": ["curse", 1, "Apply weakness and vulnerable to all party members for 2 turns.", "all_enemies", "none", true, "Triumphant Cry"],
	"frozen_stomp": ["attack", 1.5, "Attack for 1.75x damage and apply frozen for 1 turn.", "enemy", "none", true, "Frozen Stomp"],
	"mobile_fortress": ["buff", 0.5, "Increase attack and defense by 1.5x for 2 turns.", "self", "none", true, "Mobile Fortress"],
	
	### SABERTOOTH TIGER ###
	"mirage": ["special", 1, "Fills every available enemy slot with mirages. If the original is attacked all mirages are destroyed.", "self", "none", true, "Mirage"],
	"cold_blooded": ["attack", 1.75, "Attacks for 1.75x damage and applies petrified for 1 turn", "enemy", "none", true, "Cold Blooded"],
	"frozen_fangs": ["attack", 1.5, "Attacks for 1.5x damage and applies frozen for 1 turn.", "enemy", "none", true, "Frozen Fangs"],
	
	### YETI ###
	"blizzard": ["attack", 1.75, "Attack all party members for 1.75x damage and apply frozen.", "all_enemies", "none", true, "Blizzard"],
	"mountain_guardian": ["buff", .5, "Raise defense by .5 for 1 turn, apply weakness to all party members.", "self", "none", true, "Mountain Guardian"],
	
	#endregion
	
	#region DRAGON DEN
	
	### DRAKE ###
	"air_burst": ["attack", 1.75, "Attack for 1.75x damage, apply vulnerable to all enemies for 1 turn.", "enemy", "none", true, "Air Burst"],
	"earth_burst": ["attack", 1.25, "Attack for 1.25x damage, apply defense bonus to self for 1 turn.", "enemy", "none", true, "Earth Burst"],
	"water_burst": ["attack", 1.5, "Attack for 1.5x damage, chance to apply weakness to all enemies for 1 turn.", "all_enemies", "none", true, "Water Burst"],
	"fire_burst": ["attack", 2, "Attack for 2x damage, apply burn to all enemies for 1 turn.", "enemy", "none", true, "Fire Burst"],
	"lesser_draconic_aura": ["curse", 0.75, "Apply weakness and vulnerable to party member for 1 turn.", "all_enemies", "none", true, "Lesser Draconic Aura"],
	
	### KOBOLD ###
	"draconic_sacrifice": ["special", 1, "if no drakes are present in the room can take away half the health of every kobold to summon a drake. Else: kills all kobolds and doubles the drakes attack and health and adds a 0.25x defense modifier.", "ally", "none", true, "Draconic Sacrifice"],
	"draconic_trap": ["special", 1, "Apply a draconic trap curse to a player for 1 turn(If the cursed player attacks a draconic being they are attacked themselves instead).", "enemy", "none", true, "Draconic Trap"],
	
	### WYVERN ###
	"lesser_dragon_breathe": ["attack", 1.5, "Attack for 1.5x damage and apply burn for 3 turns.", "enemy", "none", true, "Lesser Dragon Breathe"],
	
	### DRAGON ###
	"draconic_aura": ["curse", 1, "Reduce defense modifier of all party members to 0, apply weakness and vulnerable for 1 turn.", "all_enemies", "none", true, "Draconic Aura"],
	"dragon_breathe": ["attack", 2.5, "Attack for 2.5x damage and apply burn for 3 turns.", "enemy", "none", true, "Dragons Breathe"],
	"dragon_heart": ["heal", 1.2, "Heal for 20% of max health, increase attack and defense damage by .5 for 1 turn.", "self", "none", true, "Dragons Heart"]
	
	#endregion
	
	#endregion
	
	}

var selected_card: Node
var screen_size
var is_hovering_on_card

func _ready() -> void:
	var screen = CAMERA.get_viewport_rect().size
	screen_size = screen / CAMERA.zoom

func get_cards_for_class(char_class: String) -> Array:
	var result: Array = []
	for card_name in card_def:
		var card = card_def[card_name]
		# include the class's cards, plus universal ones ("none")
		if card[4] == char_class or card[4] == "none":
			result.append(card_name)
	return result

func on_hovered_over_card(card: Node) -> void:
	if !is_hovering_on_card:
		tooltip.show_info(get_inspection_data(card.card_key))
		is_hovering_on_card = true
		highlight_card(card, true)

func on_hovered_off_card(card: Node) -> void:
	highlight_card(card, false)
	
	is_hovering_on_card = false
	
	var new_card_hovered = raycast_check_for_event()

	if new_card_hovered && new_card_hovered.is_in_group("Card"):
		tooltip.description_visual.text = ""
		tooltip.show_info(get_inspection_data(new_card_hovered.card_key))
		highlight_card(new_card_hovered, true)
		is_hovering_on_card = true
	else:
		tooltip.hide_info()
	
func highlight_card(card: Node, hovered: bool) -> void:
	if hovered:
		card.scale = Vector2(1.05, 1.05)
		card.z_index = 3
	else:
		card.scale = Vector2(1, 1)
		card.z_index = 2

func on_card_pressed(card: Node) -> void:
	selected_card = card
	COMBAT.on_card_clicked(card)

func raycast_check_for_event() -> Node:
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collision_mask = COLLISION_MASK_CARD
	var result = space_state.intersect_point(parameters)
	if result.size() > 0:
		return get_card_with_highest_z_index(result)
	return null

func get_card_with_highest_z_index(cards: Array) -> Node:
	var highest_z_card = cards[0].collider.get_parent()
	var highest_z_index = highest_z_card.z_index
	
	for i in range(1, cards.size()):
		var current_card = cards[i].collider.get_parent()
		if current_card.z_index > highest_z_index:
			highest_z_card = current_card
			highest_z_index = current_card.z_index
	return highest_z_card
	
func add_card_to_hand(card_key: String) -> Node:
	if !card_def.has(card_key):
		push_error(card_key, " is not found in Card Database!")
		return null
	
	var card: Node2D = card_scene.instantiate()
	card.card_key = card_key
	
	hand.add_child(card)
	hand_cards.append(card)
	var card_text: String = card_def[card_key][6]
	var color: Color = get_card_color(get_card_type(card_key))
	card.set_title_text(str(card_text), color)
	card.set_card_sprite(get_card_type(card_key))
	
	connect_card_signals(card)
	update_hand_layout()
	
	highlight_card(card, false)
	
	return card

func get_card_color(card_type: String) -> Color:
	match card_type:
		"attack":
			return Color(1, 0, 0)
		"heal":
			return Color(0, 1, 0)
		"buff":
			return Color(1, 0.5, 0)
		"curse":
			return Color(0.3, 0, 0.5)
		"special":
			return Color(1, 1, 0)
		_:
			return Color(1, 1, 1)

func remove_card(card: Node2D) -> void:
	if !is_instance_valid(card):
		return
		
	hand_cards.erase(card)
	card.queue_free()
	update_hand_layout()

func remove_card_by_key(card_key: String) -> bool:
	for card in hand_cards:
		if card.card_key == card_key:
			remove_card(card)
			return true
	
	return false

func connect_card_signals(card) -> void:
	card.connect("hovered", on_hovered_over_card)
	card.connect("hovered_off", on_hovered_off_card)
	card.connect("clicked", on_card_pressed)

func set_hand(cards: Dictionary) -> void:
	#Remove the previous hand
	for card in hand_cards:
		if is_instance_valid(card):
			card.queue_free()
	
	hand_cards.clear()
	
	#Add each non-empty card from the character's card dictionary
	for value in cards.values():
		if value == null:
			continue
		
		var key := str(value)
		if key.is_empty():
			continue
			
		add_card_to_hand(key)

func update_hand_layout() -> void:
	if !is_inside_tree():
		return
	
	var card_count := hand_cards.size()
	if card_count == 0:
		return
	
	var viewport_size = hand.get_viewport_rect().size
	var world_size = viewport_size / CAMERA.zoom
	var center = CAMERA.get_screen_center_position()
	
	
	var start = center + Vector2(-world_size.x*.25, world_size.y*0.22)
	var end = center + Vector2(world_size.x*.25, world_size.y*0.22)
	var control = center + Vector2(0, world_size.y*0.08)
	
	for i in range(card_count):
		var card := hand_cards[i]
		var t := float(i + 1) / float(card_count + 1)
		var one_minus_t := 1.0 - t
		
		card.position = (
			one_minus_t * one_minus_t * start + 2.0
			* one_minus_t * t * control + t * t * end
		)+Vector2(0, 100)
		
		card.rotation = deg_to_rad(lerp(-18.0, 18.0, t))
		card.z_index = i
		
#Returns the entire definition for a card
func get_card_data(card_key) -> Array:
	if (!card_def.has(card_key)):
		push_warning("Card not found: "+str(card_key))
		return []

	return card_def[card_key]

#Returns an individual card's type
func get_card_type(card_key) -> String:
	var data: Array = get_card_data(card_key)
	if (data.is_empty()):
		return ""
	
	return String(data[0])
	
#Returns an individual card's type
func get_card_value(card_key) -> float:
	var data: Array = get_card_data(card_key)
	if (data.is_empty()):
		return 0
	
	return float(data[1])
	
#Returns an individual card's type
func get_card_desc(card_key) -> String:
	var data: Array = get_card_data(card_key)
	if (data.is_empty()):
		return ""
	
	return String(data[2])

#processes modifiers at the start of the turn
func process_start_of_turn(character: Node, all_characters: Array[Node]) -> void:
	modifier_system.process_start_of_turn_trigger(character, &"start_of_turn", all_characters)

func process_owner_start_of_turn(character: Node, party_queue: Array[Node], enemy_queue: Array[Node]) -> void:
	modifier_system.process_owner_start_of_turn_trigger(character, party_queue, enemy_queue)

func get_inspection_data(card_key: String) -> Dictionary:
	var lines: Array[String] = []

	lines.append("Description")
	lines.append("\n"+get_card_desc(card_key))
	
	return {
		"type": "card",
		"title": card_key,
		"lines": lines
	}

func use_card(owner: Node, card_key: String, _target: Array, all_enemies: Array[Node], all_party: Array[Node], study_time_buff: float = 1.0) -> bool:
	$Panel/ScrollContainer/GridContainer/Label.text = str(owner.type) + " played " + card_key
	
	var card_type: String = get_card_type(card_key)
	var effect_value: float = get_card_value(card_key)
	var random: int = randi_range(1, 100) #Determines chance based card values
	
	var applied: bool = false # checks whether a card has been used
	var study_time_card: String = ""
	
	#Study Time Exception Handling
	if card_key == "study_time":
		var available_cards: Array = []
		for card in card_def:
			var _type = get_card_type(card)
			if _type == "attack":
				available_cards.append(card)
		study_time_card = available_cards.pick_random()
		owner.unlock_card(study_time_card)
		var current_hand_size: int = 0
		for i in owner.cards:
			current_hand_size += 1
		owner.equip_card(current_hand_size+1, study_time_card)
	
	for i in range(_target.size()):
		var target = _target[i]
		
		if (!owner.can_use_card(card_key)):
			push_error("Character has not unlocked: "+card_key)
			return false
			
		if !card_def.has(card_key):
			push_error("Card not found: "+card_key)
			return false
		
		if (!is_instance_valid(owner) || owner.is_queued_for_deletion()):
			push_error("Owner is not valid!")
			return false
			 
		if (!is_instance_valid(target) || target.is_queued_for_deletion()):
			push_warning("Target is not valid!")
			continue
			
		match card_type:
			
	################################### ATTACK #####################################
			
			"attack":
				var base_damage: float = owner.stats[1] * effect_value
				var damage_applied: bool = false
				#region PLAYER
				
				#Unique Card Calculations
				match card_key:
					"decisive_blow":
						if target.stats[0] < (target.max_health * 0.5):
							base_damage = owner.stats[1] * (effect_value+2.0)
						else:
							base_damage = owner.stats[1]
						damage_applied = true
					
					"vegas_fireball":
						if (random <= 50): #50% chance
							base_damage = owner.stats[1] * (effect_value/12) #0.25
						else:
							base_damage = owner.stats[1] * effect_value
							target.add_modifier(&"burn_next", &"start_of_turn", owner.stats[1]*effect_value/2, 1, 1, owner)
						damage_applied = true
					
					"fireball_maxima":
						if random <= 20:
							base_damage = owner.stats[1] * effect_value
							target.add_modifier(&"burn_next", &"start_of_turn", owner.stats[1]*effect_value/2, 1, 1, owner)
						else:
							base_damage = owner.stats[1] * (effect_value/5)
						damage_applied = true
							
					"arrow_barrage":
						if random <= 20: #20% chance
							base_damage = owner.stats[1] * (effect_value*8) #2x
						else:
							base_damage = owner.stats[1] * (effect_value*5) #1.25x
						damage_applied = true
						
					"freeze_arrow":
						if random <= 25: #25% chance
							target.add_modifier(&"freeze_next", &"start_of_turn", effect_value, 1, 1, owner)
						
					"heavenly_blow":
						var holy_power: float = 0.0
						
						for character in all_party:
							if (character.stats[0] >= (character.max_health/2)):
								holy_power += 1.0
						
						if (holy_power <= 0.0):
							holy_power = 1.0
						
						base_damage = owner.stats[1] * (effect_value*holy_power)
						damage_applied = true
						
					"poison_potion":
						applied = target.add_modifier(&"poison_next", &"start_of_turn", owner.stats[1]*effect_value, 3, 3, owner)
					
					"pick_pocket":
						if random <= 70:
							target.add_modifier(&"confuse_next", &"start_of_turn", effect_value, 1, 1, owner)
					
					"thorny_vines":
						if random <= 70:
							target.add_modifier(&"petrify_next", &"start_of_turn", effect_value, 1, 1, owner)
					
					"enrage":
						base_damage = owner.stats[1] * effect_value
						
						if is_instance_valid(COMBAT) and COMBAT.is_inside_tree():
							if is_instance_valid(CAMERA) and CAMERA.is_inside_tree():
								CAMERA.shake(10.0, 25.0)

							COMBAT.hitstop(0.07)
						
						if random <= 45:
							owner.process_enrage_damage(base_damage, target, all_enemies+all_party)
							
						damage_applied = true
					
					"spirit_sacrifice":
						var skeleton_kills: float = 0.0
						var kill_list: Array = []
						
						for j in range(all_party.size()):
							var skelly = all_party[j]
							
							if (!is_instance_valid(skelly)):
								continue
							
							if skelly.type == "skeleton_summon":
								kill_list.append(skelly)
								skeleton_kills += 1.5
								
						for kill in kill_list:
							modifier_system.deal_damage(owner, kill, 10000, all_enemies+all_party)
							
						base_damage = owner.stats[1] * (effect_value+skeleton_kills)
						damage_applied = true
					
				#endregion
				
				#region MONSTER
					"poison_strike":
						applied = target.add_modifier(&"poison_next", &"start_of_turn", effect_value*owner.stats[1], 2, 2, owner)
						
					"entangle":
						if random <= 70:
							target.add_modifier(&"petrify_next", &"start_of_turn", effect_value, 1, 1, owner)
					
					"sacrificial_tomb":
						var mummy_kills: float = 0.0
						var kill_list: Array = []
						
						for j in range(all_enemies.size()):
							var mum = all_enemies[j]
							
							if (!is_instance_valid(mum)):
								continue
							
							if mum.type == "mummy":
								kill_list.append(mum)
								mummy_kills += .5
								
						for kill in kill_list:
							modifier_system.deal_damage(owner, kill, 10000, all_enemies+all_party)

						base_damage = owner.stats[1] * (effect_value+mummy_kills)
						target.add_modifier(&"poison_next", &"start_of_turn", owner.stats[1], 1, 1, owner)
						damage_applied = true
					
					"cursed_knowledge":
						var book_kills: float = 0.0
						var kill_list: Array = []
						
						for j in range(all_enemies.size()):
							var book = all_enemies[j]
							
							if (!is_instance_valid(book)):
								continue
							
							if book.type == "cursed_book":
								kill_list.append(book)
								book_kills += 0.75
								
						for kill in kill_list:
							modifier_system.deal_damage(owner, kill, 10000, all_enemies+all_party)
						
						base_damage = owner.stats[1] * (effect_value+book_kills)
						var curse: String = [&"weakness", &"petrify_next", &"poison_next", &"vulnerable", &"knowledge_restriction", &"slowness"].pick_random()
						
						if (curse == &"weakness" || curse == &"slowness"):
							target.add_modifier(curse, &"start_of_turn", effect_value, 1, 1, owner)
						else:
							target.add_modifier(curse, &"start_of_turn", owner.stats[1]*effect_value, 1, 1, owner)
						
						damage_applied = true
						
					"rough_and_tumble":
						if random <= 70:
							target.add_modifier(&"confuse_next", &"start_of_turn", effect_value, 1, 1, owner)
					
					"strangle":
						if random <= 70:
							target.add_modifier(&"confuse_next", &"start_of_turn", effect_value, 1, 1, owner)
					
					"underworld_consumption":
						applied = target.add_modifier(&"underworld_curse", &"incoming_healing", effect_value, -1, -1, owner)
					
					"bloody_sacrifice":
						base_damage = owner.stats[0]*effect_value
						target.add_modifier(&"bloodied", &"start_of_turn", effect_value, -1, -1, owner)
						modifier_system.deal_damage(owner, owner, 100000, all_enemies+all_party)
						damage_applied = true
					
					"dark_fire_ball":
						target.add_modifier(&"burn_next", &"start_of_turn", owner.stats[1]*effect_value, 1, 1, owner)
					
					"hot_rain":
						target.add_modifier(&"burn_next", &"start_of_turn", owner.stats[1]*effect_value, 1, 1, owner)
					
					"ashes":
						var imp_kills: float = 0.0
						var kill_list: Array = []
						
						for j in range(all_enemies.size()):
							var imp = all_enemies[j]
							
							if (!is_instance_valid(imp)):
								continue
							
							if imp.type == "fire_imp":
								kill_list.append(imp)
								imp_kills += .5
								
						for kill in kill_list:
							modifier_system.deal_damage(owner, kill, 10000, all_enemies+all_party)

						base_damage = owner.stats[1] * (effect_value+imp_kills)
						target.add_modifier(&"burn_next", &"start_of_turn", owner.stats[1], 1, 1, owner)
						damage_applied = true
					
					"lava_splash":
						applied = target.add_modifier(&"burn_next", &"start_of_turn", owner.stats[1]*effect_value, 1, 1, owner)
					
					"red_flame":
						applied = target.add_modifier(&"burn_next", &"start_of_turn", owner.stats[1]*effect_value, 1, 1, owner)
						
					"white_flame":
						applied = target.add_modifier(&"burn_next", &"start_of_turn", owner.stats[1]*effect_value, 2, 2, owner)
						
					"hellfire":
						applied = target.add_modifier(&"burn_next", &"start_of_turn", owner.stats[1]*effect_value, 2, 2, owner)
					
					"frozen_fist":
						if random <= 60:
							target.add_modifier(&"freeze_next", &"start_of_turn", effect_value, 1, 1, owner)
					
					"frozen_stomp":
						if random <= 60:
							target.add_modifier(&"freeze_next", &"start_of_turn", effect_value, 1, 1, owner)
					
					"cold_blooded":
						if random <= 60:
							target.add_modifier(&"pertify_next", &"start_of_turn", effect_value, 1, 1, owner)
					
					"frozen_fangs":
						if random <= 60:
							target.add_modifier(&"freeze_next", &"start_of_turn", effect_value, 1, 1, owner)
						
					"blizzard":
						if random <= 70:
							target.add_modifier(&"freeze_next", &"start_of_turn", effect_value, 1, 1, owner)
						
					"air_burst":
						applied = target.add_modifier(&"vulnerable", &"incoming_damage", 1.5, 1, 1, owner)
					
					"earth_burst":
						applied = owner.add_modifier(&"defense_bonus", &"incoming_damage", 0.75, 1, 1, owner)
						
					"water_burst":
						applied = target.add_modifier(&"weakness", &"outgoing_damage", 0.85, 1, 1, owner)
					
					"fire_burst":
						applied = target.add_modifier(&"burn_next", &"start_of_turn", effect_value*2, 1, 1, owner)
					
					"dragon_breathe":
						applied = target.add_modifier(&"burn_next", &"start_of_turn", effect_value*2, 3, 3, owner)
					
					"lesser_dragon_breathe":
						applied = target.add_modifier(&"burn_next", &"start_of_turn", effect_value*2, 3, 3, owner)
					
				#endregion
				
				if (damage_applied == false):
					base_damage = (owner.stats[1] * effect_value)*study_time_buff
				
				var damage_dealt: float = modifier_system.deal_damage(owner, target, base_damage, all_enemies+all_party)
				if is_instance_valid(COMBAT) and COMBAT.is_inside_tree():
					if is_instance_valid(CAMERA) and CAMERA.is_inside_tree():
						CAMERA.shake(10.0, 25.0)

					COMBAT.hitstop(0.07)
				if (card_key == "arrow_barrage"
				|| card_key == "freeze_arrow"
				|| card_key == "longshot"
				|| card_key == "shoot_arrow"
				|| card_key == "shoot_bolt"
				|| card_key == "dagger_throw"):
					COMBAT.SFX[5].play()
				else:
					if damage_dealt < 5:
						COMBAT.SFX[0].pitch_scale = randf_range(1.4, 0.75)
						COMBAT.SFX[0].play()
					elif damage_dealt < 12:
						COMBAT.SFX[1].pitch_scale = randf_range(1.2, 0.8)
						COMBAT.SFX[1].play()
					else:
						COMBAT.SFX[2].pitch_scale = randf_range(1.2, 0.8)
						COMBAT.SFX[2].play()
				applied = true
				# Soul reaping heals based on actual damage dealt
				if card_key == "soul_reaping" || card_key == "bloody_slash":
					var max_heal = owner.max_health - owner.stats[0]
					var healing = snapped(minf(max_heal, (damage_dealt*2)), 0.1)
					if (card_key == "blood_stone"):
						healing = snapped(minf(owner.max_health, owner.stats[0]+(damage_dealt/2)), 0.1)
					owner.heal(healing)
					owner.healthbar.set_health(owner.stats[0])
	#################################### HEAL ######################################

			"heal":
				var healing: float = target.max_health * (effect_value - 1.0)
				target.heal(healing)
				target.healthbar.set_health(target.stats[0])
				COMBAT.SFX[3].play()
				applied = true
				
				match card_key:
					"dragon_heart":
						target.add_modifier(&"damage_multiplier", &"outgoing_damage", 1.5, 1, 1, owner)
						target.add_modifier(&"defense_bonus", &"incoming_damage", 0.5, 1, 1, owner)
					
					"dark_blessing":
						target.add_modifier(&"weakness", &"outgoing_damage", effect_value-0.5, 2, 2, owner)
					
	#################################### BUFF ######################################

			"buff":
				match card_key:
					
					#region PLAYER
					
					#Parry Type Buffs
					"swordsmanship":
						applied = target.add_modifier(&"parry_next", &"incoming_damage", effect_value, 1, 1, owner)
					
					"magical_field":
						applied = target.add_modifier(&"parry_next", &"incoming_damage", effect_value, 1, 1, owner)
					
					#Defense Type Buffs
					"knights_defense":
						applied = target.add_modifier(&"block_next", &"incoming_damage", effect_value, 1, -1, owner)
						
					"dwarven_plating":
						applied = target.add_modifier(&"defense_bonus", &"incoming_damage", effect_value, 1, 1, owner)
					
					"self_improvement":
						var defense_applied = target.add_modifier(&"defense_bonus", &"incoming_damage", effect_value-1.0, 1, 1, owner)
						var damage_applied = target.add_modifier(&"damage_multiplier", &"outgoing_damage", effect_value, 1, 1, owner)
						applied = defense_applied && damage_applied
						
					"student_enrollment":
						var defense_applied = target.add_modifier(&"defense_bonus", &"incoming_damage", effect_value-1.0, 2, 2, owner)
						var damage_applied = target.add_modifier(&"damage_multiplier", &"outgoing_damage", effect_value, 2, 2, owner)
						applied = defense_applied && damage_applied
					
					#Attack Type Buffs
					"dwarven_weaponry":
						applied = target.add_modifier(&"damage_multiplier", &"outgoing_damage", effect_value, 1, 1, owner)
						
					"robust_potion":
						applied = target.add_modifier(&"damage_multiplier", &"outgoing_damage", effect_value, 2, 2, owner)
						
					"backstab":
						var damage_applied = target.add_modifier(&"damage_multiplier", &"outgoing_damage", effect_value, 1, 1, owner)
						var vulnerable_applied = target.add_modifier(&"vulnerable", &"incoming_damage", effect_value-1.0, 1, 1, owner)
						applied = damage_applied && vulnerable_applied
						
					"gaia_blessing":
						applied = target.add_modifier(&"damage_multiplier", &"outgoing_damage", effect_value, 2, 2, owner)
				
				#endregion
				
					#region MONSTER
					"rally":
						applied = target.add_modifier(&"damage_multiplier", &"outgoing_damage", effect_value, 1, 1, owner)
					
					"chivalry":
						var health_lost: float = 1.0 - (float(target.stats[0]) / target.max_health)
						var health_bonus: int = floori(health_lost * 10.0)
						
						var damage_applied = target.add_modifier(&"damage_multiplier", &"outgoing_damage", 1.0 + (effect_value * health_bonus * 0.1), 2, 2, owner)
						var defense_applied = target.add_modifier(&"defense_bonus", &"incoming_damage", effect_value * health_bonus * 0.1, 2, 2, owner)
						applied = damage_applied && defense_applied
						
					"thick_hide":
						applied = target.add_modifier(&"defense_bonus", &"incoming_damage", effect_value, 2, 2, owner)
						
					"carnage":
						applied = target.add_modifier(&"damage_multiplier", &"outgoing_damage", effect_value, 2, 2, owner)
						
					"blunt_rage":
						applied = target.add_modifier(&"damage_multiplier", &"outgoing_damage", effect_value, 1, 1, owner)
						
					"burrow":
						applied = target.add_modifier(&"defense_bonus", &"incoming_damage", effect_value, 2, -2, owner)
						
					"fang_strike":
						applied = target.add_modifier(&"poison_next", &"start_of_turn", effect_value, 2, 2, owner)
						
					"rock_shield":
						applied = target.add_modifier(&"defense_bonus", &"incoming_damage", effect_value, 1, 1, owner)
					
					"diamond_crust":
						applied = target.add_modifier(&"defense_bonus", &"incoming_damage", effect_value, 1, 1, owner)
					
					"deluded_worship":
						var vulnerable_applied = target.add_modifier(&"vulnerable", &"incoming_damage", effect_value+1, 2, 2, owner)
						var damage_applied = target.add_modifier(&"damage_multiplier", &"outgoing_damage", effect_value*7, 2, 2, owner)
						applied = vulnerable_applied && damage_applied
					
					"hells_guardian":
						applied = target.add_modifier(&"defense_bonus", &"incoming_damage", effect_value, 2, 2, owner)
					
					"even_temper":
						applied = target.add_modifier(&"damage_multiplier", &"outgoing_damage", effect_value, 2, 2, owner)
					
					"mobile_fortress":
						var damage_applied = target.add_modifier(&"damage_multiplier", &"outgoing_damage", effect_value*3, 2, 2, owner)
						var defense_applied = target.add_modifier(&"defense_bonus", &"incoming_damage", effect_value/2, 2, 2, owner)
						applied = damage_applied && defense_applied
						
					"mountain_guardian":
						applied = target.add_modifier(&"defense_bonus", &"incoming_damage", effect_value, 1, 1, owner)
						for character in all_party:
							character.add_modifier(&"weakness", &"outgoing_damage", effect_value + .25, 1, 1, owner)
						
					#endregion
	################################### CURSE ######################################
			
			"curse":
				match card_key:
					
					#region PLAYER
					
					"explosive":
						applied = target.add_modifier(&"explosive", &"start_of_owner_turn", owner.stats[1]*effect_value, 1, 1, owner)
					
					"hunters_mark":
						applied = target.add_modifier(&"huntersmark", &"incoming_damage", effect_value, -1, -1, owner)
					
					"drunken_rage":
						applied = target.add_modifier(&"drunken_rage", &"outgoing_damage", effect_value, 2, 2, owner)
						
					"taunt":
						if random <= 75:
							target.add_modifier(&"taunt", &"outgoing_damage", effect_value, 1, 1, owner)
						applied = true
					
					#endregion
					
					#region MONSTER
					
					"piercing_gaze":
						if random <= 75:
							target.add_modifier(&"petrify_next", &"start_of_turn", effect_value, 1, 1, owner)
						applied = true
						
					"plague":
						var curse: String = [&"weakness", &"petrify_next", &"poison_next", &"vulnerable", &"burn_next"].pick_random()
						
						if (curse == &"weakness"):
							target.add_modifier(curse, &"start_of_turn", effect_value-0.4, 1, 1, owner)
						elif (curse == &"vulnerable"):
							target.add_modifier(curse, &"start_of_turn", effect_value, 1, 1, owner)
						else:
							target.add_modifier(curse, &"start_of_turn", owner.stats[1]*effect_value, 1, 1, owner)
						applied = true
						
					"death_omen":
						applied = target.add_modifier(&"vulnerable", &"incoming_damage", effect_value, 2, 2, owner)
					
					"dominating_presence":
						if random <= 60:
							target.add_modifier(&"petrify_next", &"start_of_turn", effect_value, 1, 1, owner)
						applied = true
						
					"triumphate_cry":
						var weakness_applied = target.add_modifier(&"weakness", &"outgoing_damage", effect_value*0.75, 2, 2, owner)
						var vulnerable_applied = target.add_modifier(&"vulnerable", &"incoming_damage", effect_value*1.5, 2, 2, owner)
						applied = weakness_applied && vulnerable_applied
						
					"lesser_draconic_aura":
						var weakness_applied = target.add_modifier(&"weakness", &"outgoing_damage", effect_value*0.3, 1, 1, owner)
						var vulnerable_applied = target.add_modifier(&"vulnerable", &"incoming_damage", effect_value*1.5, 1, 1, owner)
						applied = weakness_applied && vulnerable_applied
						
					"draconic_aura":
						for mod in target.modifiers:
							target.remove_modifier(mod.get("id"))
						var weakness_applied = target.add_modifier(&"weakness", &"outgoing_damage", effect_value*0.3, 2, 2, owner)
						var vulnerable_applied = target.add_modifier(&"vulnerable", &"incoming_damage", effect_value*1.5, 2, 2, owner)
						applied = weakness_applied && vulnerable_applied
						
					#endregion
					
	################################### SPECIAL ####################################
			
			"special":
				match card_key:
					
					"study_time":
						print(owner.type, " Used: ", study_time_card)
						use_card(owner, study_time_card, _target, all_enemies, all_party, 2.0)
						owner.remove_card(study_time_card)
						applied = true
						
					"arise":
						var team_size: int
						
						if (owner.is_in_group("Party")):
							team_size = all_party.size()
						else:
							team_size = all_enemies.size()
						
						if (team_size < 6):
							COMBAT.spawn_summon("skeleton_summon", "Party", owner)
							applied = true
						else:
							applied = false
							push_error("Party is full cannot summon more!")
						
					"mans_best_friend":
						var team_size: int
						
						if (owner.is_in_group("Party")):
							team_size = all_party.size()
						else:
							team_size = all_enemies.size()
						
						if (team_size < 6):
							COMBAT.spawn_summon("dog_summon", "Party", owner)
							applied = true
						else:
							applied = false
							push_error("Party is full cannot summon more!")
					
					"call_of_the_tomb":
						var team_size: int
						
						if (owner.is_in_group("Party")):
							team_size = all_party.size()
						else:
							team_size = all_enemies.size()
						
						if (team_size < 6):
							COMBAT.spawn_summon("mummy", "Enemy", owner)
							applied = true
						else:
							applied = false
							push_error("Party is full cannot summon more!")
					
					"dark_restoration":
						
						var healing: float = target.max_health
						target.heal(healing)
						target.healthbar.set_health(target.stats[0])
						
						target.add_modifier(&"damage_multiplier", &"outgoing_damage", effect_value+1.0, 3, 3, owner)
						target.add_modifier(&"defense_bonus", &"incoming_damage", effect_value, 3, 3, owner)
						modifier_system.deal_damage(owner, owner, 10000, all_enemies+all_party)
						if is_instance_valid(COMBAT) and COMBAT.is_inside_tree():
							if is_instance_valid(CAMERA) and CAMERA.is_inside_tree():
								CAMERA.shake(10.0, 25.0)

							COMBAT.hitstop(0.07)
						
						applied = true
					
					"expanding_sources":
						var team_size: int
						
						if (owner.is_in_group("Party")):
							team_size = all_party.size()
						else:
							team_size = all_enemies.size()

						if random <= 30:
							if ((team_size+1) < 6):
								COMBAT.spawn_summon("cursed_book", "Enemy", owner)
								COMBAT.spawn_summon("cursed_book", "Enemy", owner)
								applied = true
							else:
								push_error("Party is full cannot summon more!")
						else:
							if (team_size < 6):
								COMBAT.spawn_summon("cursed_book", "Enemy", owner)
								applied = true
							else:
								push_error("Party is full cannot summon more!")
					
					"wimp":
						var team_size: int
						
						if (owner.is_in_group("Party")):
							team_size = all_party.size()
						else:
							team_size = all_enemies.size()

						if (team_size < 6):
							COMBAT.spawn_summon("fire_imp", "Enemy", owner)
							applied = true
						else:
							push_error("Party is full cannot summon more!")
					"mirage":
						if owner.add_modifier(&"mirage_guard", &"incoming_damage", effect_value, -1, -1, owner) == false:
							return false
						
						var current_used_slots: Array = []
						for used_slot in all_enemies:
							if !is_instance_valid(used_slot):
								continue
							
							if used_slot.is_queued_for_deletion():
								continue
							
							current_used_slots.append(int(used_slot.slot))
						current_used_slots.sort()
						
						for empty_slot in range(1, owner.total_slots+1):
							if empty_slot in current_used_slots:
								continue
							
							COMBAT.spawn_summon("mirage", "Enemy", owner)
						
						applied = true
						
					"draconic_sacrifice":
						var drake_types: Array[String] = [
							"drake_air",
							"drake_water",
							"drake_earth",
							"drake_fire",
							"wyvern"
						]
						
						var drakes_present: bool = false
						var enemies_to_process: Array = all_enemies.duplicate()
						
						for enemy in enemies_to_process:
							if !is_instance_valid(enemy) || enemy.is_queued_for_deletion():
								continue
								
							if enemy.type in drake_types:
								drakes_present = true
								break
								
						if !drakes_present:
							var summoned_drake: String = ["drake_air", "drake_water", "drake_earth", "drake_fire", "wyvern"].pick_random()
							
							COMBAT.spawn_enemies(summoned_drake, 1)
							
							for enemy in enemies_to_process:
								if !is_instance_valid(enemy) || enemy.is_queued_for_deletion():
									continue
								
								if enemy.type != "kobold":
									continue
								
								var sacrifice_damage: float = enemy.stats[0] * 0.5
								
								enemy.stats[0] = snapped(enemy.stats[0] - sacrifice_damage, 0.1)
								enemy.take_damage(sacrifice_damage)
								enemy.healthbar.set_health(enemy.stats[0])
								enemy.check_death()
								
						else:
							for enemy in enemies_to_process:
								if !is_instance_valid(enemy) || enemy.is_queued_for_deletion():
									continue
								
								if enemy.type == "kobold":
									modifier_system.deal_damage(owner, enemy, 10000000, all_enemies+all_party)
								elif enemy.type in drake_types:
									enemy.add_modifier(&"damage_multiplier", &"outgoing_damage", 2, -1, -1, owner)
									enemy.add_modifier(&"defense_bonus", &"incoming_damage", .5, -1, -1, owner)
						
						applied = true
					
					"draconic_trap":
						applied = target.add_modifier(&"draconic_trap", &"outgoing_damage", target.stats[1], 2, 2, owner)
	return applied
