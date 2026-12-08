extends CanvasLayer

@onready var overlay: Control = $Overlay

@onready var title: Label = $Overlay/Title

@onready var stats: VBoxContainer = $Overlay/Stats
@onready var stats_visual: RichTextLabel = $Overlay/Stats/StatVisuals

@onready var status_effect: HBoxContainer = $Overlay/StatusEffects
@onready var status_effect_visual: RichTextLabel = $Overlay/StatusEffects/StatusEffectVisuals

@onready var description: HBoxContainer = $Overlay/Description
@onready var description_visual: RichTextLabel = $Overlay/Description/DescriptionVisual

var tooltip_visible: bool = false

func _ready() -> void:
	hide_info()
	
func update_tooltip_layout() -> void:
	if(!is_inside_tree()):
		return
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	
	#Make sure container sizes are calculated
	stats.size = stats.get_combined_minimum_size()
	status_effect.size = status_effect.get_combined_minimum_size()
	title.size = title.get_combined_minimum_size()
	description.size = description.get_combined_minimum_size()
	
	#Stats: top-right
	stats.position = Vector2(viewport_size.x - stats.size.x - 24, 24)
	
	#Status Effects: bottom-right
	status_effect.position = Vector2(viewport_size.x - status_effect.size.x - 24, viewport_size.y - status_effect.size.y - 24)
	
	#Title: above status effects
	title.position = Vector2(viewport_size.x - title.size.x - 24, status_effect.position.y - title.size.y - 8)
	
	#Description: bottom-left
	description.position = Vector2(24, viewport_size.y - description.size.y - 24)
	
func show_info(data: Dictionary) -> void:
	var lines: Array = data.get("lines", [])
	title.text = str(data.get("title", "Unknown"))
	
	if (data.has("type")):
		if data.type == "card":
			for i in range(lines.size()):
				description_visual.text += str(lines[i]) + "\n"
		elif data.type == "character":
			stats_visual.text = ""

			for i in range(mini(lines.size(), 3)):
				stats_visual.text += str(lines[i]) + "\n"
			
			for i in range(3, lines.size()):
				status_effect_visual.text += str(lines[i]) + "\n"
			
	overlay.show()
	tooltip_visible = true

	call_deferred("update_tooltip_layout")
		
func hide_info() -> void:
	status_effect_visual.text = ""
	stats_visual.text = ""
	description_visual.text = ""
	overlay.hide()
	tooltip_visible = false
	
