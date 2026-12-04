extends CanvasLayer

@onready var message_panel: PanelContainer = $MessagePanel
@onready var message_label: Label = $MessagePanel/MessageLabel
@onready var stamina_bar: ProgressBar = $StaminaBar
@onready var stamina_label: Label = $StaminaBar/StaminaLabel

func _ready() -> void:
	add_to_group("game_hud")
	message_panel.visible = false
	update_stamina(200.0, 200.0)

func show_message(message: String) -> void:
	message_label.text = message
	message_panel.visible = true

func update_stamina(current: float, maximum: float) -> void:
	stamina_bar.max_value = maximum
	stamina_bar.value = current
	stamina_label.text = "STAMINA  %d / %d" % [roundi(current), roundi(maximum)]

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and message_panel.visible:
		message_panel.visible = false
