extends Node2D

@export var follow_distance: float = 105.0
@export var float_height: float = 48.0

var player: Node2D
var shown_hint := -1
var hint_label: Label

const HINTS := [
	{"x": 120.0, "key": "hint_move"},
	{"x": 330.0, "key": "hint_jump"},
	{"x": 640.0, "key": "hint_double_jump"},
	{"x": 755.0, "key": "hint_interact"}
]

func _ready() -> void:
	player = get_parent().get_node_or_null("Player")
	hint_label = Label.new()
	hint_label.name = "Hint"
	hint_label.visible = false
	add_child(hint_label)
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud and hud.has_method("show_dialogue"):
		hud.show_dialogue("GUIDING LIGHT", NexusLocale.text("dialogue_greeting"))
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
		var hud := get_tree().get_first_node_in_group("game_hud")
		if hud and hud.has_method("show_dialogue"):
			hud.show_dialogue("GUIDING LIGHT", NexusLocale.text(str(HINTS[shown_hint]["key"])))
	queue_redraw()

func _draw() -> void:
	var pulse := 0.82 + 0.18 * sin(Time.get_ticks_msec() * 0.004)
	draw_circle(Vector2.ZERO, 15.0 * pulse, Color(0.35, 0.78, 1.0, 0.10))
	draw_circle(Vector2.ZERO, 9.0 * pulse, Color(0.38, 0.83, 1.0, 0.22))
	draw_circle(Vector2.ZERO, 4.8, Color(0.82, 0.96, 1.0, 0.96))
	draw_circle(Vector2(-1.2, -1.5), 2.0, Color.WHITE)
