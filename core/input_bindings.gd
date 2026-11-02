class_name InputBindings
extends Node

## Central catalogue + persistence layer for player-rebindable input.
## Registered as the `InputBindingsLoader` autoload in `project.godot` so saved player
## bindings and camera/look settings are applied before any scene runs (including F6).
##
## Design (standard "virtual controller + input contexts" approach):
## - Gameplay uses a fixed set of ABSTRACT actions that mirror a standard controller:
##   `move_*` (left stick / D-pad / WASD), `look_*` (right stick / arrows, plus mouse motion),
##   and `action_1`..`action_8` (the 8 face/shoulder/trigger buttons), plus `pause`.
##   Each minigame gives those abstract actions a meaning (e.g. `action_1` = "Jump") through
##   its `MinigameControl` entries, so every game shares one rebinding screen.
## - Menus use Godot's built-in `ui_*` actions. Menu and gameplay actions live in separate
##   CONTEXTS, so "Accept" (ui_accept) and "Jump" (action_1) may share the same physical
##   button without being flagged as a conflict. Duplicates are only reported when two
##   actions in the SAME context share an input.
## - Defaults live in `project.godot` ([input] section) so scenes run standalone (F6) in the
##   editor still work. Player overrides are saved to `user://input_bindings.cfg`.

## Saved bindings file (per-user, outside the repo).
const SAVE_PATH: String = "user://input_bindings.cfg"
const SAVE_VERSION: int = 1

## Number of binding slots shown per device column in the settings screen.
const SLOTS_PER_DEVICE: int = 2

## Minimum stick/trigger deflection needed to capture a joypad axis while rebinding.
const AXIS_CAPTURE_THRESHOLD: float = 0.6

enum Context { GAMEPLAY, MENU }
enum DeviceKind { KEYBOARD_MOUSE, CONTROLLER }

## Shared gameplay and menu actions that MUST be defined in project.godot [input] (validated by CI).
const PROJECT_ACTIONS: Array[StringName] = [
	&"move_up", &"move_down", &"move_left", &"move_right",
	&"look_up", &"look_down", &"look_left", &"look_right",
	&"action_1", &"action_2", &"action_3", &"action_4",
	&"action_5", &"action_6", &"action_7", &"action_8",
	&"pause",
	&"ui_accept", &"ui_cancel", &"ui_up", &"ui_down", &"ui_left", &"ui_right",
]

## Ordered catalogue of every rebindable action shown in the Keybindings screen.
const ACTIONS: Array[Dictionary] = [
	{ "action": &"move_up", "label": "Move Up", "section": "Movement", "context": Context.GAMEPLAY },
	{ "action": &"move_down", "label": "Move Down", "section": "Movement", "context": Context.GAMEPLAY },
	{ "action": &"move_left", "label": "Move Left", "section": "Movement", "context": Context.GAMEPLAY },
	{ "action": &"move_right", "label": "Move Right", "section": "Movement", "context": Context.GAMEPLAY },
	{ "action": &"look_up", "label": "Look Up", "section": "Look / Camera", "context": Context.GAMEPLAY },
	{ "action": &"look_down", "label": "Look Down", "section": "Look / Camera", "context": Context.GAMEPLAY },
	{ "action": &"look_left", "label": "Look Left", "section": "Look / Camera", "context": Context.GAMEPLAY },
	{ "action": &"look_right", "label": "Look Right", "section": "Look / Camera", "context": Context.GAMEPLAY },
	{ "action": &"action_1", "label": "Action 1 (A / Cross)", "section": "Action Buttons", "context": Context.GAMEPLAY },
	{ "action": &"action_2", "label": "Action 2 (B / Circle)", "section": "Action Buttons", "context": Context.GAMEPLAY },
	{ "action": &"action_3", "label": "Action 3 (X / Square)", "section": "Action Buttons", "context": Context.GAMEPLAY },
	{ "action": &"action_4", "label": "Action 4 (Y / Triangle)", "section": "Action Buttons", "context": Context.GAMEPLAY },
	{ "action": &"action_5", "label": "Action 5 (LB / L1)", "section": "Action Buttons", "context": Context.GAMEPLAY },
	{ "action": &"action_6", "label": "Action 6 (RB / R1)", "section": "Action Buttons", "context": Context.GAMEPLAY },
	{ "action": &"action_7", "label": "Action 7 (LT / L2)", "section": "Action Buttons", "context": Context.GAMEPLAY },
	{ "action": &"action_8", "label": "Action 8 (RT / R2)", "section": "Action Buttons", "context": Context.GAMEPLAY },
	{ "action": &"pause", "label": "Pause", "section": "Action Buttons", "context": Context.GAMEPLAY },
	{ "action": &"ui_accept", "label": "Accept", "section": "Menus", "context": Context.MENU },
	{ "action": &"ui_cancel", "label": "Back", "section": "Menus", "context": Context.MENU },
	{ "action": &"ui_up", "label": "Navigate Up", "section": "Menus", "context": Context.MENU },
	{ "action": &"ui_down", "label": "Navigate Down", "section": "Menus", "context": Context.MENU },
	{ "action": &"ui_left", "label": "Navigate Left", "section": "Menus", "context": Context.MENU },
	{ "action": &"ui_right", "label": "Navigate Right", "section": "Menus", "context": Context.MENU },
]

