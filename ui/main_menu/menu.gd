extends Control

@onready var main_menu: VBoxContainer = %MainMenu
@onready var options_panel: PanelContainer = %OptionsPanel
@onready var title_label: Label = %Title
@onready var backdrop_decor: Control = %BackdropDecor

@onready var play_button: Button = %PlayButton
@onready var options_button: Button = %OptionsButton
@onready var quit_button: Button = %QuitButton

@onready var back_button: Button = %BackButton
@onready var keybindings_button: Button = %KeybindingsButton
@onready var keybindings_panel: KeybindingsPanel = %KeybindingsPanel
@onready var fullscreen_checkbox: CheckButton = %FullscreenCheckbox
@onready var volume_slider: HSlider = %VolumeSlider
@onready var volume_value_label: Label = %VolumeValueLabel
@onready var mouse_sens_slider: HSlider = %MouseSensSlider
@onready var mouse_sens_value_label: Label = %MouseSensValueLabel
@onready var stick_sens_slider: HSlider = %StickSensSlider
@onready var stick_sens_value_label: Label = %StickSensValueLabel
@onready var invert_look_checkbox: CheckButton = %InvertLookCheckbox

var _time: float = 0.0
var _confetti_items: Array[Dictionary] = []

func _ready() -> void:
	# Apply the player's saved keybindings before anything reads input
	InputBindings.ensure_loaded()

	# Hide options panel initially
	main_menu.visible = true
	options_panel.visible = false
	keybindings_panel.visible = false

	# Apply custom vibrant party styles to buttons & sliders
	_style_party_button(play_button, Color(0.18, 0.82, 0.45), Color(0.09, 0.52, 0.26))
	_style_party_button(options_button, Color(0.22, 0.62, 0.96), Color(0.11, 0.38, 0.68))
	_style_party_button(quit_button, Color(0.95, 0.30, 0.42), Color(0.65, 0.14, 0.24))
	_style_party_button(back_button, Color(0.96, 0.60, 0.18), Color(0.68, 0.36, 0.06))
	_style_party_button(keybindings_button, Color(0.22, 0.62, 0.96), Color(0.11, 0.38, 0.68))
	_style_slider(volume_slider)
	_style_slider(mouse_sens_slider)
	_style_slider(stick_sens_slider)

	# Spawn floating background party shapes
	_spawn_floating_shapes()

	# Setup interactive hover/press juice on all buttons
	for btn in [play_button, options_button, quit_button, back_button, keybindings_button]:
		_setup_button_juice(btn)

	# Connect main menu buttons
	play_button.pressed.connect(_on_play_pressed)
	options_button.pressed.connect(_on_options_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

	# Connect options menu inputs
	back_button.pressed.connect(_on_back_pressed)
	keybindings_button.pressed.connect(_on_keybindings_pressed)
	keybindings_panel.back_requested.connect(_on_keybindings_back_requested)
	fullscreen_checkbox.toggled.connect(_on_fullscreen_toggled)
	volume_slider.value_changed.connect(_on_volume_changed)
	mouse_sens_slider.value_changed.connect(_on_mouse_sens_changed)
	stick_sens_slider.value_changed.connect(_on_stick_sens_changed)
	invert_look_checkbox.toggled.connect(_on_invert_look_toggled)

	# Set initial fullscreen checkbox state
	var current_mode = DisplayServer.window_get_mode()
	fullscreen_checkbox.button_pressed = (
		current_mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
		or current_mode == DisplayServer.WINDOW_MODE_FULLSCREEN
	)

	# Set initial volume slider state (default master bus value)
	var bus_index = AudioServer.get_bus_index("Master")
	if bus_index != -1:
		var db_val = AudioServer.get_bus_volume_db(bus_index)
		volume_slider.value = db_to_linear(db_val)
	_update_volume_label(volume_slider.value)
	_sync_look_settings_ui()
	play_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if options_panel.visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_back_pressed()


func _process(delta: float) -> void:
	_time += delta

	# Gentle party wobble & pulse on the main title
	if is_instance_valid(title_label):
		title_label.pivot_offset = title_label.size * 0.5
		title_label.rotation = sin(_time * 2.2) * 0.035
		var s: float = 1.0 + sin(_time * 4.4) * 0.025
		title_label.scale = Vector2(s, s)

	# Animate floating background confetti/shapes
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.x <= 0 or vp_size.y <= 0:
		vp_size = Vector2(1152, 648)

	for item in _confetti_items:
		var node: Control = item["node"]
		node.position.y -= item["speed"] * delta
		node.position.x += sin(_time * item["sway_freq"] + item["phase"]) * item["sway_amp"] * delta
		node.rotation += item["rot_speed"] * delta

		if node.position.y < -80.0:
			node.position.y = vp_size.y + 60.0
			node.position.x = randf_range(0.0, vp_size.x)


func _style_party_button(btn: Button, base_color: Color, border_color: Color) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = base_color
	normal.border_color = border_color
	normal.set_border_width_all(3)
	normal.border_width_bottom = 8
	normal.set_corner_radius_all(18)
	normal.shadow_color = Color(0, 0, 0, 0.35)
	normal.shadow_size = 8
	normal.shadow_offset = Vector2(0, 4)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = base_color.lightened(0.14)
	hover.border_color = border_color.lightened(0.1)

	var focus := hover.duplicate() as StyleBoxFlat
	focus.border_color = Color(1.0, 0.95, 0.45, 1.0)
	focus.set_border_width_all(4)
	focus.border_width_bottom = 8

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = base_color.darkened(0.1)
	pressed.border_width_bottom = 4
	pressed.shadow_offset = Vector2(0, 2)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", focus)


func _style_slider(slider: HSlider) -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.05, 0.16, 1.0)
	bg.set_corner_radius_all(8)
	bg.content_margin_top = 8
	bg.content_margin_bottom = 8

	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.25, 0.85, 0.55, 1.0)
	fill.set_corner_radius_all(8)
	fill.content_margin_top = 8
	fill.content_margin_bottom = 8

	slider.add_theme_stylebox_override("slider", bg)
	slider.add_theme_stylebox_override("grabber_area", fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill.duplicate())


