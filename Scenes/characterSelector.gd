

extends Panel

@onready var char1 = $character1Button
@onready var char2 = $character2Button
@onready var char3 = $character3Button
var charFilled = false


func _on_archer_button_pressed() -> void:
	
	print("test")
	if(GameState.selected_party[0] != "" && charFilled == false):
		print("1st if statement")
		if(GameState.selected_party[1] != "" && charFilled == false):
			print("2nd if statement")
			if(GameState.selected_party[2] != "" && charFilled == false):
				print("3rd if statement")
				var charFilled = false
			else:
				GameState.selected_party[2] == "archer"
				charFilled = true
				print("archer in 3rd slot work")
				
		else:
			GameState.selected_party[1] == "archer"
			charFilled = true
			print("archer in 2nd slot work")
	else: 
			print("archer in 1st slot work")
			GameState.selected_party[0] == "archer"
			charFilled = true
			
		

		
			
				


func _on_barbarian_button_pressed() -> void:
	
	print(charFilled)
	print("HELLOOO")


func _on_druid_button_pressed() -> void:
	print(charFilled)
	print("HELLOOO")


func _on_dwarf_button_pressed() -> void:
	pass # Replace with function body.


func _on_necromancer_button_pressed() -> void:
	pass # Replace with function body.


func _on_rogue_button_pressed() -> void:
	pass # Replace with function body.


func _on_wizard_button_pressed() -> void:
	pass # Replace with function body.


func _on_character_1_button_pressed() -> void:
	print("HEELO") 
