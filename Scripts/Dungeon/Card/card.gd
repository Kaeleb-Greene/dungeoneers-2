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

func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_index: int) -> void:
	if event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT && event.pressed:
		clicked.emit(self)

func _on_area_2d_mouse_entered() -> void:
	emit_signal("hovered", self)

func _on_area_2d_mouse_exited() -> void:
	emit_signal("hovered_off", self)
