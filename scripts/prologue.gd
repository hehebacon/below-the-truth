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
		camera.limit_right = 1370
		camera.limit_top = -100
		camera.limit_bottom = 900


func _on_collapse_trigger_body_entered(body: Node2D) -> void:
	if ground_collapsed or body != player:
		return
	ground_collapsed = true
	cutscene_running = true
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO

	# The character senses something, stops, and listens before the ground gives way.
	await _show_caption(NexusLocale.text("prologue_sense"), 1.35)
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera:
		var original_offset := camera.offset
		var look_tween := create_tween()
		look_tween.tween_property(camera, "offset", original_offset + Vector2(0, -13), 0.35)
		look_tween.tween_interval(0.35)
		look_tween.tween_property(camera, "offset", original_offset, 0.35)

	# A small body movement reads as the character bracing and reaching toward the ground.
	var visual := player.get_node_or_null("BodyVisual") as Polygon2D
	if visual:
		var original_position := visual.position
		var brace := create_tween()
		brace.tween_property(visual, "position", original_position + Vector2(0, 8), 0.22)
		brace.parallel().tween_property(visual, "rotation", -0.12, 0.22)
		brace.tween_property(visual, "position", original_position + Vector2(3, 12), 0.28)
		brace.parallel().tween_property(visual, "rotation", 0.10, 0.28)
		brace.tween_property(visual, "position", original_position, 0.18)
		brace.parallel().tween_property(visual, "rotation", 0.0, 0.18)
	await get_tree().create_timer(0.25).timeout

	# Two distinct fracture pulses spread from beneath the character's feet.
	_create_ground_cracks(1.0)
	await _shake_camera(camera, 5.0)
	await get_tree().create_timer(0.32).timeout
	_create_ground_cracks(1.65)
	await _shake_camera(camera, 11.0)
	await get_tree().create_timer(0.25).timeout

	# Remove the supporting trail only after the cutscene has finished.
	$TrailRight.queue_free()
	if visual:
		var fall_pose := create_tween()
		fall_pose.tween_property(visual, "rotation", 0.22, 0.12)
		fall_pose.parallel().tween_property(visual, "position:y", 8.0, 0.12)
	intro_text.modulate.a = 0.0
	player.set_physics_process(true)
	cutscene_running = false


func _show_caption(caption: String, duration: float) -> void:
	intro_text.text = caption
	intro_text.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(intro_text, "modulate:a", 1.0, 0.25)
	tween.tween_interval(duration)
	tween.tween_property(intro_text, "modulate:a", 0.0, 0.35)
	await tween.finished


func _shake_camera(camera: Camera2D, strength: float) -> void:
	if camera == null:
		return
	var original_offset := camera.offset
	var shake := create_tween()
	shake.tween_property(camera, "offset", original_offset + Vector2(-strength, -strength), 0.06)
	shake.tween_property(camera, "offset", original_offset + Vector2(strength, strength * 0.4), 0.07)
	shake.tween_property(camera, "offset", original_offset + Vector2(-strength * 0.45, strength * 0.2), 0.06)
	shake.tween_property(camera, "offset", original_offset, 0.09)
	await shake.finished


func _create_ground_cracks(spread: float) -> void:
	var crack_center := player.global_position + Vector2(0, 25)
	var crack_paths := [
		PackedVector2Array([Vector2(-4, 0), Vector2(-19, 7), Vector2(-31, 18), Vector2(-48, 22)]),
		PackedVector2Array([Vector2(3, 0), Vector2(16, 8), Vector2(24, 19), Vector2(42, 25)]),
		PackedVector2Array([Vector2(0, 2), Vector2(-5, 15), Vector2(-2, 27)])
	]
	for i in range(crack_paths.size()):
		var crack := Line2D.new()
		crack.name = "GroundCrack_%d_%d" % [int(spread * 10.0), i]
		var expanded := PackedVector2Array()
		for point in crack_paths[i]:
			expanded.append(point * spread)
		crack.points = expanded
		crack.position = crack_center
		crack.width = 3.0 if spread < 1.5 else 4.0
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
