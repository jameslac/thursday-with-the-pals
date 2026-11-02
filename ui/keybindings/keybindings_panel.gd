class_name KeybindingsPanel
extends PanelContainer

## Settings screen for viewing and remapping Keyboard/Mouse and Controller bindings.
## Bindings come from `InputBindings` (res://core/input_bindings.gd) and are saved instantly.

signal back_requested

const ACTION_LABEL_WIDTH: float = 250.0
const SLOT_BUTTON_SIZE: Vector2 = Vector2(150, 38)
const CONFLICT_COLOR: Color = Color(1.0, 0.42, 0.42, 1.0)
const LISTEN_COLOR: Color = Color(1.0, 0.9, 0.4, 1.0)

var _rows_box: VBoxContainer
var _conflict_label: RichTextLabel
var _hint_label: Label
var _reset_button: Button
var _back_button: Button

## Slot buttons keyed by "<action>|<device_kind>|<slot>".
var _slot_buttons: Dictionary = {}

## Current capture state (empty action = not listening).
var _listen_action: StringName = &""
var _listen_device: int = InputBindings.DeviceKind.KEYBOARD_MOUSE
var _listen_slot: int = 0
var _listen_opened_frame: int = -1


func _ready() -> void:
	InputBindings.ensure_loaded()
	_build_layout()
	_build_rows()
	refresh()


## Focuses the first binding slot (or the Back button) for controller / keyboard navigation.
func grab_initial_focus() -> void:
	for entry in InputBindings.ACTIONS:
		var action: StringName = entry["action"]
		var first_btn: Button = _slot_buttons.get(_slot_id(action, InputBindings.DeviceKind.KEYBOARD_MOUSE, 0))
		if first_btn != null and first_btn.is_visible_in_tree():
			first_btn.grab_focus()
			return
	if _back_button != null and _back_button.is_visible_in_tree():
		_back_button.grab_focus()


## Re-reads InputMap and updates every slot button and the conflict summary.
func refresh() -> void:
	var conflict_keys: Dictionary = {}
	for conflict in InputBindings.find_conflicts():
		conflict_keys[conflict["id"]] = true
	for entry in InputBindings.ACTIONS:
		var action: StringName = entry["action"]
		for device_kind in [InputBindings.DeviceKind.KEYBOARD_MOUSE, InputBindings.DeviceKind.CONTROLLER]:
			var events := InputBindings.get_events_for_device(action, device_kind)
			for slot in range(InputBindings.SLOTS_PER_DEVICE):
				var btn: Button = _slot_buttons.get(_slot_id(action, device_kind, slot))
				if btn == null:
					continue
				var is_listening: bool = _listen_action == action and _listen_device == device_kind and _listen_slot == slot
				if is_listening:
					btn.text = "Press a key..." if device_kind == InputBindings.DeviceKind.KEYBOARD_MOUSE else "Press a button..."
					btn.add_theme_color_override("font_color", LISTEN_COLOR)
					continue
				if slot < events.size():
					var event: InputEvent = events[slot]
					btn.text = InputBindings.get_event_text(event)
					btn.add_theme_color_override(
						"font_color",
						CONFLICT_COLOR if _event_conflicts(action, event, conflict_keys) else Color.WHITE
					)
				else:
					btn.text = "—"
					btn.add_theme_color_override("font_color", Color(1, 1, 1, 0.45))
	_update_conflict_label()


func _input(event: InputEvent) -> void:
	if _listen_action.is_empty() or not is_visible_in_tree():
		return
	# Ignore the same frame that opened listening (e.g. pressing A/Enter on a focused slot).
	if Engine.get_process_frames() == _listen_opened_frame:
		return
	# Escape always cancels capture so players can't trap themselves.
	if event is InputEventKey and event.pressed and event.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_stop_listening()
		return
	var binding := InputBindings.make_binding_from_capture(event, _listen_device)
	if binding == null:
		# Swallow other input while capturing so menus don't react to it.
		if event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton:
			get_viewport().set_input_as_handled()
		return
	get_viewport().set_input_as_handled()
	InputBindings.set_binding(_listen_action, _listen_device, _listen_slot, binding)
	_stop_listening()


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not _listen_action.is_empty():
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_back_pressed()


