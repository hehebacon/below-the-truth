extends Area2D

@export_multiline var message: String = "This terminal has no power."
@export var localization_key: String = ""

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud and hud.has_method("show_message"):
		hud.show_message(NexusLocale.text(localization_key) if not localization_key.is_empty() else message)
