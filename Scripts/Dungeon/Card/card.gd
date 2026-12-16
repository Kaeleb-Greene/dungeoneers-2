extends Node2D

@onready var title: RichTextLabel = $Title

signal hovered(card: Node)
signal hovered_off(card: Node)
signal clicked(card: Node)

var card_key: String = ""

func _ready() -> void:
	z_index = 3

func set_title_text(new_text: String, color: Color) -> void:
	if !is_instance_valid(title):
		return
	if (title.is_queued_for_deletion()):
		return
	title.text = new_text
	title.modulate = color

func set_card_sprite(type: String) -> void:
	var new_sprite: String = "res://Assets/Sprites/Dungeon/Cards/card_Attack.png"
	
	match type:
		"attack":
			new_sprite = "res://Assets/Sprites/Dungeon/Cards/card_Attack.png"
		"heal":
			new_sprite = "res://Assets/Sprites/Dungeon/Cards/card_Heal.png"
		"buff":
			new_sprite = "res://Assets/Sprites/Dungeon/Cards/card_Buff.png"
		"curse":
			new_sprite = "res://Assets/Sprites/Dungeon/Cards/card_Debuff.png"
		"special":
			new_sprite = "res://Assets/Sprites/Dungeon/Cards/card_Special.png"
		_:
			new_sprite = "res://Assets/Sprites/Dungeon/Cards/card_Attack.png"
	
	$Sprite2D.texture = load(new_sprite)

func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_index: int) -> void:
	if event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT && event.pressed:
		clicked.emit(self)

func _on_area_2d_mouse_entered() -> void:
	emit_signal("hovered", self)

func _on_area_2d_mouse_exited() -> void:
	emit_signal("hovered_off", self)
