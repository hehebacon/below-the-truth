extends Area2D

@export_multiline var message: String = "Thiết bị đầu cuối không có nguồn điện."

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud and hud.has_method("show_message"):
		hud.show_message(message)
