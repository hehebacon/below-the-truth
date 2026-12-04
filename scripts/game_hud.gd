extends CanvasLayer

@onready var message_panel: PanelContainer = $MessagePanel
@onready var message_label: Label = $MessagePanel/MessageLabel

func _ready() -> void:
	add_to_group("game_hud")
	message_panel.visible = false

func show_message(message: String) -> void:
	message_label.text = message
	message_panel.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and message_panel.visible:
		message_panel.visible = false
