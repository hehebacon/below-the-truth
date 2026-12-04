extends CharacterBody2D
class_name NexusPlayer

@export var move_speed: float = 260.0
@export var jump_velocity: float = -430.0
@export var climb_speed: float = 170.0

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var nearby_ladders: Array[Area2D] = []
var nearby_interactables: Array[Area2D] = []
var is_climbing := false

@onready var body_visual: Polygon2D = $BodyVisual
@onready var prompt: Label = $Prompt

func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	var ladder := _get_active_ladder()

	if ladder and (Input.is_action_pressed("climb_up") or Input.is_action_pressed("climb_down")):
		is_climbing = true
	elif not ladder:
		is_climbing = false

	if is_climbing and ladder:
		velocity.x = direction * move_speed * 0.65
		velocity.y = Input.get_axis("climb_up", "climb_down") * climb_speed
		if Input.is_action_just_pressed("jump"):
			is_climbing = false
			velocity.y = jump_velocity
	else:
		if not is_on_floor():
			velocity.y += gravity * delta
		else:
			if Input.is_action_just_pressed("jump"):
				velocity.y = jump_velocity
		velocity.x = direction * move_speed

	if direction != 0:
		body_visual.scale.x = sign(direction)

	move_and_slide()
	_update_prompt()

	if Input.is_action_just_pressed("interact"):
		_interact()

func _get_active_ladder() -> Area2D:
	for ladder in nearby_ladders:
		if is_instance_valid(ladder):
			return ladder
	return null

func _interact() -> void:
	for target in nearby_interactables:
		if is_instance_valid(target) and target.has_method("interact"):
			target.interact()
			return

func _update_prompt() -> void:
	prompt.visible = not nearby_interactables.is_empty()
	if prompt.visible:
		prompt.text = "E  TƯƠNG TÁC"

func _on_ladder_detector_area_entered(area: Area2D) -> void:
	if area.is_in_group("ladders") and not nearby_ladders.has(area):
		nearby_ladders.append(area)

func _on_ladder_detector_area_exited(area: Area2D) -> void:
	nearby_ladders.erase(area)
	if nearby_ladders.is_empty():
		is_climbing = false

func _on_interaction_detector_area_entered(area: Area2D) -> void:
	if area.is_in_group("interactables") and not nearby_interactables.has(area):
		nearby_interactables.append(area)

func _on_interaction_detector_area_exited(area: Area2D) -> void:
	nearby_interactables.erase(area)
