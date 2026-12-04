extends Node2D

@export var follow_distance: float = 105.0
@export var float_height: float = 48.0

var player: Node2D
var shown_hint := -1
var speech_layer: CanvasLayer
var speech_panel: PanelContainer
var speech_label: Label
var speech_timer := 0.0

const HINTS := [
	{"x": 220.0, "key": "hint_move"},
	{"x": 330.0, "key": "hint_jump"},
	{"x": 640.0, "key": "hint_double_jump"},
	{"x": 755.0, "key": "hint_interact"}
]

func _ready() -> void:
	player = get_parent().get_node_or_null("Player")
	_build_speech_bubble()
	_show_hint("dialogue_greeting")
	set_process(true)

func _build_speech_bubble() -> void:
	speech_layer = CanvasLayer.new()
	speech_layer.name = "SpeechBubbleLayer"
	speech_layer.layer = 5
	add_child(speech_layer)

	speech_panel = PanelContainer.new()
	speech_panel.name = "SpeechBubble"
	speech_panel.position = Vector2.ZERO
	speech_panel.size = Vector2(440, 112)
	speech_panel.custom_minimum_size = Vector2(440, 112)
	speech_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.045, 0.065, 0.94)
	style.border_color = Color(0.38, 0.78, 0.9, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(9)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	speech_panel.add_theme_stylebox_override("panel", style)
	speech_label = Label.new()
	speech_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	speech_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	speech_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	speech_label.add_theme_color_override("font_color", Color("#ffffff"))
	speech_label.add_theme_color_override("font_outline_color", Color("#071018"))
	speech_label.add_theme_constant_override("outline_size", 4)
	speech_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	speech_label.add_theme_constant_override("shadow_offset_x", 2)
	speech_label.add_theme_constant_override("shadow_offset_y", 2)
	speech_label.add_theme_font_size_override("font_size", 20)
	speech_panel.add_child(speech_label)
	speech_layer.add_child(speech_panel)
	speech_panel.visible = false

func _show_hint(key: String) -> void:
	speech_label.text = NexusLocale.text(key)
	speech_panel.visible = true
	var words := speech_label.text.split(" ", false).size()
	speech_timer = clampf(float(words) * 0.45, 2.8, 10.0)

func _process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	var target := player.global_position + Vector2(follow_distance, -float_height)
	global_position = global_position.lerp(target, minf(delta * 2.8, 1.0))
	# Keep dialogue in screen space so Camera2D chunk zoom never scales the font.
	var camera := get_viewport().get_camera_2d()
	if camera and speech_panel:
		var screen_position: Vector2 = get_viewport().get_canvas_transform() * global_position
		speech_panel.position = screen_position + Vector2(-220.0, -168.0)
	if speech_panel.visible:
		speech_timer -= delta
		if speech_timer <= 0.0:
			speech_panel.visible = false
	var next_hint := shown_hint
	for i in range(HINTS.size()):
		if player.global_position.x >= float(HINTS[i]["x"]):
			next_hint = i
	if next_hint != shown_hint:
		shown_hint = next_hint
		_show_hint(str(HINTS[shown_hint]["key"]))
	queue_redraw()

func _draw() -> void:
	var pulse := 0.82 + 0.18 * sin(Time.get_ticks_msec() * 0.004)
	draw_circle(Vector2.ZERO, 15.0 * pulse, Color(0.35, 0.78, 1.0, 0.10))
	draw_circle(Vector2.ZERO, 9.0 * pulse, Color(0.38, 0.83, 1.0, 0.22))
	draw_circle(Vector2.ZERO, 4.8, Color(0.82, 0.96, 1.0, 0.96))
	draw_circle(Vector2(-1.2, -1.5), 2.0, Color.WHITE)
