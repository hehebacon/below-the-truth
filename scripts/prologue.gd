extends Node2D

var has_fallen := false
var ground_collapsed := false
@onready var player: CharacterBody2D = $Player
@onready var intro_text: Label = $CanvasLayer/IntroText

func _ready() -> void:
	$FallTrigger.body_entered.connect(_on_fall_trigger_body_entered)
	$CollapseTrigger.body_entered.connect(_on_collapse_trigger_body_entered)
	intro_text.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(intro_text, "modulate:a", 1.0, 1.4)
	tween.tween_interval(3.0)
	tween.tween_property(intro_text, "modulate:a", 0.0, 1.0)

func _on_collapse_trigger_body_entered(body: Node2D) -> void:
	if ground_collapsed or body != player:
		return
	ground_collapsed = true
	intro_text.text = "Mặt đất nứt ra dưới chân bạn!"
	intro_text.modulate.a = 1.0
	$Trail.queue_free()

func _on_fall_trigger_body_entered(body: Node2D) -> void:
	if has_fallen or body != player:
		return
	has_fallen = true
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO
	intro_text.text = "Mặt đất rung chuyển...!"
	intro_text.modulate.a = 1.0
	await get_tree().create_timer(1.0).timeout
	intro_text.text = "Bạn đang rơi xuống một nơi không có trên bản đồ."
	await get_tree().create_timer(1.2).timeout
	var fade := ColorRect.new()
	fade.color = Color.BLACK
	fade.modulate.a = 0.0
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$CanvasLayer.add_child(fade)
	var fade_tween := create_tween()
	fade_tween.tween_property(fade, "modulate:a", 1.0, 0.8)
	await fade_tween.finished
	get_tree().change_scene_to_file("res://scenes/main.tscn")
