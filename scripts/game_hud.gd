extends CanvasLayer

@onready var message_panel: PanelContainer = $MessagePanel
@onready var message_label: Label = $MessagePanel/MessageLabel
@onready var stamina_bar: ProgressBar = $StaminaBar
@onready var stamina_label: Label = $StaminaBar/StaminaLabel

func _ready() -> void:
	add_to_group("game_hud")
	message_panel.visible = false
	update_stamina(200.0, 200.0)
	_play_chapter_title()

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
	chapter_label.text = "CHAPTER 1\\nTHE DESCENT"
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
	stamina_label.text = "STAMINA  %d / %d" % [roundi(current), roundi(maximum)]

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and message_panel.visible:
		message_panel.visible = false
