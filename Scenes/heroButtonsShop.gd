extends Panel


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$hero1.icon = load("res://Assets/Sprites/Characters/Wizard_Character_Sheet.png")
	$hero2.icon = load("res://Assets/Sprites/Characters/{GameState.selected_party[0]}_Character_Sheet.png")
	$hero3.icon = load("res://Assets/Sprites/Characters/{GameState.selected_party[0]}_Character_Sheet.png")
	print(GameState.selected_party[0])



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
