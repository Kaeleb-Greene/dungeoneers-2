extends Sprite2D

@onready var light_occluder: LightOccluder2D = get_node("../LightOccluder2D")

func get_occluder_from_sprite() -> void:
	if not texture:
		return
	
	var image: Image = texture.get_image()
	if image == null:
		return
	
	var bitmap = BitMap.new()
	bitmap.create_from_image_alpha(image)
	
	var rect = Rect2(Vector2.ZERO, bitmap.get_size())
	var polygons: Array[PackedVector2Array] = bitmap.opaque_to_polygons(rect, 0.1)
	
	if polygons.is_empty():
		return
		
	var occluder_poly = OccluderPolygon2D.new()
	var main_poly: PackedVector2Array = polygons[0]
	
	if centered:
		for i in range(main_poly.size()):
			var offset_vec: Vector2 = Vector2(bitmap.get_size()/2)
			main_poly[i] -= offset_vec
	
	occluder_poly.polygon = main_poly
	light_occluder.occluder = occluder_poly
	light_occluder.scale = scale
	light_occluder.position = position
	if flip_h:
		light_occluder.scale.x = -abs(scale.x)
	else:
		light_occluder.scale.x = abs(scale.x)
	light_occluder.scale.y = scale.y
		
		
		
		
		