const _JOY_BUTTON_NAMES: Dictionary = {
	JOY_BUTTON_A: "A / Cross",
	JOY_BUTTON_B: "B / Circle",
	JOY_BUTTON_X: "X / Square",
	JOY_BUTTON_Y: "Y / Triangle",
	JOY_BUTTON_BACK: "Back / Select",
	JOY_BUTTON_GUIDE: "Guide / Home",
	JOY_BUTTON_START: "Start / Options",
	JOY_BUTTON_LEFT_STICK: "Left Stick Click",
	JOY_BUTTON_RIGHT_STICK: "Right Stick Click",
	JOY_BUTTON_LEFT_SHOULDER: "LB / L1",
	JOY_BUTTON_RIGHT_SHOULDER: "RB / R1",
	JOY_BUTTON_DPAD_UP: "D-Pad Up",
	JOY_BUTTON_DPAD_DOWN: "D-Pad Down",
	JOY_BUTTON_DPAD_LEFT: "D-Pad Left",
	JOY_BUTTON_DPAD_RIGHT: "D-Pad Right",
}

## Camera / look defaults (used by both first- and third-person games).
const DEFAULT_MOUSE_SENSITIVITY: float = 1.0
const DEFAULT_STICK_SENSITIVITY: float = 1.0
const DEFAULT_INVERT_LOOK_Y: bool = false
const MIN_LOOK_SENSITIVITY: float = 0.1
const MAX_LOOK_SENSITIVITY: float = 3.0

## Base scale applied to raw mouse pixels before the player's sensitivity multiplier.
## Result is in radians, so `rotation.y -= delta.x` style code feels sane at 1.0x.
const MOUSE_LOOK_BASE_SCALE: float = 0.0025

## Base turn speed (radians per second) for a fully deflected right stick at 1.0x.
const STICK_LOOK_BASE_SPEED: float = 3.0

## Player's mouse look sensitivity multiplier (1.0 = default).
static var mouse_sensitivity: float = DEFAULT_MOUSE_SENSITIVITY
## Player's controller (right stick) look sensitivity multiplier (1.0 = default).
static var stick_sensitivity: float = DEFAULT_STICK_SENSITIVITY
## When true, moving the mouse / stick up looks down (flight-style).
static var invert_look_y: bool = DEFAULT_INVERT_LOOK_Y

static var _loaded: bool = false


func _enter_tree() -> void:
	ensure_loaded()


## Loads saved player overrides once per session. Safe to call repeatedly.
static func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	load_saved()


