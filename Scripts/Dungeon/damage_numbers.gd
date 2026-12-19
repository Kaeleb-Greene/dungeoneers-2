extends Node

const COLOR_LIGHT = Color("#FFF1C2")
const COLOR_HEAVY = Color("#FF8A4C")
const COLOR_CRITICAL = Color("#FF315A")
const COLOR_POISON = Color("#9BE34B")
const COLOR_BURN = Color("#FF5722")
const COLOR_HEAL = Color("#65F0A5")

func display_value(value: float, _position: Vector2, value_type: String = "light") -> void:
	var number = Label.new()
	number.global_position = _position
	number.text = str(value)
	number.z_index = 15
	number.label_settings = LabelSettings.new()
	var color = "#FFBF00"
	match value_type:
		"light":
			color = COLOR_LIGHT
		"heavy":
			color = COLOR_HEAVY
		"critical":
			color = COLOR_CRITICAL
		"poison":
			color = COLOR_POISON
		"burn":
			color = COLOR_BURN
		"heal":
			color = COLOR_HEAL
	if (value == 0):
		color = "#FFF8"
	
	number.label_settings.font = load("res://Assets/Fonts/PixeloidMono.ttf")
	number.label_settings.font_color = color
	number.label_settings.font_size = 32
	number.label_settings.outline_color = "#000"
	number.label_settings.outline_size = 5
	
	call_deferred("add_child", number)
	
	await number.resized
	number.pivot_offset = Vector2(number.size / 2)
	
	var tween = get_tree().create_tween()
	tween.set_parallel(true)
	tween.tween_property(
		number, "position:y", number.position.y - 24, 0.25
	).set_ease(Tween.EASE_IN)
	tween.tween_property(
		number, "position:y", number.position.y, 0.5
	).set_ease(Tween.EASE_OUT).set_delay(0.25)
	tween.tween_property(
		number, "scale", Vector2.ZERO, 0.25
	).set_ease(Tween.EASE_OUT).set_delay(0.5)
	
	await tween.finished
	number.queue_free()
