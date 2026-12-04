extends CanvasLayer

var overlay: ColorRect
var title_label: Label
var language_picker: OptionButton
var resume_button: Button
var hint_label: Label
var language_label: Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 100
	_build_menu()
	_refresh_text()

func _build_menu() -> void:
	overlay = ColorRect.new()
	overlay.name = "PauseOverlay"
	overlay.color = Color(0.015, 0.025, 0.04, 0.84)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	add_child(overlay)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-180, -125)
	panel.size = Vector2(360, 250)
	panel.custom_minimum_size = Vector2(360, 250)
	overlay.add_child(panel)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#111c27")
	style.border_color = Color("#58717e")
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)

	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 25)
	column.add_child(title_label)

	resume_button = Button.new()
	resume_button.custom_minimum_size.y = 42
	resume_button.pressed.connect(_toggle_pause)
	column.add_child(resume_button)

	var language_row := HBoxContainer.new()
	column.add_child(language_row)
	language_label = Label.new()
	language_row.add_child(language_label)
	language_picker = OptionButton.new()
	language_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	language_picker.add_item("English", 0)
	language_picker.add_item("Tiếng Việt", 1)
	language_picker.add_item("Español", 2)
	language_picker.add_item("Français", 3)
	language_picker.item_selected.connect(_on_language_selected)
	language_row.add_child(language_picker)

	hint_label = Label.new()
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.add_theme_font_size_override("font_size", 12)
	hint_label.add_theme_color_override("font_color", Color("#aebbc3"))
	column.add_child(hint_label)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("consuming") and not (event is InputEventKey and event.echo):
		_toggle_pause()
		get_viewport().set_input_as_handled()

func _toggle_pause() -> void:
	var should_pause := not get_tree().paused
	get_tree().paused = should_pause
	overlay.visible = should_pause
	if should_pause:
		_refresh_text()

func _on_language_selected(index: int) -> void:
	var codes := ["en", "vi", "es", "fr"]
	NexusLocale.set_language(codes[index])
	_refresh_text()

func _refresh_text() -> void:
	title_label.text = NexusLocale.text("pause_title")
	resume_button.text = NexusLocale.text("resume")
	language_label.text = NexusLocale.text("language")
	hint_label.text = NexusLocale.text("pause_hint")
	var codes := ["en", "vi", "es", "fr"]
	var selected := codes.find(NexusLocale.get_language())
	language_picker.select(maxi(selected, 0))
