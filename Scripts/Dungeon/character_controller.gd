extends CharacterBody2D

@onready var healthbar = $Healthbar
@onready var damage_numbers = $DamageNumbersOrigin
@onready var card_controller = get_node("../HUD")
@onready var COMBAT = get_parent()
@onready var CAMERA = get_node("../Camera2D")
@onready var SPRITE = $Sprite2D
@onready var OUTLINE = $Outline
@onready var TITLE = $Label
@onready var inspect_area = $Area2D
@onready var SFX: Array = [get_node("../WeakStrike"),get_node("../Explosion")]
@onready var SPECIAL_EFFECT = $SpecialEffects

var modifier_system = preload("res://Scripts/Dungeon/modifier_control.gd").new()

const IDLE_POSITION_PARTY = [Vector2(-480, -96), 
						Vector2(-352, 0), 
						Vector2(-480, 96),
						Vector2(-224, -96),
						Vector2(-96, 0), 
						Vector2(-224, 96)]

const ACTIVE_POSITION_PARTY = [Vector2(-432, -96), 
						Vector2(-304, 0), 
						Vector2(-432, 96),
						Vector2(-176, -96),
						Vector2(-48, 0), 
						Vector2(-176, 96)]
						
const IDLE_POSITION_ENEMY = [Vector2(480, -96), 
						Vector2(352, 0), 
						Vector2(480, 96),
						Vector2(224, -96), 
						Vector2(96, 0), 
						Vector2(224, 96)]
						
const ACTIVE_POSITION_ENEMY = [Vector2(432, -96), 
						Vector2(304, 0), 
						Vector2(432, 96),
						Vector2(176, -96), 
						Vector2(48, 0), 
						Vector2(176, 96)]

