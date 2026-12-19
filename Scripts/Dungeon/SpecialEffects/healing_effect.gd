extends Node2D

@onready var anim = $AnimationPlayer

var effect_size: String = "small"

func initialize(size: String) -> void:
	effect_size = size

func _ready() -> void:
	match effect_size:
		"small":
			anim.play("healing_32px")
		"medium":
			anim.play("healing_64px")
		"large":
			anim.play("healing_128px")

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	queue_free()
