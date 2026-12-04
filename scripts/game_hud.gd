extends CanvasLayer

@onready var message_panel: PanelContainer = $MessagePanel
@onready var message_label: Label = $MessagePanel/MessageLabel
@onready var stamina_bar: ProgressBar = $StaminaBar
@onready var stamina_label: Label = $StaminaBar/StaminaLabel

var dialogue_panel: PanelContainer
var dialogue_speaker: Label
var dialogue_text: Label
var dialogue_tween: Tween
var pause_overlay: ColorRect
var pause_title: Label
var language_picker: OptionButton
var paused_by_menu := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("game_hud")
	message_panel.visible = false
	update_stamina(200.0, 200.0)
	_build_dialogue_box()
	_build_pause_menu()
	_play_chapter_title()

func _build_dialogue_box() -> void:
	dialogue_panel = PanelContainer.new()
	dialogue_panel.name = "DialogueBox"
	dialogue_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	dialogue_panel.position = Vector2(-290, 18)
	dialogue_panel.size = Vector2(580, 104)
	dialogue_panel.custom_minimum_size = Vector2(580, 104)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.055, 0.075, 0.94)
	style.border_color = Color(0.36, 0.68, 0.78, 0.9)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	dialogue_panel.add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	dialogue_panel.add_child(column)
	dialogue_speaker = Label.new()
	dialogue_speaker.add_theme_color_override("font_color", Color("#8edcf0"))
	dialogue_speaker.add_theme_font_size_override("font_size", 13)
	column.add_child(dialogue_speaker)
	dialogue_text = Label.new()
	dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_text.add_theme_color_override("font_color", Color("#f3efe4"))
	dialogue_text.add_theme_font_size_override("font_size", 15)
	column.add_child(dialogue_text)
	dialogue_panel.modulate.a = 0.0
	dialogue_panel.visible = false
	add_child(dialogue_panel)

func show_dialogue(speaker: String, message: String) -> void:
	if message.is_empty():
		return
	if dialogue_tween and dialogue_tween.is_running():
		dialogue_tween.kill()
	dialogue_speaker.text = speaker
	dialogue_text.text = message
	dialogue_panel.visible = true
	dialogue_panel.modulate.a = 0.0
	var words := message.split(" ", false).size()
	# 1.5x a 200-words-per-minute reading estimate, with a short minimum.
	var reading_seconds := clampf(float(words) * 0.45, 2.8, 14.0)
	dialogue_tween = create_tween()
	dialogue_tween.tween_property(dialogue_panel, "modulate:a", 1.0, 0.22)
	dialogue_tween.tween_interval(reading_seconds)
	dialogue_tween.tween_property(dialogue_panel, "modulate:a", 0.0, 0.4)
	dialogue_tween.tween_callback(func(): dialogue_panel.visible = false)

func _build_pause_menu() -> void:
	pause_overlay = ColorRect.new()
	pause_overlay.name = "PauseOverlay"
	pause_overlay.color = Color(0.015, 0.025, 0.04, 0.82)
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.visible = false
	add_child(pause_overlay)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-180, -125)
	panel.size = Vector2(360, 250)
	panel.custom_minimum_size = Vector2(360, 250)
	pause_overlay.add_child(panel)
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

	pause_title = Label.new()
	pause_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_title.add_theme_font_size_override("font_size", 25)
	column.add_child(pause_title)

	var resume_button := Button.new()
	resume_button.custom_minimum_size.y = 42
	resume_button.pressed.connect(_toggle_pause)
	column.add_child(resume_button)
	resume_button.set_meta("localization_key", "resume")

	var language_row := HBoxContainer.new()
	column.add_child(language_row)
	var language_label := Label.new()
	language_row.add_child(language_label)
	language_label.set_meta("localization_key", "language")
	language_picker = OptionButton.new()
	language_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	language_picker.add_item("English", 0)
	language_picker.add_item("Tiếng Việt", 1)
	language_picker.item_selected.connect(_on_language_selected)
	language_row.add_child(language_picker)

	var pause_hint := Label.new()
	pause_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_hint.add_theme_font_size_override("font_size", 12)
	pause_hint.add_theme_color_override("font_color", Color("#aebbc3"))
	column.add_child(pause_hint)
	pause_hint.set_meta("localization_key", "pause_hint")
	_refresh_pause_text()

func _refresh_pause_text() -> void:
	if not is_instance_valid(pause_overlay):
		return
	pause_title.text = NexusLocale.text("pause_title")
	for node in _all_descendants(pause_overlay):
		if node is Button and node.has_meta("localization_key"):
			node.text = NexusLocale.text(str(node.get_meta("localization_key")))
		elif node is Label and node.has_meta("localization_key"):
			node.text = NexusLocale.text(str(node.get_meta("localization_key")))
	if is_instance_valid(language_picker):
		language_picker.select(0 if NexusLocale.get_language() == "en" else 1)

func _all_descendants(root: Node) -> Array[Node]:
	var found: Array[Node] = []
	for child in root.get_children():
		found.append(child)
		found.append_array(_all_descendants(child))
	return found

func _on_language_selected(index: int) -> void:
	NexusLocale.set_language("en" if index == 0 else "vi")
	_refresh_pause_text()
	show_dialogue("GUIDING LIGHT", NexusLocale.text("dialogue_greeting"))

func _toggle_pause() -> void:
	paused_by_menu = not paused_by_menu
	pause_overlay.visible = paused_by_menu
	get_tree().paused = paused_by_menu
	if paused_by_menu:
		_refresh_pause_text()

func _play_chapter_title() -> void:
	var chapter_label := Label.new()
	chapter_label.name = "ChapterTitle"
	chapter_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	chapter_label.offset_left = -260
	chapter_label.offset_top = -54
	chapter_label.offset_right = 260
	chapter_label.offset_bottom = 54
	chapter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	chapter_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	chapter_label.add_theme_color_override("font_color", Color("#f0e8d5"))
	chapter_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	chapter_label.add_theme_constant_override("shadow_offset_x", 2)
	chapter_label.add_theme_constant_override("shadow_offset_y", 2)
	chapter_label.add_theme_font_size_override("font_size", 24)
	chapter_label.text = NexusLocale.text("chapter_1") + "\n" + NexusLocale.text("chapter_1_name")
	chapter_label.modulate.a = 0.0
	add_child(chapter_label)
	var tween := create_tween()
	tween.tween_property(chapter_label, "modulate:a", 1.0, 0.8)
	tween.tween_interval(2.0)
	tween.tween_property(chapter_label, "modulate:a", 0.0, 0.8)
	tween.tween_callback(chapter_label.queue_free)

func show_message(message: String) -> void:
	message_label.text = message
	message_panel.visible = true

func update_stamina(current: float, maximum: float) -> void:
	stamina_bar.max_value = maximum
	stamina_bar.value = current
	stamina_label.text = NexusLocale.text("stamina") % [roundi(current), roundi(maximum)]

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_toggle_pause()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact") and message_panel.visible:
		message_panel.visible = false
