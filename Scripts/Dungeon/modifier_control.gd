extends RefCounted

#Modifier Types: [id, trigger, value, behavior]

### |ID|                       |TRIGGER|      |VALUE|        |BEHAVIOR|

#damage_multiplier			outgoing_damage		1.5		Increase outgoing damage by 50%
#damage_taken_multiplier	incoming_damage		1.5		Increase incoming damage by 50%
#defense_bonus				incoming_damage		0.25	Increase defense by 25 percentage points
#block_next					incoming_damage		0		Negate the next incoming attack
#parry_next					incoming_damage		0		Attempt to reflect the next attack
#weakness					outgoing_damage		0.8		Reduce outgoing damage by 20%
#vulnerable					incoming_damage		1.5		Increase incoming damage by 50%

#Centralize Damage and Modifier Processing

func process_owner_start_of_turn_trigger(owner: Node, party_list: Array[Node], enemy_list: Array[Node]):
	if !is_instance_valid(owner):
		return
		
	if owner.is_queued_for_deletion() || owner.is_dead:
		return
		
	for character in party_list + enemy_list:
		if !is_instance_valid(character):
			continue
			
		if character.is_queued_for_deletion() || character.is_dead:
			continue
			
		for i in range(character.modifiers.size() -1, -1, -1):
			var modifier: Dictionary = character.modifiers[i]
			
			if modifier.get("source") != owner:
				continue
			
			if modifier.get("trigger") != &"start_of_owner_turn":
				continue
			
			match modifier.get("id"):
				&"explosive":
					#Save the values before consuming
					var trap_damage: float = float(modifier.get("value", 0.0))
				
					character.process_explosive_effect(trap_damage, character, party_list+enemy_list)
					
					#Consume the trap
					character.consume_modifier(i)
					
			if character.is_dead:
				break

func process_start_of_turn_trigger(character: Node, _trigger: StringName, all_characters: Array[Node]) -> void:
	if !is_instance_valid(character):
		return
		
	if character.is_queued_for_deletion() || character.is_dead:
		return 
	
	for i in range(character.modifiers.size() -1, -1, -1):
		var modifier: Dictionary = character.modifiers[i]
		
		match modifier.get("id"):
			&"freeze_next":
				character.skip_turn = true
				character.consume_modifier(i)

			&"petrify_next":
				character.skip_turn = true
				character.consume_modifier(i)

			&"confuse_next":
				character.skip_turn = true
				character.consume_modifier(i)

			&"slowness":
				var random = randi_range(0, 100)
				
				if random < (modifier.get("value", 0) * 100):
					character.skip_turn = true
				character.consume_modifier(i)
				
			
			&"poison_next":
				#Save the values before consuming
				var poison_damage: float = float(modifier.get("value", 0.0))
				
				#Consume the trap
				character.consume_modifier(i)
				
				var _damage: float = deal_damage(null, character, poison_damage, all_characters, "poison")
				
			&"burn_next":
				#Save the values before consuming
				var poison_damage: float = float(modifier.get("value", 0.0))
				
				#Consume the trap
				character.consume_modifier(i)
				
				var _damage: float = deal_damage(null, character, poison_damage, all_characters, "burn")
				
		if character.is_dead:
			break

func get_mirage_target(original_target: Node, all_characters: Array[Node]) -> Node:
	if (!is_instance_valid(original_target)):
		return original_target
		
	var has_mirage_guard: bool = false
	
	for mod in original_target.modifiers:
		if mod.get("id") == &"mirage_guard":
			has_mirage_guard = true
			break
	
	if !has_mirage_guard:
		return original_target
		
	for possible_mirage in all_characters:
		if (!is_instance_valid(possible_mirage)):
			continue
			
		if possible_mirage.is_queued_for_deletion() || possible_mirage.is_dead || !possible_mirage.is_mirage:
			continue
		
		if possible_mirage.mirage_owner != original_target:
			continue
			
		return possible_mirage
	return original_target
			
