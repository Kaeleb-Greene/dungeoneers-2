extends Node

var current_level: int = 5
var current_room_type: String = "crypt"
var available_room_types: Array[String] = ["crypt", "swamp", "cursed_tomb", "enchanted_library", "hellscape", "frozen_cavern", "dragons_den"]
<<<<<<< Updated upstream
var selected_party: Array[String] = ["", "", ""]
=======
var selected_party: Array[String] = ["cleric", "necromancer", "archer"]
>>>>>>> Stashed changes

var current_party: Array[Node] = []

func apply_changes(unlocked_cards: Array, new_stats: Array) -> void:
	for new_card in unlocked_cards.size():
		#unlocked_cards: Array = [["heavenly_blow", "cleric"], ["swordsmanship", "knight"]
		var current_character = get_character()
		if current_character.type == unlocked_cards[1]:
			current_character.add_card_to_character(unlocked_cards[0])
			continue
	
	for stats in new_stats.size():
		#new_stats: Array = [[[10, 2, 0], "cleric"], [[30, 3, 0.5], "knight]]]
		var current_character = get_character()
		if current_character.type == new_stats[1]:
			current_character.stats = new_stats[0]
			current_character.max_health = current_character.stats[0]

func get_character() -> Node:
	for i in get_children():
		if i.is_in_group("Party"):
			return i
	return null
