extends Node

var current_level: int = 1
var current_room_type: String = "crypt"
var available_basic_room_types: Array[String] = ["crypt", "swamp", "cursed_tomb"]
var available_advanced_room_types: Array[String] = ["enchanted_library", "frozen_cavern", "hellscape"]
var selected_party: Array[String] = ["", "", ""]
var current_character_stats: Array = []
var current_character_levels: Array[int] = [1, 1, 1]
var unlocked_cards: Array = [[], [], []]	#Character 1, 2, 3
var new_unlock_cards: Array = []
var new_stats: Array = []
var music_slider_value: float = 1.5
var sfx_slider_value: float = 1.5

var current_party: Array[Node] = []

func reset_stats() -> void:
	current_level = 1
	current_room_type = "crypt"
	selected_party = ["", "", ""]
	current_character_stats = []
	current_character_levels = [1, 1, 1]
	unlocked_cards = [[], [], []]	#Character 1, 2, 3
	new_unlock_cards = []
	new_stats  = []
	current_party = []



func apply_new_cards(character: Node, party_index: int) -> void:
	if (!is_instance_valid(character)):
		return
	
	if party_index < 0 || party_index >= unlocked_cards.size():
		push_error("Invalid Party Index: ", str(party_index))
		return
		
	for i in range(new_unlock_cards.size() -1, -1, -1):
		print(new_unlock_cards[i][1])
		if new_unlock_cards[i][1] == party_index:
		
			var card_key = new_unlock_cards[i][0]
			
			if !unlocked_cards[party_index].has(card_key):
				unlocked_cards[party_index].append(card_key)
			
			
			character.add_card_to_character(card_key)
			new_unlock_cards.remove_at(i)