func _setup_button_juice(btn: Button) -> void:
	var on_highlight := func() -> void:
		btn.pivot_offset = btn.size * 0.5
		var tw := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		tw.tween_property(btn, "scale", Vector2(1.07, 1.07), 0.16)
		tw.parallel().tween_property(btn, "rotation", deg_to_rad(randf_range(-2.0, 2.0)), 0.16)
	var on_unhighlight := func() -> void:
		btn.pivot_offset = btn.size * 0.5
		var tw := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		tw.tween_property(btn, "scale", Vector2.ONE, 0.16)
		tw.parallel().tween_property(btn, "rotation", 0.0, 0.16)
	btn.mouse_entered.connect(on_highlight)
	btn.mouse_exited.connect(on_unhighlight)
	btn.focus_entered.connect(on_highlight)
	btn.focus_exited.connect(on_unhighlight)
	btn.button_down.connect(func() -> void:
		btn.pivot_offset = btn.size * 0.5
		var tw := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tw.tween_property(btn, "scale", Vector2(0.95, 0.95), 0.07)
	)
	btn.button_up.connect(func() -> void:
		btn.pivot_offset = btn.size * 0.5
		var tw := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		tw.tween_property(btn, "scale", Vector2(1.07, 1.07), 0.12)
	)


