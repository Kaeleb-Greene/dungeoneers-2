extends Sprite2D

@export var stretch_amount: float = 0.2
@export var duration: float = 0.8

func _ready() -> void:
	#Anchor the pivot point to the bottom center of the sprite
	if texture:
		# Note: If using a sprite sheet, use get_rect().size.y instead of texture.get_height()
		var half_height: float = get_rect().size.y / 2.0
		centered = true
		offset.y = -half_height
		position.y += half_height # Keep the sprite visually in the same spot on screen

	#Run the upward stretch loop
	var base_scale: Vector2 = scale
	var tween: Tween = create_tween().set_loops()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	tween.tween_property(self, "scale:y", base_scale.y + stretch_amount, duration)
	tween.tween_property(self, "scale:y", base_scale.y, duration)
