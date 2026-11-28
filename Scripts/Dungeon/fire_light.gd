extends PointLight2D

var target_energy: float = 1.0

func _ready() -> void:
	_set_new_target()
	
func _process(delta: float) -> void:
	energy = lerpf(energy, target_energy, delta * 5.0)
	
func _set_new_target() -> void:
	target_energy = randf_range(0.9, 1.4)
	await get_tree().create_timer(randf_range(0.1, 0.3)).timeout
	_set_new_target()