func _spawn_floating_shapes() -> void:
	var palette: Array[Color] = [
		Color(1.0, 0.35, 0.58, 0.22),
		Color(0.25, 0.82, 1.0, 0.22),
		Color(1.0, 0.85, 0.25, 0.22),
		Color(0.35, 0.95, 0.55, 0.22),
		Color(0.72, 0.42, 1.0, 0.22),
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 42

	for i in range(18):
		var shape := Panel.new()
		var sz: float = rng.randf_range(18.0, 52.0)
		shape.custom_minimum_size = Vector2(sz, sz)
		shape.size = Vector2(sz, sz)
		shape.pivot_offset = Vector2(sz * 0.5, sz * 0.5)
		shape.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var sb := StyleBoxFlat.new()
		sb.bg_color = palette[i % palette.size()]
		if i % 3 == 0:
			sb.set_corner_radius_all(int(sz * 0.5)) # Circle
		else:
			sb.set_corner_radius_all(8) # Rounded diamond/square
		shape.add_theme_stylebox_override("panel", sb)

		shape.position = Vector2(rng.randf_range(40.0, 1100.0), rng.randf_range(20.0, 640.0))
		shape.rotation = rng.randf_range(0.0, TAU)
		backdrop_decor.add_child(shape)

		_confetti_items.append({
			"node": shape,
			"speed": rng.randf_range(22.0, 55.0),
			"rot_speed": rng.randf_range(-1.2, 1.2),
			"sway_amp": rng.randf_range(12.0, 32.0),
			"sway_freq": rng.randf_range(1.0, 2.5),
			"phase": rng.randf_range(0.0, TAU),
		})


func _switch_panel(from_panel: Control, to_panel: Control) -> void:
	from_panel.visible = false
	to_panel.visible = true
	to_panel.pivot_offset = to_panel.size * 0.5
	to_panel.scale = Vector2(0.88, 0.88)
	to_panel.modulate.a = 0.0

	var tw := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(to_panel, "scale", Vector2.ONE, 0.24)
	tw.parallel().tween_property(to_panel, "modulate:a", 1.0, 0.16)


func _on_play_pressed() -> void:
	print("Play pressed! Ready to launch a game.")


func _on_options_pressed() -> void:
	_sync_look_settings_ui()
	_switch_panel(main_menu, options_panel)
	fullscreen_checkbox.grab_focus()


func _on_quit_pressed() -> void:
	print("Quit pressed! Exiting game.")
	get_tree().quit()


func _on_back_pressed() -> void:
	_switch_panel(options_panel, main_menu)
	options_button.grab_focus()


func _on_keybindings_pressed() -> void:
	_switch_panel(options_panel, keybindings_panel)
	keybindings_panel.grab_initial_focus()


func _on_keybindings_back_requested() -> void:
	_sync_look_settings_ui()
	_switch_panel(keybindings_panel, options_panel)
	keybindings_button.grab_focus()


func _sync_look_settings_ui() -> void:
	mouse_sens_slider.set_value_no_signal(InputBindings.mouse_sensitivity)
	stick_sens_slider.set_value_no_signal(InputBindings.stick_sensitivity)
	invert_look_checkbox.set_pressed_no_signal(InputBindings.invert_look_y)
	_update_sens_label(mouse_sens_value_label, InputBindings.mouse_sensitivity)
	_update_sens_label(stick_sens_value_label, InputBindings.stick_sensitivity)


func _on_mouse_sens_changed(value: float) -> void:
	InputBindings.set_look_settings(value, InputBindings.stick_sensitivity, InputBindings.invert_look_y)
	_update_sens_label(mouse_sens_value_label, InputBindings.mouse_sensitivity)


func _on_stick_sens_changed(value: float) -> void:
	InputBindings.set_look_settings(InputBindings.mouse_sensitivity, value, InputBindings.invert_look_y)
	_update_sens_label(stick_sens_value_label, InputBindings.stick_sensitivity)


func _on_invert_look_toggled(toggled_on: bool) -> void:
	InputBindings.set_look_settings(InputBindings.mouse_sensitivity, InputBindings.stick_sensitivity, toggled_on)


func _update_sens_label(label: Label, value: float) -> void:
	if is_instance_valid(label):
		label.text = "%d%%" % int(round(value * 100.0))


func _on_fullscreen_toggled(is_fullscreen: bool) -> void:
	if is_fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	print("Fullscreen toggled to: ", is_fullscreen)


func _on_volume_changed(value: float) -> void:
	var bus_index = AudioServer.get_bus_index("Master")
	if bus_index != -1:
		var db_val = linear_to_db(value)
		AudioServer.set_bus_volume_db(bus_index, db_val)
	_update_volume_label(value)
	print("Volume set to: ", value)


func _update_volume_label(value: float) -> void:
	if is_instance_valid(volume_value_label):
		volume_value_label.text = "%d%%" % int(round(value * 100.0))
