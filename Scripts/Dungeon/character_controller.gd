extends CharacterBody2D

@onready var healthbar = $Healthbar
@onready var damage_numbers = $DamageNumbersOrigin
@onready var card_controller = get_node("../HUD")
@onready var COMBAT = get_parent()
@onready var inspect_area = $Area2D
@onready var SFX: Array = [get_node("../WeakStrike")]

var modifier_system = preload("res://Scripts/Dungeon/modifier_control.gd").new()

const IDLE_POSITION_PARTY = [Vector2(-480, -96), 
						Vector2(-352, 0), 
						Vector2(-480, 96),
						Vector2(-224, -96),
						Vector2(-96, 0), 
						Vector2(-224, 96)]
const IDLE_POSITION_ENEMY = [Vector2(480, -96), 
						Vector2(352, 0), 
						Vector2(480, 96),
						Vector2(224, -96), 
						Vector2(96, 0), 
						Vector2(224, 96)]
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
	update_position()
	#debug_messages()
	$Label.text = type

func load_character_sprite() -> void:
	var sprite_type: String = type.to_lower()
	if sprite_type == "mirage": sprite_type = "sabertooth_tiger"
	var sprite_path: String = SPRITE_PATH + sprite_type + "_Character_Sheet.png"
	
	if ResourceLoader.exists(sprite_path):
		$Sprite2D.texture = load(sprite_path) as Texture2D
	else:
		var fallback_path: String = SPRITE_PATH + DEFAULT_SPRITE
		$Sprite2D.texture = load(fallback_path) as Texture2D
		push_warning("Missing sprite for ", type, ". Using default sprite.")
	
	if (is_in_group("Enemy")):
		if (is_in_group("Party")):
			$Sprite2D.flip_h = false
		else:
			$Sprite2D.flip_h = true
	else:
		$Sprite2D.flip_h = false
		
func position_character_sprite() -> void:
	match type:
		"zombie":
			$Sprite2D.position += Vector2(-32, 0)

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

func update_position() -> void:
	if (self.is_in_group("Party")):
		position = IDLE_POSITION_PARTY[slot-1]
	elif (self.is_in_group("Enemy")):
		position = IDLE_POSITION_ENEMY[slot-1]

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
func add_modifier(id: StringName, trigger: StringName, value: float = 0.0, remaining_uses: int = 1, duration: int = 0, source: Node = null, additional_conditions: Dictionary = {}) -> void:
	var new_modifier: Dictionary = {
		"id": id,
		"trigger": trigger,
		"value": value,
		"remaining_uses": remaining_uses,
		"duration": duration,
		"source": source,
		"additional_conditions": additional_conditions
	}
	
	modifiers.append(new_modifier)
	print_rich("[color=orange]Added Modifier: ", id, " to ", type)

#Remove or decrease a modifier after activation
func consume_modifier(index: int) -> void:
	var id = modifiers[index].get("id")
	if index < 0 or index >= modifiers.size():
		return
		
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
		var duration: int = int(modifiers[i].get("duration", 0))
		
		if duration < 0:
			continue
			
		if duration > 0:
			duration -= 1
			
			if duration <= 0:
				modifiers.remove_at(i)
			else:
				modifiers[i]["duration"] = duration

func process_enrage_damage(damage: float, target: Node, entity_list: Array, CAMERA: Node):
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
	
func take_damage(damage: float, critical_value: bool = false) -> void:
	$HitFlashAnim.play("hitflash")
	DamageNumbers.display_value(float(damage), damage_numbers.global_position, float(critical_value))

func get_inspection_data() -> Dictionary:
	var lines: Array[String] = []
	
	lines.append("Health: %s / %s" % [stats[0], max_health])
	
	lines.append("Attack: %s" % stats[1])
	lines.append("Defense: %s" % stats[2])

	lines.append("Active Modifiers:")
	
	if (modifiers.is_empty()):
		lines.append("None")
	else:
		for modifier in modifiers:
			var modifier_name: String = str(modifier.get("id", "Unknown"))
			var uses: int = int(modifier.get("remaining_uses", -1))
			var duration: int = int(modifier.get("duration", 0))
			
			var modifier_text: String = modifier_name
			
			if uses == -1:
				modifier_text += " (Unlimited)"
			else:
				modifier_text += " (%s uses)" % uses
			
			if duration > 0:
				modifier_text += " (%s turns)" % duration
			elif duration == -1:
				modifier_text += "(Permanent)"
			
			lines.append(modifier_text)
	
	return {
		"type": "character",
		"title": type,
		"lines": lines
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
