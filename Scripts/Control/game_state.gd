extends Node

var current_level: int = 1
var current_room_type: String = "crypt"
var available_room_types: Array[String] = ["crypt", "swamp", "cursed_tomb", "enchanted_library", "hellscape", "frozen_cavern"]
var selected_party: Array[String] = ["", "", ""]
var current_character_stats: Array = []

var unlocked_cards: Array = []
var new_stats: Array = []

var current_party: Array[Node] = []

func apply_new_cards(character: Node) -> void:
	for new_card in range(unlocked_cards.size() -1, -1, -1):
		if (unlocked_cards.is_empty()):
			return
		if (!is_instance_valid(character)):
			return
		#unlocked_cards: Array = [["heavenly_blow", "cleric"], ["swordsmanship", "knight"]
		if character.type == unlocked_cards[new_card][1]:
			character.add_card_to_character(unlocked_cards[new_card][0])
			unlocked_cards.remove_at(new_card)

func apply_new_stats(character: Node) -> void:
	for stats in range(new_stats.size() -1, -1, -1):
		#new_stats: Array = [[[10, 2, 0], "cleric"], [[30, 3, 0.5], "knight]]]
		if character.type == new_stats[stats][3]:
			character.stats[0] = new_stats[stats][0]
			character.stats[1] = new_stats[stats][1]
			character.stats[2] = new_stats[stats][2]
			character.max_health = character.stats[0]
			new_stats.erase(stats)