func deal_damage(attacker: Node, target: Node, base_damage: float, all_characters: Array[Node], damage_type: String = "") -> float:
	if !is_instance_valid(target):
		return 0.0
		
	if target.is_queued_for_deletion():
		return 0.0
	 
	if is_instance_valid(attacker) && attacker.is_queued_for_deletion():
		for i in target.modifiers:
			if (!&"bloodied" in i.get("id")):
				return 0.0
		
	var damage: float = base_damage
	var defense: float = clampf(target.stats[2], 0.0, 1.0) #range of 0.0 to 1.0
	var vulnerable: float = 1.0 #works like damage multipliers Nx damage
	var weakness: float = 1.0 #range of 0.0 to 1.0 (0.0 being no damage would be applied)
	
	# ================================================================= #
	# 						 ATTACK MODIFIERS
	# ================================================================= #
	if (is_instance_valid(attacker)):
		for i in range(attacker.modifiers.size() -1, -1, -1):
			
			var modifier: Dictionary = attacker.modifiers[i]
			
			if modifier.get("trigger") != &"outgoing_damage":
				continue
				
			match modifier.get("id"):
				&"damage_multiplier":
					damage *= float(modifier.get("value", 1.0))
					attacker.consume_modifier(i)
					
				&"drunken_rage":
					damage *= float(modifier.get("value", 1.0))
					attacker.consume_modifier(i)
				
				&"taunt":
					target = modifier.get("source", target)
					attacker.consume_modifier(i)
					
				&"weakness":
					weakness *= modifier.get("value", 1.0)
					attacker.consume_modifier(i)
				
				&"draconic_trap":
					var drake_types: Array[String] = [
						"drake_air",
						"drake_water",
						"drake_earth",
						"drake_fire",
						"wyvern",
						"dragon"
					]
					
					attacker.consume_modifier(i)
					if target.type in drake_types:
						var reflected_damage: float = (
							attacker.stats[1] * (modifier.get("value", 1.0))
						)
						
						attacker.stats[0] = snapped(maxf(0.0, attacker.stats[0] - reflected_damage), 0.1)
						attacker.healthbar.set_health(snapped(attacker.stats[0], 0.1))
						attacker.take_damage(reflected_damage)
						attacker.check_death()
						
						return 0.0
						
		# ================================================================= #
		# 						MIRAGE REDIRECTION
		# ================================================================= #
		
		if is_instance_valid(attacker) && attacker.is_in_group("Party"):
			target = get_mirage_target(target, all_characters)
		if !is_instance_valid(target):
			return 0.0
			
		if target.is_queued_for_deletion() || target.is_dead:
			return 0.0
		
		# ================================================================= #
		# 					TARGET REACTIVE MODIFIERS
		# ================================================================= #
		
		for i in range(target.modifiers.size() -1, -1, -1):
			var modifier: Dictionary = target.modifiers[i]
			
			if modifier.get("trigger") != &"incoming_damage":
				continue
				
			match modifier.get("id"):
				#Defense Type
				&"block_next":
					target.consume_modifier(i)
					return 0.0
				
				#Damage Reversal
				&"parry_next":
					target.consume_modifier(i)
					
					if (target.stats[1] > attacker.stats[1]):
						
						var reflected_damage: float = (
							target.stats[1] * (modifier.get("value", 1.0))
						)
						
						attacker.stats[0] = snapped(maxf(0.0, attacker.stats[0] - reflected_damage), 0.1)
						attacker.healthbar.set_health(snapped(attacker.stats[0], 0.1))
						attacker.check_death()
						
						return 0.0
					else:
						print_rich("[color=red]Parry Failed: Attack too low!")
						
					
		# ================================================================= #
		# 					  TARGET DEFENSE MODIFIERS
		# ================================================================= #
		
		for i in range(target.modifiers.size() -1, -1, -1):
			var modifier: Dictionary = target.modifiers[i]
			
			if modifier.get("trigger") != &"incoming_damage":
				continue
			
			match modifier.get("id"):
				&"defense_bonus":
					defense += snapped(float(modifier.get("value", 0.0)), 0.1)
					target.consume_modifier(i)
				
				&"vulnerable":
					vulnerable *= snapped(float(modifier.get("value", 1.0)), 0.1)
					target.consume_modifier(i)
				
				&"huntersmark":
					if attacker.type == "dog_summon":
						vulnerable *= snapped(float(modifier.get("value", 1.0)), 0.1)
						
		# ================================================================= #
		# 					 FINAL DAMAGE CALCULATION
		# ================================================================= #
		
	damage *= vulnerable
	damage *= weakness
	
	defense = clampf(defense, 0.0, 1.0)
	damage *= (1.0 - defense)
	
	damage = maxf(0.0, damage)
	
	#Calculate actual health lost
	var actual_damage: float = snapped(minf(damage, maxf(0.0, target.stats[0])), 0.1)
	
	var damage_calc = snapped(maxf(0.0, target.stats[0]-actual_damage), 0.1)
	target.stats[0] = damage_calc
	target.take_damage(actual_damage, damage_type)
	target.healthbar.set_health(damage_calc)
	target.check_death()
	
	return actual_damage
	
