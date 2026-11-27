extends Camera2D

var shake_strength: float = 0.0
var shake_decay: float = 10.0

var original_offset: Vector2

func _ready() -> void:
	original_offset = offset

func _process(delta: float) -> void:
	if shake_strength > 5.0:
		offset = original_offset + Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength)
		)
		
		shake_strength = move_toward(shake_strength, 0.0, shake_decay * delta)
	else:
		shake_strength = 0.0
		offset = original_offset

func shake(intensity: float, decay: float = 10.0) -> void:
	shake_strength = maxf(shake_strength, intensity)
	shake_decay = decay