## Applies `user://input_bindings.cfg` on top of the project defaults.
static func load_saved() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	mouse_sensitivity = clampf(
		float(cfg.get_value("look", "mouse_sensitivity", DEFAULT_MOUSE_SENSITIVITY)),
		MIN_LOOK_SENSITIVITY, MAX_LOOK_SENSITIVITY
	)
	stick_sensitivity = clampf(
		float(cfg.get_value("look", "stick_sensitivity", DEFAULT_STICK_SENSITIVITY)),
		MIN_LOOK_SENSITIVITY, MAX_LOOK_SENSITIVITY
	)
	invert_look_y = bool(cfg.get_value("look", "invert_look_y", DEFAULT_INVERT_LOOK_Y))
	for entry in ACTIONS:
		var action: StringName = entry["action"]
		if not InputMap.has_action(action) or not cfg.has_section_key("bindings", String(action)):
			continue
		var saved: Variant = cfg.get_value("bindings", String(action), [])
		if typeof(saved) != TYPE_ARRAY:
			continue
		InputMap.action_erase_events(action)
		for data in saved:
			if typeof(data) != TYPE_DICTIONARY:
				continue
			var event := deserialize_event(data)
			if event != null:
				InputMap.action_add_event(action, event)


## Writes look settings and every catalogued action's current InputMap events to disk.
static func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "version", SAVE_VERSION)
	cfg.set_value("look", "mouse_sensitivity", mouse_sensitivity)
	cfg.set_value("look", "stick_sensitivity", stick_sensitivity)
	cfg.set_value("look", "invert_look_y", invert_look_y)
	for entry in ACTIONS:
		var action: StringName = entry["action"]
		if not InputMap.has_action(action):
			continue
		var serialized: Array = []
		for event in InputMap.action_get_events(action):
			var data := serialize_event(event)
			if not data.is_empty():
				serialized.append(data)
		cfg.set_value("bindings", String(action), serialized)
	var err := cfg.save(SAVE_PATH)
	if err != OK:
		push_error("InputBindings: failed to save %s (error %d)" % [SAVE_PATH, err])


## Restores project defaults for every action and look setting, and removes the saved overrides file.
static func reset_to_defaults() -> void:
	InputMap.load_from_project_settings()
	mouse_sensitivity = DEFAULT_MOUSE_SENSITIVITY
	stick_sensitivity = DEFAULT_STICK_SENSITIVITY
	invert_look_y = DEFAULT_INVERT_LOOK_Y
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))


## Updates look settings (clamped) and persists them.
static func set_look_settings(p_mouse_sensitivity: float, p_stick_sensitivity: float, p_invert_look_y: bool) -> void:
	mouse_sensitivity = clampf(p_mouse_sensitivity, MIN_LOOK_SENSITIVITY, MAX_LOOK_SENSITIVITY)
	stick_sensitivity = clampf(p_stick_sensitivity, MIN_LOOK_SENSITIVITY, MAX_LOOK_SENSITIVITY)
	invert_look_y = p_invert_look_y
	save()


## Converts a mouse motion event into a camera rotation delta (radians), applying the
## player's mouse sensitivity and invert-Y setting. Call from `_unhandled_input`.
## x > 0 = look right, y > 0 = look down.
static func get_mouse_look_delta(event: InputEventMouseMotion) -> Vector2:
	var delta: Vector2 = event.relative * MOUSE_LOOK_BASE_SCALE * mouse_sensitivity
	if invert_look_y:
		delta.y = -delta.y
	return delta


## Returns this frame's right-stick / look-key camera rotation delta (radians), applying the
## player's stick sensitivity and invert-Y setting. Call from `_process(delta)`.
## x > 0 = look right, y > 0 = look down.
static func get_stick_look_delta(frame_delta: float) -> Vector2:
	var look := Input.get_vector(&"look_left", &"look_right", &"look_up", &"look_down")
	var delta: Vector2 = look * STICK_LOOK_BASE_SPEED * stick_sensitivity * frame_delta
	if invert_look_y:
		delta.y = -delta.y
	return delta


## Returns the catalogue entry for an action, or an empty Dictionary.
static func get_action_info(action: StringName) -> Dictionary:
	for entry in ACTIONS:
		if entry["action"] == action:
			return entry
	return {}


static func get_device_kind(event: InputEvent) -> int:
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		return DeviceKind.CONTROLLER
	return DeviceKind.KEYBOARD_MOUSE


