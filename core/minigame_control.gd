class_name MinigameControl
extends Resource

## Represents a specific control input and its description for a minigame.
## Used in pre-game instruction cards, pause screens, and dynamic button prompts.

## The button, key, or input name to press (e.g. "A / Space", "Left Stick", "RT / Shift").
## Used directly as display text, or as a fallback when `input_action` is empty or not found in InputMap.
@export var keybinding: String = ""

## Optional Godot InputMap action name (e.g. &"jump", &"move_left").
## When set, UI can dynamically resolve key/controller prompts per player device.
@export var input_action: StringName = &""

## What the input does during gameplay (e.g. "Jump", "Steer / Move", "Dash / Ram").
@export var description: String = ""


func _init(p_keybinding: String = "", p_description: String = "", p_input_action: StringName = &"") -> void:
	keybinding = p_keybinding
	description = p_description
	input_action = p_input_action


## Returns the display label for the input, resolving from InputMap if `input_action` is configured,
## or falling back to `keybinding`.
func get_display_keybinding() -> String:
	if not input_action.is_empty() and InputMap.has_action(input_action):
		var events := InputMap.action_get_events(input_action)
		var labels: PackedStringArray = []
		for event in events:
			var text := event.as_text()
			if not text.is_empty() and not labels.has(text):
				labels.append(text)
		if not labels.is_empty():
			return " / ".join(labels)
	return keybinding


func _to_string() -> String:
	return "%s: %s" % [get_display_keybinding(), description]


## Converts this control binding to a plain Dictionary.
func to_dict() -> Dictionary:
	return {
		"keybinding": get_display_keybinding(),
		"raw_keybinding": keybinding,
		"input_action": String(input_action),
		"description": description,
	}


## Creates a MinigameControl instance from a dictionary containing keybinding/description/input_action.
static func from_dict(data: Dictionary) -> MinigameControl:
	var ctrl := MinigameControl.new()
	ctrl.keybinding = str(data.get("keybinding", data.get("key", "")))
	ctrl.description = str(data.get("description", data.get("desc", "")))
	ctrl.input_action = StringName(str(data.get("input_action", "")))
	return ctrl
