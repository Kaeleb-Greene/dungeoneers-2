extends CanvasLayer

@onready var overlay: Control = $Overlay

@onready var title: Label = $Overlay/Title

@onready var stats: VBoxContainer = $Overlay/Stats
@onready var stats_visual: RichTextLabel = $Overlay/Stats/StatVisuals

@onready var status_effect: HBoxContainer = $Overlay/StatusEffects
@onready var status_effect_visual: RichTextLabel = $Overlay/StatusEffects/StatusEffectVisuals

@onready var description: HBoxContainer = $Overlay/Description
@onready var description_visual: RichTextLabel = $Overlay/Description/DescriptionVisual

const MODIFIER_STYLES: Dictionary = {
	"damage_multiplier": {
			"label": "Damage Boost",
			"color": Color("#FF9F43"),
			"value_prefix": "x"
		},
	"defense_bonus": {
			"label": "Defense Boost",
			"color": Color("#42A5F5"),
			"value_prefix": "+"
		},
	"weakness": {
			"label": "Weakened",
			"color": Color("c072c2ff"),
			"value_prefix": "x"
		},
	"vulnerable": {
			"label": "Vulnerable",
			"color": Color("aebac6ff"),
			"value_prefix": "x"
		}
}

var tooltip_visible: bool = false

func _ready() -> void:
	status_effect_visual.bbcode_enabled = true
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

func format_modifier(modifier: Dictionary) -> String:
	var modifier_id: String = str(modifier.get("id", "unknown"))
	var style: Dictionary = MODIFIER_STYLES.get(modifier_id, {})
	
	#Get the display name and color
	var modifier_name: String = style.get("label", modifier_id.replace("_", " ").capitalize())
	var modifier_color: Color = style.get("color", Color("#BDBDBD"))
	
	#Format Numerical Value
	var value: float = float(modifier.get("value", 0.0))
	var prefix: String = str(style.get("value_prefix", ""))
	
	var value_text: String = ": %s%s" % [prefix, value]
	
	#Format Uses
	var uses: int = int(modifier.get("remaining_uses", -1))
	var uses_text: String = ""
	
	if uses == -1:
		uses_text = "\nPermanent"
	elif uses == 1:
		uses_text = "\n1 use"
	else:
		uses_text = "\n%s uses" % uses
		
	#Format Duration
	var duration: int = int(modifier.get("duration", -1))
	var duration_text: String = ""
	
	if duration == -1:
		duration_text = "Permanent"
	elif duration == 1:
		duration_text = "1 turn"
	else:
		duration_text = "%s turns" % duration
	
	#Combine Everything
	var formatted_line: String = "[color=%s][b]%s%s[/b][/color]" % [modifier_color.to_html(false), modifier_name, value_text]
	
	if !uses_text.is_empty():
		formatted_line += "   " + uses_text
	
	if !duration_text.is_empty():
		formatted_line += "   " + duration_text
		
	return formatted_line
	
func show_info(data: Dictionary) -> void:
	#Clear old information
	stats_visual.text = ""
	status_effect_visual.clear()
	description_visual.text = ""
	
	var lines: Array = data.get("lines", [])
	var active_modifiers: Array = data.get("modifiers", [])
	
	var title_text = str(data.get("title", "Unknown"))
	title.text = title_text.replace("_", " ").capitalize()
	
	if data.get("type", "") == "card":
		for line in range(lines.size()):
			description_visual.text += str(lines[line]) + "\n"
			
	elif data.get("type", "") == "character":
		for i in range(mini(lines.size(), 3)):
			stats_visual.text += str(lines[i]) + "\n"
		
		#Display Active Modifiers
		status_effect_visual.append_text("[b]Active Modifiers[/b]\n")
		
		if active_modifiers.is_empty():
			status_effect_visual.append_text("None")
		else:
			for modifier in active_modifiers:
				status_effect_visual.append_text(format_modifier(modifier) + "\n")
			
	overlay.show()
	tooltip_visible = true

	call_deferred("update_tooltip_layout")
		
func hide_info() -> void:
	status_effect_visual.text = ""
	stats_visual.text = ""
	description_visual.text = ""
	overlay.hide()
	tooltip_visible = false
	
