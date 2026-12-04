extends Node2D

@onready var character = get_parent()

var status: Array = []

func _ready() -> void:
	status = get_status_effects()
	
func get_status_effects() -> Array:
	var status_array: Array = []
	
	for mod in character.modifiers:
		var id = mod.get("id", "")
		if id == "":
			continue
		match id:
			&"weakness":
				status_array.append("weakness")
			&"vulnerable":
				status_array.append("vulnerable")
			&"poison_next":
				status_array.append("poison")
			&"explosive":
				status_array.append("explosive")
			&"freeze_next":
				status_array.append("frozen")
			&"petrify_next":
				status_array.append("petrified")
			&"confuse_next":
				status_array.append("confused")
			&"slowness":
				status_array.append("slowness")
			&"bloodied":
				status_array.append("bloodied")
			&"damage_multiplier":
				status_array.append("damage_increase")
			&"taunt":
				status_array.append("taunted")
			&"weakness":
				status_array.append("weakness")
			&"draconic_trap":
				status_array.append("draconic_trap")
			&"block_next":
				status_array.append("blocked")
			&"parry_next":
				status_array.append("parry")
			&"huntersmark":
				status_array.append("hunters_mark")
			&"defense_bonus":
				status_array.append("defense_bonus")
	return status_array
		
