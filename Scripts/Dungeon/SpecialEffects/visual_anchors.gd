extends Node2D

@onready var CHARACTER = get_parent()
@onready var CENTER = $Center
@onready var CENTER_VISUAL = $Center/Sprite2D
@onready var FEET = $Feet
@onready var FEET_VISUAL = $Feet/Sprite2D
@onready var HEAD = $Head
@onready var HEAD_VISUAL = $Head/Sprite2D
@onready var HAND = $Hand
@onready var HAND_VISUAL = $Hand/Sprite2D

func _ready() -> void:
	set_anchor_positions()
	
func set_anchor_positions(center_offset: Vector2 = Vector2.ZERO, feet_offset: Vector2 = Vector2.ZERO, head_offset: Vector2 = Vector2.ZERO, hand_offset: Vector2 = Vector2.ZERO) -> void:
	CENTER.position = center_offset
	FEET.position = feet_offset
	HEAD.position = head_offset
	HAND.position = hand_offset

func get_anchor(anchor_name: String) -> Marker2D:
	var anchor = get_node_or_null(anchor_name)
	
	if anchor is Marker2D:
		return anchor
	
	push_warning("Unknown Visual Anchor: " + anchor_name)
	return null
