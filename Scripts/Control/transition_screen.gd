extends CanvasLayer

signal on_transition_finished

@onready var color_rect = $ColorRect
@onready var anim = $AnimationPlayer

func _ready() -> void:
	color_rect.visible = false

func fade_transition_visual() -> void:
	color_rect.visible = true
	anim.play("fade_to_black")

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "fade_to_black":
		on_transition_finished.emit()
		anim.play("fade_to_normal")
	elif anim_name == "fade_to_normal":
		color_rect.visible = false
