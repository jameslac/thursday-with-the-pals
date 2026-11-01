class_name MinigameControl
extends Resource

## Represents a specific control input and its description for a minigame.
## Used in pre-game instruction cards, pause screens, and dynamic button prompts.

## The button, key, or input name to display (e.g. "A / Space", "Left Stick", "RT / Shift").
## Used directly as display text, or as a fallback if `input_action` is not configured in InputMap.
@export var keybinding: String = ""

## Optional Godot InputMap action name (e.g. &"jump", &"action_primary").
## Enables dynamic lookup across keyboard/mouse, controller icons, and custom key remapping.
@export var input_action: StringName = &""

## What the input does during gameplay (e.g. "Jump", "Steer / Move", "Dash / Ram").
@export var description: String = ""


func _init(p_keybinding: String = "", p_description: String = "", p_input_action: StringName = &"") -> void:
	keybinding = p_keybinding
	description = p_description
	input_action = p_input_action


func _to_string() -> String:
	return "%s: %s" % [get_display_binding(), description]


## Returns the human-readable binding text, resolving from InputMap if `input_action` is set
## and `keybinding` is not explicitly overriding it.
func get_display_binding() -> String:
	if not keybinding.is_empty():
		return keybinding
	if not input_action.is_empty() and InputMap.has_action(input_action):
		var events := InputMap.action_get_events(input_action)
		var labels: PackedStringArray = []
		for event in events:
			if event != null:
				labels.append(event.as_text())
		if not labels.is_empty():
			return " / ".join(labels)
	if not input_action.is_empty():
		return String(input_action)
	return ""


## Converts this control binding to a plain Dictionary.
func to_dict() -> Dictionary:
	return {
		"keybinding": get_display_binding(),
		"raw_keybinding": keybinding,
		"input_action": String(input_action),
		"description": description,
	}


## Creates a MinigameControl instance from a dictionary containing keybinding/description/input_action.
static func from_dict(data: Dictionary) -> MinigameControl:
	var ctrl := MinigameControl.new()
	ctrl.keybinding = str(data.get("keybinding", data.get("key", "")))
	ctrl.description = str(data.get("description", data.get("desc", "")))
	var action_str := str(data.get("input_action", data.get("action", "")))
	if not action_str.is_empty():
		ctrl.input_action = StringName(action_str)
	return ctrl