## Returns the action's events for one device column, in InputMap order.
static func get_events_for_device(action: StringName, device_kind: int) -> Array[InputEvent]:
	var result: Array[InputEvent] = []
	if not InputMap.has_action(action):
		return result
	for event in InputMap.action_get_events(action):
		if _is_bindable(event) and get_device_kind(event) == device_kind:
			result.append(event)
	return result


## Replaces (or appends) the event in `slot` of a device column. Pass `null` to clear the slot.
## Persists the change immediately.
static func set_binding(action: StringName, device_kind: int, slot: int, new_event: InputEvent) -> void:
	if not InputMap.has_action(action):
		return
	var column := get_events_for_device(action, device_kind)
	if slot < column.size():
		InputMap.action_erase_event(action, column[slot])
	if new_event != null:
		# Avoid storing the same input twice on one action.
		for existing in InputMap.action_get_events(action):
			if get_event_key(existing) == get_event_key(new_event):
				InputMap.action_erase_event(action, existing)
		InputMap.action_add_event(action, new_event)
	save()


## Normalises a raw captured event into a clean, device-agnostic binding event.
## Returns null if the event should not be captured (releases, echoes, small stick motion, etc).
static func make_binding_from_capture(event: InputEvent, device_kind: int) -> InputEvent:
	if device_kind == DeviceKind.KEYBOARD_MOUSE:
		if event is InputEventKey and event.pressed and not event.echo:
			var key := InputEventKey.new()
			key.physical_keycode = event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
			return key
		if event is InputEventMouseButton and event.pressed:
			var mouse := InputEventMouseButton.new()
			mouse.button_index = event.button_index
			return mouse
	else:
		if event is InputEventJoypadButton and event.pressed:
			var button := InputEventJoypadButton.new()
			button.device = -1
			button.button_index = event.button_index
			return button
		if event is InputEventJoypadMotion and absf(event.axis_value) >= AXIS_CAPTURE_THRESHOLD:
			var motion := InputEventJoypadMotion.new()
			motion.device = -1
			motion.axis = event.axis
			motion.axis_value = signf(event.axis_value)
			return motion
	return null


## Stable identity string for comparing physical inputs (ignores device index / modifiers).
static func get_event_key(event: InputEvent) -> String:
	if event is InputEventKey:
		var code: int = event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
		return "key:%d" % code
	if event is InputEventMouseButton:
		return "mouse:%d" % event.button_index
	if event is InputEventJoypadButton:
		return "joy_button:%d" % event.button_index
	if event is InputEventJoypadMotion:
		return "joy_axis:%d:%s" % [event.axis, "+" if event.axis_value >= 0.0 else "-"]
	return ""


## Finds inputs bound to more than one action within the same context.
## Returns an Array of { "id": String, "context": Context, "event_text": String, "actions": Array[StringName] }.
static func find_conflicts() -> Array[Dictionary]:
	var buckets: Dictionary = {} # "<context>|<event_key>" -> { context, event_text, actions }
	for entry in ACTIONS:
		var action: StringName = entry["action"]
		if not InputMap.has_action(action):
			continue
		for event in InputMap.action_get_events(action):
			if not _is_bindable(event):
				continue
			var bucket_id := get_conflict_id(entry["context"], event)
			if not buckets.has(bucket_id):
				buckets[bucket_id] = {
					"id": bucket_id,
					"context": entry["context"],
					"event_text": get_event_text(event),
					"actions": [] as Array[StringName],
				}
			var actions: Array[StringName] = buckets[bucket_id]["actions"]
			if not actions.has(action):
				actions.append(action)
	var conflicts: Array[Dictionary] = []
	for bucket in buckets.values():
		if bucket["actions"].size() > 1:
			conflicts.append(bucket)
	return conflicts


## Identity used to group duplicate inputs within one context.
static func get_conflict_id(context: int, event: InputEvent) -> String:
	return "%d|%s" % [context, get_event_key(event)]


## Returns the set of actions that currently have at least one conflicting input.
static func get_conflicting_actions() -> Dictionary:
	var result: Dictionary = {}
	for conflict in find_conflicts():
		for action in conflict["actions"]:
			result[action] = true
	return result


