extends Node2D

@export var follow_distance: float = 105.0
@export var float_height: float = 48.0

var player: Node2D
var shown_hint := -1
var hint_label: Label

const HINTS := [
	{"x": 120.0, "text": "A / D  —  Di chuyển thử xem..."},
	{"x": 330.0, "text": "SPACE  —  Nhảy qua mỏm đá phía trước."},
	{"x": 640.0, "text": "Thử nhấn SPACE lần nữa khi đang ở trên không!"},
	{"x": 755.0, "text": "Có thứ gì đó phát sáng ở phía trước...  E để tương tác."}
]

func _ready() -> void:
	player = get_parent().get_node_or_null("Player")
	hint_label = Label.new()
	hint_label.name = "Hint"
	hint_label.position = Vector2(-92, -72)
	hint_label.size = Vector2(230, 42)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.add_theme_color_override("font_color", Color("#fff1c7"))
	hint_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	hint_label.add_theme_constant_override("shadow_offset_x", 2)
	hint_label.add_theme_constant_override("shadow_offset_y", 2)
	hint_label.add_theme_font_size_override("font_size", 12)
	add_child(hint_label)
	hint_label.text = ""
	set_process(true)

func _process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	var target := player.global_position + Vector2(follow_distance, -float_height)
	global_position = global_position.lerp(target, minf(delta * 2.8, 1.0))
	var next_hint := shown_hint
	for i in range(HINTS.size()):
		if player.global_position.x >= float(HINTS[i]["x"]):
			next_hint = i
	if next_hint != shown_hint:
		shown_hint = next_hint
		hint_label.text = str(HINTS[shown_hint]["text"])
		hint_label.modulate.a = 1.0
		var tween := create_tween()
		tween.tween_interval(4.0)
		tween.tween_property(hint_label, "modulate:a", 0.0, 0.8)
	queue_redraw()

func _draw() -> void:
	var pulse := 0.82 + 0.18 * sin(Time.get_ticks_msec() * 0.004)
	draw_circle(Vector2.ZERO, 15.0 * pulse, Color(0.35, 0.78, 1.0, 0.10))
	draw_circle(Vector2.ZERO, 9.0 * pulse, Color(0.38, 0.83, 1.0, 0.22))
	draw_circle(Vector2.ZERO, 4.8, Color(0.82, 0.96, 1.0, 0.96))
	draw_circle(Vector2(-1.2, -1.5), 2.0, Color.WHITE)
