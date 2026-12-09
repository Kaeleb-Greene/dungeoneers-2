extends Node

var current_level: int = 1
var current_room_type: String = "hellscape"
var available_room_types: Array[String] = ["crypt", "swamp", "cursed_tomb", "enchanted_library", "hellscape", "frozen_cavern"]
var selected_party: Array[String] = ["", "", ""]
var current_character_stats: Array = []
var unlocked_cards: Array = [[], [], []]	#Character 1, 2, 3


var new_unlock_cards: Array = []
var new_stats: Array = []

var current_party: Array[Node] = []

func apply_new_cards(character: Node, party_index: int) -> void:
	if (!is_instance_valid(character)):
		return
	
	if party_index < 0 || party_index > unlocked_cards.size():
		push_error("Invalid Party Index: ", str(party_index))
		return
		
	for i in range(new_unlock_cards.size() -1, -1, -1):
		if new_unlock_cards[i][1] == party_index:
			var card_key = new_unlock_cards[i][0]
			
			if !unlocked_cards[party_index].has(card_key):
				unlocked_cards[party_index].append(card_key)
			
			
			character.add_card_to_character(card_key)
			new_unlock_cards.remove_at(i)

func apply_new_stats(character: Node, party_index: int) -> void:
	for i in range(new_stats.size() -1, -1, -1):
		if new_stats[i][3] == party_index:
			character.stats[0] = new_stats[i][0]
			character.stats[1] = new_stats[i][1]
			character.stats[2] = new_stats[i][2]
			character.max_health = character.stats[0]
			
			new_stats.remove_at(i)