const CHARACTER_PROFILES: Dictionary = {
	"knight": {
		"sprite_pos": Vector2(-8, 0),
		"label_pos": Vector2(-72, -108),
		"healthbar_pos": Vector2(-72, -88),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"barbarian": {
		"sprite_pos": Vector2(-8, 0),
		"label_pos": Vector2(-64, -108),
		"healthbar_pos": Vector2(-64, -88),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"necromancer": {
		"sprite_pos": Vector2(-8, 0),
		"label_pos": Vector2(-72, -108),
		"healthbar_pos": Vector2(-72, -88),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"dwarf": {
		"sprite_pos": Vector2(-8, 0),
		"label_pos": Vector2(-64, -88),
		"healthbar_pos": Vector2(-64, -68),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"archer": {
		"sprite_pos": Vector2(-8, 0),
		"label_pos": Vector2(-54, -88),
		"healthbar_pos": Vector2(-54, -68),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"wizard": {
		"sprite_pos": Vector2(-8, 0),
		"label_pos": Vector2(-72, -108),
		"healthbar_pos": Vector2(-72, -88),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"huntsman": {
		"sprite_pos": Vector2(-8, 0),
		"label_pos": Vector2(-64, -96),
		"healthbar_pos": Vector2(-64, -76),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"rogue": {
		"sprite_pos": Vector2(-8, 0),
		"label_pos": Vector2(-64, -96),
		"healthbar_pos": Vector2(-64, -76),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"landon": {
		"sprite_pos": Vector2(-8, 0),
		"label_pos": Vector2(-72, -96),
		"healthbar_pos": Vector2(-72, -76),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"cleric": {
		"sprite_pos": Vector2(-8, 0),
		"label_pos": Vector2(-64, -108),
		"healthbar_pos": Vector2(-64, -88),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"druid": {
		"sprite_pos": Vector2(-8, 0),
		"label_pos": Vector2(-64, -96),
		"healthbar_pos": Vector2(-64, -76),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"alchemist": {
		"sprite_pos": Vector2(-8, 0),
		"label_pos": Vector2(-64, -96),
		"healthbar_pos": Vector2(-64, -76),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"skeleton_summon": {
		"sprite_pos": Vector2(-8, 0),
		"label_pos": Vector2(-88, -96),
		"healthbar_pos": Vector2(-64, -76),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"dog_summon": {
		"sprite_pos": Vector2(-8, 0),
		"label_pos": Vector2(-64, -64),
		"healthbar_pos": Vector2(-64, -44),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"zombie": {
		"sprite_pos": Vector2(-8, 0),
		"label_pos": Vector2(-32, -116),
		"healthbar_pos": Vector2(-32, -96),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"skeleton": {
		"sprite_pos": Vector2(-8, 0),
		"label_pos": Vector2(-48, -116),
		"healthbar_pos": Vector2(-48, -96),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"raider": {
		"sprite_pos": Vector2(-8, 0),
		"label_pos": Vector2(-48, -116),
		"healthbar_pos": Vector2(-48, -96),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"mega_knight": {
		"sprite_pos": Vector2(0, -64),
		"label_pos": Vector2(-48, -96),
		"healthbar_pos": Vector2(-48, -76),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"goblin": {
		"sprite_pos": Vector2(-32, 0),
		"label_pos": Vector2(-48, -96),
		"healthbar_pos": Vector2(-48, -76),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"orc": {
		"sprite_pos": Vector2(0, -16),
		"label_pos": Vector2(-48, -108),
		"healthbar_pos": Vector2(-48, -88),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"troll": {
		"sprite_pos": Vector2(0, -16),
		"label_pos": Vector2(-64, -108),
		"healthbar_pos": Vector2(-64, -88),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"bog_beast": {
		"sprite_pos": Vector2(32, -32),
		"label_pos": Vector2(-48, -108),
		"healthbar_pos": Vector2(-48, -88),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"cobra": {
		"sprite_pos": Vector2(64, 0),
		"label_pos": Vector2(-112, -96),
		"healthbar_pos": Vector2(-112, -76),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"scarab_beetle": {
		"sprite_pos": Vector2(0, 0),
		"label_pos": Vector2(-64, -88),
		"healthbar_pos": Vector2(-64, -68),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"pharaoh": {
		"sprite_pos": Vector2(0, 0),
		"label_pos": Vector2(-64, -118),
		"healthbar_pos": Vector2(-64, -98),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"mummy": {
		"sprite_pos": Vector2(0, 0),
		"label_pos": Vector2(-64, -118),
		"healthbar_pos": Vector2(-64, -98),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"anubis_acolyte": {
		"sprite_pos": Vector2(48, -88),
		"label_pos": Vector2(-64, -108),
		"healthbar_pos": Vector2(-64, -84),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"cultist": {
		"sprite_pos": Vector2(0, 0),
		"label_pos": Vector2(-64, -118),
		"healthbar_pos": Vector2(-64, -98),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"evil_librarian": {
		"sprite_pos": Vector2(0, 0),
		"label_pos": Vector2(-64, -108),
		"healthbar_pos": Vector2(-64, -88),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"golem": {
		"sprite_pos": Vector2(0, 0),
		"label_pos": Vector2(-64, -118),
		"healthbar_pos": Vector2(-64, -98),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"cursed_book": {
		"sprite_pos": Vector2(0, 0),
		"label_pos": Vector2(-64, -108),
		"healthbar_pos": Vector2(-64, -88),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"dark_wizard": {
		"sprite_pos": Vector2(32, -72),
		"label_pos": Vector2(-64, -108),
		"healthbar_pos": Vector2(-64, -84),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"sabertooth_tiger": {
		"sprite_pos": Vector2(-8, 0),
		"label_pos": Vector2(-64, -64),
		"healthbar_pos": Vector2(-64, -44),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"mammoth": {
		"sprite_pos": Vector2(-16, -32),
		"label_pos": Vector2(-64, -96),
		"healthbar_pos": Vector2(-64, -72),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"frost_troll": {
		"sprite_pos": Vector2(0, -32),
		"label_pos": Vector2(-64, -118),
		"healthbar_pos": Vector2(-64, -96),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"yeti": {
		"sprite_pos": Vector2(32, -88),
		"label_pos": Vector2(-64, -108),
		"healthbar_pos": Vector2(-64, -84),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"fire_imp": {
		"sprite_pos": Vector2(32, 0),
		"label_pos": Vector2(-72, -80),
		"healthbar_pos": Vector2(-72, -60),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"flying_demon": {
		"sprite_pos": Vector2(32, 0),
		"label_pos": Vector2(-64, -128),
		"healthbar_pos": Vector2(-64, -108),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"lava_frog": {
		"sprite_pos": Vector2(32, 0),
		"label_pos": Vector2(-72, -88),
		"healthbar_pos": Vector2(-72, -68),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"fire_serpent": {
		"sprite_pos": Vector2(32, 0),
		"label_pos": Vector2(-112, -96),
		"healthbar_pos": Vector2(-112, -76),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"hellhound": {
		"sprite_pos": Vector2(32, -64),
		"label_pos": Vector2(-64, -64),
		"healthbar_pos": Vector2(-64, -44),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"kobold": {
		"sprite_pos": Vector2(0, 0),
		"label_pos": Vector2(-64, -108),
		"healthbar_pos": Vector2(-64, -88),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"drake_air": {
		"sprite_pos": Vector2(32, 0),
		"label_pos": Vector2(-112, -88),
		"healthbar_pos": Vector2(-112, -68),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"drake_earth": {
		"sprite_pos": Vector2(32, 0),
		"label_pos": Vector2(-112, -88),
		"healthbar_pos": Vector2(-112, -68),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"drake_water": {
		"sprite_pos": Vector2(32, 0),
		"label_pos": Vector2(-112, -88),
		"healthbar_pos": Vector2(-112, -68),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"drake_fire": {
		"sprite_pos": Vector2(32, 0),
		"label_pos": Vector2(-112, -88),
		"healthbar_pos": Vector2(-112, -68),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"wyvern": {
		"sprite_pos": Vector2(32, 0),
		"label_pos": Vector2(-112, -96),
		"healthbar_pos": Vector2(-112, -76),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	},
	"dragon": {
		"sprite_pos": Vector2(48, -72),
		"label_pos": Vector2(-64, -64),
		"healthbar_pos": Vector2(-64, -44),
		"effect_origin": [Vector2(0, 0), Vector2(0, 0), Vector2(0, 0), Vector2(0, 0)]
	}
}

const SPRITE_PATH = "res://Assets/Sprites/Characters/"
const DEFAULT_SPRITE = "skeleton_Larger.png"

# basic Stats [health, attack, defense]
var stats: Array[float] = [0.0, 0.0, 0.0]
var max_health: float = 0.0
var level: int = 1

var modifiers: Array[Dictionary] = []
var skip_turn = false #for freeze and petrified modifiers

var slot: int = 0
var total_slots: int = 6
var update_position = false
var state = "idle"
var special_effect_dim = 32
var anim_position = position

var type: String = ""
var attribute: String = ""
var cards: Dictionary = {}
var enemy_card_dict: Dictionary

var unlocked_cards: Array = []
var card_limit: int = 5

var is_boss: bool = false
var is_dead: bool = false
var is_summon: bool = false
var is_mirage: bool = false
var mirage_owner: Node = null

signal died(character: Node)
signal character_clicked(character: Node)

func _ready() -> void:
	load_character_sprite()
	position_character_sprite()
	
	$Sprite2D.get_occluder_from_sprite()
	
	var new_rect = RectangleShape2D.new()
	new_rect.size = $Sprite2D.texture.get_size() * $Sprite2D.scale
	$Area2D/CollisionShape2D.shape = new_rect
	
	inspect_area.input_pickable = true
	inspect_area.input_event.connect(_on_inspect_area_input_event)
	
	if (is_mirage):
		stats = [1, 0, 0]
		modulate.a = 0.75
	
	healthbar.init_health(stats[0])
	update_position = true
	state = "idle"
	anim_position = position+(position-SPRITE.position)+Vector2(96, 32)
	TITLE.text = type.replace("_", " ").capitalize()
	print(type, " | ", slot)
	
func load_character_sprite() -> void:
	var sprite_type: String = type.to_lower()
	if sprite_type == "mirage": sprite_type = "sabertooth_tiger"
	var sprite_path: String = SPRITE_PATH + sprite_type + "_Character_Sheet.png"
	
	if ResourceLoader.exists(sprite_path):
		$Sprite2D.texture = load(sprite_path) as Texture2D
		$Outline.texture = load(sprite_path) as Texture2D
	else:
		var fallback_path: String = SPRITE_PATH + DEFAULT_SPRITE
		$Sprite2D.texture = load(fallback_path) as Texture2D
		$Outline.texture = load(fallback_path) as Texture2D
		push_warning("Missing sprite for ", type, ". Using default sprite.")
	
	if (is_in_group("Enemy")):
		if (is_in_group("Party")):
			$Sprite2D.flip_h = false
			$Outline.flip_h = false
		else:
			$Sprite2D.flip_h = true
			$Outline.flip_h = true
	else:
		$Sprite2D.flip_h = false
		$Outline.flip_h = false
		
func position_character_sprite() -> void:
	var profile: Dictionary = CHARACTER_PROFILES.get(type, {})
	
	SPRITE.position = profile.get("sprite_pos", Vector2.ZERO)
	
	OUTLINE.position = SPRITE.position
	
	TITLE.position = SPRITE.position + profile.get("label_pos", Vector2(0, -96))
	
	healthbar.position = SPRITE.position + profile.get("healthbar_pos", Vector2(0, -72))
	
func set_outline(color: Color) -> void:
	var material = $Outline.material as ShaderMaterial
	
	material.set_shader_parameter("outline_color", color)
	material.set_shader_parameter("outline_width", 1)

func get_unlocked_cards(_unlocked_cards: Array) -> Array:
	return _unlocked_cards

func has_unlocked_card(card_key: String) -> bool:
	return card_key in unlocked_cards

func unlock_card(card_key: String) -> bool:
	if !card_controller.card_def.has(card_key):
		push_error("Cannot Unlock Unknown Card: "+card_key)
		return false
		
	if has_unlocked_card(card_key):
		return false
		
	unlocked_cards.append(card_key)
	print(type, " unlocked ", card_key)
	
	return true

func equip_card(slot_index: int, card_key: String) -> bool:
	if !has_unlocked_card(card_key):
		return false

	cards["card_"+str(slot_index)] = card_key
	return true

func remove_card(card_key: String) -> void:
	if card_key == "basic_attack":
		return
	
	var card_to_remove = cards.find_key(card_key)
	if card_to_remove == null:
		return
	cards.erase(card_to_remove)
	
	for i in cards.values():
		if i == card_key:
			unlocked_cards.erase(i)

func can_use_card(card_key: String) -> bool:
	if !has_unlocked_card(card_key):
		return false
		
	for card in cards.values():
		if card == card_key:
			return true
		
	return false

func _on_inspect_area_input_event(_viewport: Viewport, event: InputEvent, _shape_index: int):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			character_clicked.emit(self)
			
	if event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_RIGHT && event.pressed:
			if (self != COMBAT.active_character):
				return
			add_card_to_character("knights_defense")

func get_available_cards() -> int:
	var card_counter: int = 0
	
	for card_key in cards:
		if (cards[card_key] != null):
			card_counter += 1;
	return card_counter

func debug_messages() -> void:
	print("Class: "+str(type))
	print("Health: "+str(stats[0]))
	print("Attack: "+str(stats[1]))
	print("Defense: "+str(stats[2]))
	print("Slot: "+str(slot)+"\n")

#Add a modifier
func add_modifier(id: StringName, trigger: StringName, value: float = 0.0, remaining_uses: int = 1, duration: int = 0, source: Node = null, additional_conditions: Dictionary = {}) -> bool:
	var new_modifier: Dictionary = {
		"id": id,
		"trigger": trigger,
		"value": value,
		"remaining_uses": remaining_uses,
		"duration": duration,
		"source": source,
		"additional_conditions": additional_conditions,
		"fresh": true
	}
	
	for mod in modifiers:
		#checks if the id of the modifier is already active in the character
		if mod.get("id") == new_modifier.get("id"):
			match new_modifier.get("id"):
				#Outgoing Attack Modifiers
				&"damage_multiplier":
					if new_modifier.get("value") > mod.get("value"):
						modifiers.erase(mod)
						modifiers.append(new_modifier)
						return true
					else:
						mod["value"] += (new_modifier.get("value")-1)
						mod["remaining_uses"] += 1
						mod["duration"] += 1
						mod["fresh"] = true
						return true
				&"drunken_rage":
					return false
				&"taunt":
					mod["remaining_uses"] += 1
					mod["duration"] += 1
					mod["fresh"] = true
					return true
				&"weakness":
					if new_modifier.get("value") < mod.get("value"):
						modifiers.erase(mod)
						modifiers.append(new_modifier)
						return true
					else:
						mod["value"] = maxf(0.5, mod["value"]-0.1)
						mod["remaining_uses"] += 1
						mod["duration"] += 1
						mod["fresh"] = true
						return true
				&"draconic_trap":
					mod["remaining_uses"] += 1
					mod["duration"] += 1
					mod["fresh"] = true
					return true
				
				#Incoming Attack Modifiers
				&"vulnerable":
					if new_modifier.get("value") > mod.get("value"):
						modifiers.erase(mod)
						modifiers.append(new_modifier)
						return true
					else:
						mod["value"] += (new_modifier.get("value")-1)
						mod["remaining_uses"] += 1
						mod["duration"] += 1
						mod["fresh"] = true
						return true
				&"underworld_curse":
					return false
				&"defense_bonus":
					if new_modifier.get("value") > mod.get("value"):
						modifiers.erase(mod)
						modifiers.append(new_modifier)
						return true
					else:
						mod["value"] = minf(mod["value"]+0.1, 0.8)
						mod["remaining_uses"] += 1
						mod["duration"] += 1
						mod["fresh"] = true
						return true
				&"block_next":
					if mod["fresh"] == false:
						mod["fresh"] = true
						return true
					return false
				&"parry_next":
					if mod["fresh"] == false:
						mod["fresh"] = true
						return true
					return false

				#Turn Start Modifiers
				&"explosive":
					mod["value"] = minf(mod["value"]+new_modifier["value"], 75.0)
					
					return true
				&"freeze_next":
					mod["remaining_uses"] += 1
					mod["duration"] += 1
					mod["fresh"] = true
					return true
				&"confuse_next":
					mod["remaining_uses"] += 1
					mod["duration"] += 1
					mod["fresh"] = true
					return true
				&"petrify_next":
					mod["remaining_uses"] += 1
					mod["duration"] += 1
					mod["fresh"] = true
					return true
				&"slowness":
					mod["remaining_uses"] += 1
					mod["duration"] += 1
					mod["fresh"] = true
					return true
				&"poison_next":
					mod["value"] = minf(mod["value"]+new_modifier["value"], 25.0)
					mod["remaining_uses"] += 1
					mod["duration"] += 1
					mod["fresh"] = true
					return true
				&"mirage_guard":
					return false
				&"huntersmark":
					return false
	
	modifiers.append(new_modifier)
	print_rich("[color=orange]Added Modifier: ", id, " to ", type)
	return true

#Remove or decrease a modifier after activation
func consume_modifier(index: int) -> void:
	if index < 0 or index >= modifiers.size():
		return
	
	var id = modifiers[index].get("id")
	
	var remaining: int = int(
		modifiers[index].get("remaining_uses", -1)
	)
	
	if remaining < 0:
		return
	
	remaining -= 1
	
	if remaining <= 0:
		if (id == "drunken_rage"):
			add_modifier(&"petrify_next", &"start_of_turn", 1.0, 1, 1, self)
		modifiers.remove_at(index)
	else:
		modifiers[index]["remaining_uses"] = remaining

func remove_modifier(id: StringName) -> void:
	for i in range(modifiers.size() -1, -1, -1):
		if (modifiers[i].get("id") == id):
			modifiers.remove_at(i)

func process_modifier_duration() -> void:
	for i in range(modifiers.size() -1, -1, -1):
		
		#new modifiers do not lose duration immediately
		if modifiers[i].get("fresh", false):
			modifiers[i]["fresh"] = false
			continue
		
		var duration: int = int(modifiers[i].get("duration", 0))
		
		if duration < 0:
			continue
			
		if duration > 0:
			duration -= 1
			
			if duration <= 0:
				modifiers.remove_at(i)
			else:
				modifiers[i]["duration"] = duration

func process_enrage_damage(damage: float, target: Node, entity_list: Array) -> void:
	await get_tree().create_timer(0.25).timeout
	if (!is_instance_valid(target)):
		return
	var _damage_dealt: float = modifier_system.deal_damage(self, target, damage, entity_list)
	if (!is_instance_valid(target) || target.is_queued_for_deletion()):
		return
	target.take_damage(_damage_dealt, false)
	if is_instance_valid(COMBAT) and COMBAT.is_inside_tree():
		if is_instance_valid(CAMERA) and CAMERA.is_inside_tree():
			CAMERA.shake(10.0, 25.0)

		COMBAT.hitstop(0.07)
	SFX[0].play()

func process_explosive_effect(damage: float, target: Node, character_list: Array) -> void:
	await get_tree().create_timer(0.25).timeout
	modifier_system.deal_damage(self, target, damage, character_list)
	if (!is_instance_valid(target)):
		return
	target.take_damage(damage, false)
	if is_instance_valid(COMBAT) and COMBAT.is_inside_tree():
		if is_instance_valid(CAMERA) and CAMERA.is_inside_tree():
			CAMERA.shake(10.0, 25.0)

		COMBAT.hitstop(0.07)
	SFX[1].play()

func take_damage(damage: float, critical_value: bool = false) -> void:
	$HitFlashAnim.play("hitflash")
	DamageNumbers.display_value(float(damage), damage_numbers.global_position, float(critical_value))

func get_inspection_data() -> Dictionary:
	var lines: Array[String] = []
	
	lines.append("Health: %s / %s" % [stats[0], max_health])
	lines.append("Attack: %s" % stats[1])
	lines.append("Defense: %s" % stats[2])
	
	return {
		"type": "character",
		"title": type,
		"lines": lines,
		"modifiers": modifiers
	}

func heal(amount: float) -> float:
	var _owner: Node = self
	
	for curse in modifiers:
		
		if (curse.get("id") == &"underworld_curse"):
			var source = curse.get("source", null)
			
			if (!is_instance_valid(source)) || source.is_dead:
				push_error("Underworld Curse has an invalid source!")
				continue
			
			_owner = source
			break
		
	if _owner.is_dead:
		return 0
	
	var old_health: float = _owner.stats[0]
	_owner.stats[0] = snapped(minf(_owner.max_health, _owner.stats[0] + amount), 0.1)
	
	var actual_health: float = snapped((_owner.stats[0] - old_health), 0.1)
	_owner.healthbar.set_health(_owner.stats[0])
	
	return actual_health

func check_death() -> void:
	if (stats[0] <= 0) && (!is_dead):
		is_dead = true
		died.emit(self)
		queue_free()

func add_card_to_character(new_card: String):
	var current_hand_size: int = 0
	for i in cards:
		current_hand_size += 1
	
	if (current_hand_size+1 > card_limit):
		push_warning("Cannot hold any more cards (MAX: 5)")
		return
	
	unlock_card(new_card)
	if equip_card(current_hand_size+1, new_card):
		card_controller.add_card_to_hand(new_card)

func _process(_delta) -> void:
	if is_mirage == true:
		self.modulate = Color(1, 1, 1, 0.25)
	
	if update_position == true:
		match state:
			"idle":
				if (self.is_in_group("Party")):
					position = lerp(position, IDLE_POSITION_PARTY[slot-1], 0.1)
					if position == IDLE_POSITION_PARTY[slot-1]:
						update_position = false
				elif (self.is_in_group("Enemy")):
					position = lerp(position, IDLE_POSITION_ENEMY[slot-1], 0.1)
					if position == IDLE_POSITION_ENEMY[slot-1]:
						update_position = false
			"active":
				if (self.is_in_group("Party")):
					position = lerp(position, ACTIVE_POSITION_PARTY[slot-1], 0.1)
					if position == ACTIVE_POSITION_PARTY[slot-1]:
						update_position = false
				elif (self.is_in_group("Enemy")):
					position = lerp(position, ACTIVE_POSITION_ENEMY[slot-1], 0.1)
					if position == ACTIVE_POSITION_ENEMY[slot-1]:
						update_position = false