func _start_listening(action: StringName, device_kind: int, slot: int) -> void:
	_listen_action = action
	_listen_device = device_kind
	_listen_slot = slot
	_listen_opened_frame = Engine.get_process_frames()
	refresh()


func _stop_listening() -> void:
	_listen_action = &""
	refresh()


func _on_slot_gui_input(event: InputEvent, action: StringName, device_kind: int, slot: int) -> void:
	# Right-click clears a slot (only when not capturing, since right mouse is bindable).
	if not _listen_action.is_empty():
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		accept_event()
		InputBindings.set_binding(action, device_kind, slot, null)
		refresh()


func _on_reset_pressed() -> void:
	_listen_action = &""
	InputBindings.reset_to_defaults()
	refresh()


func _on_back_pressed() -> void:
	_listen_action = &""
	refresh()
	back_requested.emit()


func _event_conflicts(action: StringName, event: InputEvent, conflict_keys: Dictionary) -> bool:
	var context: int = InputBindings.get_action_info(action).get("context", InputBindings.Context.GAMEPLAY)
	return conflict_keys.has(InputBindings.get_conflict_id(context, event))


func _update_conflict_label() -> void:
	var conflicts := InputBindings.find_conflicts()
	if conflicts.is_empty():
		_conflict_label.text = "[color=#7CF2A0]No duplicate bindings.[/color]"
		return
	var lines: PackedStringArray = []
	for conflict in conflicts:
		var names: PackedStringArray = []
		for action in conflict["actions"]:
			names.append(str(InputBindings.get_action_info(action).get("label", action)))
		lines.append("[color=#FF6B6B]⚠ %s[/color] is used by %s (%s)" % [
			conflict["event_text"],
			", ".join(names),
			InputBindings.get_context_name(conflict["context"]),
		])
	_conflict_label.text = "\n".join(lines)


func _slot_id(action: StringName, device_kind: int, slot: int) -> String:
	return "%s|%d|%d" % [action, device_kind, slot]


# --- Layout -------------------------------------------------------------------------------

func _build_layout() -> void:
	var card := StyleBoxFlat.new()
	card.content_margin_left = 32.0
	card.content_margin_right = 32.0
	card.content_margin_top = 24.0
	card.content_margin_bottom = 24.0
	card.bg_color = Color(0.16, 0.11, 0.31, 0.95)
	card.set_border_width_all(4)
	card.border_width_bottom = 8
	card.border_color = Color(0.38, 0.27, 0.68, 1)
	card.set_corner_radius_all(28)
	card.shadow_color = Color(0, 0, 0, 0.45)
	card.shadow_size = 18
	card.shadow_offset = Vector2(0, 10)
	add_theme_stylebox_override("panel", card)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	add_child(root)

	var title := Label.new()
	title.text = "KEYBINDINGS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(0.4, 0.88, 1, 1))
	title.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.2, 1))
	title.add_theme_constant_override("outline_size", 10)
	title.add_theme_font_size_override("font_size", 34)
	root.add_child(title)

	_hint_label = Label.new()
	_hint_label.text = "Click a slot and press an input to rebind it. Right-click a slot to clear it. Esc cancels.\nMenu and gameplay inputs are separate, so Accept and Action 1 can share a button."
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.add_theme_font_size_override("font_size", 14)
	_hint_label.add_theme_color_override("font_color", Color(0.85, 0.85, 0.95, 0.85))
	root.add_child(_hint_label)

	root.add_child(_make_header_row())

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(ACTION_LABEL_WIDTH + SLOT_BUTTON_SIZE.x * 4 + 60, 280)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	root.add_child(scroll)

	_rows_box = VBoxContainer.new()
	_rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows_box.add_theme_constant_override("separation", 6)
	scroll.add_child(_rows_box)

	_conflict_label = RichTextLabel.new()
	_conflict_label.bbcode_enabled = true
	_conflict_label.fit_content = true
	_conflict_label.scroll_active = false
	_conflict_label.custom_minimum_size = Vector2(0, 24)
	_conflict_label.add_theme_font_size_override("normal_font_size", 15)
	root.add_child(_conflict_label)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 20)
	root.add_child(buttons)

	_reset_button = _make_footer_button("RESET TO DEFAULTS", Color(0.95, 0.30, 0.42), Color(0.65, 0.14, 0.24))
	_reset_button.pressed.connect(_on_reset_pressed)
	buttons.add_child(_reset_button)

	_back_button = _make_footer_button("BACK", Color(0.96, 0.60, 0.18), Color(0.68, 0.36, 0.06))
	_back_button.pressed.connect(_on_back_pressed)
	buttons.add_child(_back_button)


