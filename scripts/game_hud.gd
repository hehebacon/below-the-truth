extends CanvasLayer

@onready var message_panel: PanelContainer = $MessagePanel
@onready var message_label: Label = $MessagePanel/MessageLabel
@onready var stamina_bar: ProgressBar = $StaminaBar
@onready var stamina_label: Label = $StaminaBar/StaminaLabel
@onready var dash_label: Label = $DashCooldownLabel
@onready var area_label: Label = $AreaLabel

var dialogue_panel: PanelContainer
var dialogue_speaker: Label
var dialogue_text: Label
var dialogue_tween: Tween

func _ready() -> void:
	add_to_group("game_hud")
	message_panel.visible = false
	update_stamina(200.0, 200.0)
	update_dash(0.0, 10.0)
	_build_dialogue_box()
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
	# 1.5x a 200-words-per-minute reading estimate.
	var reading_seconds := clampf(float(words) * 0.45, 2.8, 14.0)
	dialogue_tween = create_tween()
	dialogue_tween.tween_property(dialogue_panel, "modulate:a", 1.0, 0.22)
	dialogue_tween.tween_interval(reading_seconds)
	dialogue_tween.tween_property(dialogue_panel, "modulate:a", 0.0, 0.4)
	dialogue_tween.tween_callback(func(): dialogue_panel.visible = false)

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


func update_dash(remaining: float, cooldown: float) -> void:
	if remaining <= 0.0:
		dash_label.text = "DASH  READY"
		dash_label.add_theme_color_override("font_color", Color("#8ee6b0"))
	else:
		dash_label.text = "DASH  %.1fs" % remaining
		dash_label.add_theme_color_override("font_color", Color("#f0c77c"))


func update_area(area_name: String, difficulty: int) -> void:
	area_label.text = "%s  |  %s" % [area_name, "★" .repeat(difficulty)]

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and message_panel.visible:
		message_panel.visible = false