## Human-readable, player-facing name for an input event.
static func get_event_text(event: InputEvent) -> String:
	if event is InputEventKey:
		var code: int = event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
		# Show the label for the player's actual keyboard layout (e.g. AZERTY) when supported.
		if event.physical_keycode != KEY_NONE and DisplayServer.get_name() != "headless":
			code = DisplayServer.keyboard_get_keycode_from_physical(event.physical_keycode)
		return OS.get_keycode_string(code)
	if event is InputEventMouseButton:
		match event.button_index:
			MOUSE_BUTTON_LEFT: return "Left Mouse"
			MOUSE_BUTTON_RIGHT: return "Right Mouse"
			MOUSE_BUTTON_MIDDLE: return "Middle Mouse"
			MOUSE_BUTTON_WHEEL_UP: return "Wheel Up"
			MOUSE_BUTTON_WHEEL_DOWN: return "Wheel Down"
			MOUSE_BUTTON_XBUTTON1: return "Mouse Back"
			MOUSE_BUTTON_XBUTTON2: return "Mouse Forward"
		return "Mouse %d" % event.button_index
	if event is InputEventJoypadButton:
		return _JOY_BUTTON_NAMES.get(event.button_index, "Button %d" % event.button_index)
	if event is InputEventJoypadMotion:
		var positive: bool = event.axis_value >= 0.0
		match event.axis:
			JOY_AXIS_LEFT_X: return "Left Stick Right" if positive else "Left Stick Left"
			JOY_AXIS_LEFT_Y: return "Left Stick Down" if positive else "Left Stick Up"
			JOY_AXIS_RIGHT_X: return "Right Stick Right" if positive else "Right Stick Left"
			JOY_AXIS_RIGHT_Y: return "Right Stick Down" if positive else "Right Stick Up"
			JOY_AXIS_TRIGGER_LEFT: return "LT / L2"
			JOY_AXIS_TRIGGER_RIGHT: return "RT / R2"
		return "Axis %d %s" % [event.axis, "+" if positive else "-"]
	return event.as_text()


## Player-facing summary of every binding for an action (e.g. "Space / A / Cross").
static func get_action_display_text(action: StringName) -> String:
	if not InputMap.has_action(action):
		return ""
	var labels: PackedStringArray = []
	for event in InputMap.action_get_events(action):
		if not _is_bindable(event):
			continue
		var text := get_event_text(event)
		if not text.is_empty() and not labels.has(text):
			labels.append(text)
	return " / ".join(labels)


## Display name for a context enum value.
static func get_context_name(context: int) -> String:
	return "Menus" if context == Context.MENU else "Gameplay"


static func serialize_event(event: InputEvent) -> Dictionary:
	if event is InputEventKey:
		var code: int = event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
		return { "type": "key", "physical_keycode": code }
	if event is InputEventMouseButton:
		return { "type": "mouse_button", "button_index": event.button_index }
	if event is InputEventJoypadButton:
		return { "type": "joy_button", "button_index": event.button_index }
	if event is InputEventJoypadMotion:
		return { "type": "joy_motion", "axis": event.axis, "axis_value": signf(event.axis_value) }
	return {}


static func deserialize_event(data: Dictionary) -> InputEvent:
	match str(data.get("type", "")):
		"key":
			var key := InputEventKey.new()
			key.physical_keycode = int(data.get("physical_keycode", KEY_NONE))
			return key
		"mouse_button":
			var mouse := InputEventMouseButton.new()
			mouse.button_index = int(data.get("button_index", MOUSE_BUTTON_LEFT))
			return mouse
		"joy_button":
			var button := InputEventJoypadButton.new()
			button.device = -1
			button.button_index = int(data.get("button_index", JOY_BUTTON_A))
			return button
		"joy_motion":
			var motion := InputEventJoypadMotion.new()
			motion.device = -1
			motion.axis = int(data.get("axis", JOY_AXIS_LEFT_X))
			motion.axis_value = float(data.get("axis_value", 1.0))
			return motion
	return null


static func _is_bindable(event: InputEvent) -> bool:
	return (
		event is InputEventKey
		or event is InputEventMouseButton
		or event is InputEventJoypadButton
		or event is InputEventJoypadMotion
	)