func _make_header_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var headers: Array[String] = ["Action", "Keyboard / Mouse", "", "Controller", ""]
	for i in headers.size():
		var lbl := Label.new()
		lbl.text = headers[i]
		lbl.custom_minimum_size = Vector2(ACTION_LABEL_WIDTH if i == 0 else SLOT_BUTTON_SIZE.x, 0)
		lbl.add_theme_font_size_override("font_size", 16)
		lbl.add_theme_color_override("font_color", Color(1, 0.9, 0.4, 1))
		row.add_child(lbl)
	return row


func _build_rows() -> void:
	var current_section: String = ""
	for entry in InputBindings.ACTIONS:
		var action: StringName = entry["action"]
		if not InputMap.has_action(action):
			continue
		if entry["section"] != current_section:
			current_section = entry["section"]
			var section := Label.new()
			section.text = current_section.to_upper()
			section.add_theme_font_size_override("font_size", 15)
			section.add_theme_color_override("font_color", Color(0.4, 0.88, 1, 1))
			_rows_box.add_child(section)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		_rows_box.add_child(row)

		var label := Label.new()
		label.text = entry["label"]
		label.custom_minimum_size = Vector2(ACTION_LABEL_WIDTH, 0)
		label.add_theme_font_size_override("font_size", 17)
		row.add_child(label)

		for device_kind in [InputBindings.DeviceKind.KEYBOARD_MOUSE, InputBindings.DeviceKind.CONTROLLER]:
			for slot in range(InputBindings.SLOTS_PER_DEVICE):
				var btn := _make_slot_button()
				btn.pressed.connect(_start_listening.bind(action, device_kind, slot))
				btn.gui_input.connect(_on_slot_gui_input.bind(action, device_kind, slot))
				row.add_child(btn)
				_slot_buttons[_slot_id(action, device_kind, slot)] = btn


func _make_slot_button() -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = SLOT_BUTTON_SIZE
	btn.focus_mode = Control.FOCUS_ALL
	btn.clip_text = true
	btn.add_theme_font_size_override("font_size", 14)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.08, 0.05, 0.16, 1.0)
	normal.border_color = Color(0.38, 0.27, 0.68, 1)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(10)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.22, 0.16, 0.42, 1.0)
	var focus := hover.duplicate() as StyleBoxFlat
	focus.border_color = Color(1.0, 0.9, 0.4, 1.0)
	focus.set_border_width_all(3)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_stylebox_override("focus", focus)
	return btn


func _make_footer_button(text: String, base_color: Color, border_color: Color) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(260, 52)
	btn.focus_mode = Control.FOCUS_ALL
	btn.add_theme_font_size_override("font_size", 20)
	btn.add_theme_constant_override("outline_size", 8)
	btn.add_theme_color_override("font_outline_color", border_color.darkened(0.4))
	var normal := StyleBoxFlat.new()
	normal.bg_color = base_color
	normal.border_color = border_color
	normal.set_border_width_all(3)
	normal.border_width_bottom = 8
	normal.set_corner_radius_all(18)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = base_color.lightened(0.14)
	var focus := hover.duplicate() as StyleBoxFlat
	focus.border_color = Color(1.0, 0.95, 0.45, 1.0)
	focus.set_border_width_all(4)
	focus.border_width_bottom = 8
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = base_color.darkened(0.1)
	pressed.border_width_bottom = 4
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", focus)
	return btn
