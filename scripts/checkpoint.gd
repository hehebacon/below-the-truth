extends Area2D

var active := false

func _ready() -> void:
	add_to_group("interactables")
	add_to_group("checkpoints")


func interact() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player and player.has_method("activate_checkpoint"):
		player.activate_checkpoint(global_position + Vector2(-46, 10), self)


func set_active(value: bool) -> void:
	active = value
	var indicator := get_node_or_null("Indicator") as Polygon2D
	var glow := get_node_or_null("Glow") as Polygon2D
	if indicator:
		indicator.color = Color("#a8f4d0") if active else Color("#78949a")
	if glow:
		glow.color = Color(0.28, 1.0, 0.68, 0.28) if active else Color(0.25, 0.85, 0.95, 0.12)
