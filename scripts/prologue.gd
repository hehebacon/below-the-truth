extends Node2D

var has_fallen := false
var ground_collapsed := false
var cutscene_running := false

@onready var player: CharacterBody2D = $Player
@onready var intro_text: Label = $CanvasLayer/IntroText

func _ready() -> void:
	$FallTrigger.body_entered.connect(_on_fall_trigger_body_entered)
	$CollapseTrigger.body_entered.connect(_on_collapse_trigger_body_entered)
	intro_text.modulate.a = 0.0
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera:
		camera.limit_left = -150
		camera.limit_right = 820
		camera.limit_top = -100
		camera.limit_bottom = 900


func _on_collapse_trigger_body_entered(body: Node2D) -> void:
	if ground_collapsed or body != player:
		return
	ground_collapsed = true
	cutscene_running = true
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO

	intro_text.text = "Something is wrong..."
	intro_text.modulate.a = 1.0
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera:
		var original_offset := camera.offset
		var camera_tween := create_tween()
		camera_tween.tween_property(camera, "offset", original_offset + Vector2(0, -9), 0.12)
		camera_tween.tween_property(camera, "offset", original_offset + Vector2(0, 5), 0.10)
		camera_tween.tween_property(camera, "offset", original_offset, 0.14)

	await get_tree().create_timer(0.9).timeout
	_create_ground_cracks()
	var visual := player.get_node_or_null("BodyVisual") as Polygon2D
	if visual:
		var reaction := create_tween()
		reaction.tween_property(visual, "rotation", -0.16, 0.18)
		reaction.tween_property(visual, "rotation", 0.10, 0.16)
		reaction.tween_property(visual, "rotation", 0.0, 0.12)
	await get_tree().create_timer(0.55).timeout

	$TrailCenter.queue_free()
	intro_text.modulate.a = 0.0
	player.set_physics_process(true)
	cutscene_running = false


func _create_ground_cracks() -> void:
	var crack_center := player.global_position
	var crack_paths := [
		PackedVector2Array([Vector2(-4, 0), Vector2(-19, 7), Vector2(-31, 18), Vector2(-48, 22)]),
		PackedVector2Array([Vector2(3, 0), Vector2(16, 8), Vector2(24, 19), Vector2(42, 25)]),
		PackedVector2Array([Vector2(0, 2), Vector2(-5, 15), Vector2(-2, 27)])
	]
	for i in range(crack_paths.size()):
		var crack := Line2D.new()
		crack.name = "GroundCrack_%d" % i
		crack.points = crack_paths[i]
		crack.position = crack_center + Vector2(0, 25)
		crack.width = 3.0
		crack.default_color = Color("#242522")
		crack.z_index = 5
		add_child(crack)


func _on_fall_trigger_body_entered(body: Node2D) -> void:
	if has_fallen or body != player:
		return
	has_fallen = true
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO

	var fade := ColorRect.new()
	fade.color = Color.BLACK
	fade.modulate.a = 0.0
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$CanvasLayer.add_child(fade)
	var fade_tween := create_tween()
	fade_tween.tween_property(fade, "modulate:a", 1.0, 0.65)
	await fade_tween.finished
	get_tree().change_scene_to_file("res://scenes/main.tscn")
