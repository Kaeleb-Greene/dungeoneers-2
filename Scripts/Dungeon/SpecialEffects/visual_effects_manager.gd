extends Node2D

const EFFECT_LIBRARY = {
	"healing": preload("res://Scenes/SpecialEffects/healing_effect.tscn"),
	"explosive": preload("res://Scenes/SpecialEffects/explosive_effect.tscn"),
	"curse": preload("res://Scenes/SpecialEffects/curse_effect.tscn")
}

var effect_containers: Dictionary = {}

func get_effect_container(target: Node2D) -> Node2D:
	var parent: Node = target.get_parent()
	
	if !is_instance_valid(parent):
		return null
		
	if effect_containers.has(parent):
		var existing = effect_containers[parent]
		
		if is_instance_valid(existing):
			return existing
			
		effect_containers.erase(parent)
	
	var container = Node2D.new()
	container.name = "VisualEffects"
	
	parent.add_child(container)
	effect_containers[parent] = container
	return container

func play_effect(effect_name: String, target: Node2D, anchor: String = "Center", offset: Vector2 = Vector2.ZERO, effect_scale: Vector2 = Vector2(4, 4), effect_size: String = "small") -> Node2D:
	if !EFFECT_LIBRARY.has(effect_name):
		push_warning("Unknown visual effect: ", effect_name)
		return null
		
	if !is_instance_valid(target) || !target.is_inside_tree():
		return null
		
	var container = get_effect_container(target)
	
	if container == null:
		return null
		
	var effect_scene: PackedScene = EFFECT_LIBRARY[effect_name]
	var effect = effect_scene.instantiate()
	
	if effect.has_method("initialize"):
		effect.initialize(effect_size)
	
	container.add_child(effect)
	
	var anchor_node = target.get_node_or_null("VisualAnchors/" + anchor)
	
	if anchor_node != null:
		effect.global_position = anchor_node.global_position + offset
	else:
		effect.global_position = target.global_position + offset
	
	effect.scale = effect_scale
	
	return effect
