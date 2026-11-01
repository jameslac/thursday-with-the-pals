class_name MinigameControl
extends Resource

## Represents a specific control input and its description for a minigame.
## Used in pre-game instruction cards, pause screens, and dynamic button prompts.

## The button, key, or input name to press (e.g. "A / Space", "Left Stick", "RT / Shift").
@export var keybinding: String = ""

## What the input does during gameplay (e.g. "Jump", "Steer / Move", "Dash / Ram").
@export var description: String = ""


func _init(p_keybinding: String = "", p_description: String = "") -> void:
	keybinding = p_keybinding
	description = p_description


func _to_string() -> String:
	return "%s: %s" % [keybinding, description]


## Converts this control binding to a plain Dictionary.
func to_dict() -> Dictionary:
	return {
		"keybinding": keybinding,
		"description": description,
	}


## Creates a MinigameControl instance from a dictionary containing keybinding/description.
static func from_dict(data: Dictionary) -> MinigameControl:
	var ctrl := MinigameControl.new()
	ctrl.keybinding = str(data.get("keybinding", data.get("key", "")))
	ctrl.description = str(data.get("description", data.get("desc", "")))
	return ctrl
