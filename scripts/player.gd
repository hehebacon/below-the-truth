extends CharacterBody2D
class_name NexusPlayer

@export var move_speed: float = 220.0
@export var run_speed: float = 520.0
@export var crouch_speed: float = 75.0
@export var jump_velocity: float = -430.0
@export var climb_speed: float = 170.0
@export_range(1, 5) var max_jumps: int = 2

@export var max_stamina: float = 200.0
@export var stamina_drain: float = 50.0
@export var stamina_regen_amount: float = 5.0
@export var stamina_regen_interval: float = 0.2
@export var stamina_empty_delay: float = 3.0

const STANDING_SIZE := Vector2(28.0, 54.0)
const CROUCH_SIZE := Vector2(28.0, 32.0)

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var nearby_ladders: Array[Area2D] = []
var nearby_interactables: Array[Area2D] = []
var is_climbing := false
var is_crouching := false
var jumps_used := 0

var stamina: float = 200.0
var stamina_empty_timer: float = 0.0
var stamina_regen_timer: float = 0.0
var stamina_was_empty := false

@onready var body_visual: Polygon2D = $BodyVisual
@onready var body_collision: CollisionShape2D = $CollisionShape2D
@onready var prompt: Label = $Prompt

func _ready() -> void:
	stamina = max_stamina
	_update_stamina_hud()

func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("move_left", "move_right")
	var ladder := _get_active_ladder()

	if is_on_floor():
		jumps_used = 0

	if ladder and (Input.is_action_pressed("climb_up") or Input.is_action_pressed("climb_down")):
		is_climbing = true
	elif not ladder:
		is_climbing = false

	is_crouching = Input.is_action_pressed("crouch") and is_on_floor() and not is_climbing
	_update_stance()
	_update_stamina(delta)

	if is_climbing and ladder:
		velocity.x = direction * move_speed * 0.65
		velocity.y = Input.get_axis("climb_up", "climb_down") * climb_speed
		if Input.is_action_just_pressed("jump") and not is_crouching:
			is_climbing = false
			velocity.y = jump_velocity
			jumps_used = 1
	else:
		if not is_on_floor():
			velocity.y += gravity * delta

		if Input.is_action_just_pressed("jump") and not is_crouching and jumps_used < max_jumps:
			velocity.y = jump_velocity
			jumps_used += 1

		var horizontal_speed := move_speed
		if is_crouching:
			horizontal_speed = crouch_speed
		elif Input.is_action_pressed("run") and stamina > 0.0:
			horizontal_speed = run_speed
		velocity.x = direction * horizontal_speed

	if direction != 0:
		body_visual.scale.x = sign(direction)

	move_and_slide()
	_update_prompt()

	if Input.is_action_just_pressed("interact"):
		_interact()

func _update_stamina(delta: float) -> void:
	var wants_to_run := Input.is_action_pressed("run")
	var can_run := not is_crouching and not is_climbing

	if wants_to_run and can_run and stamina > 0.0:
		stamina = maxf(0.0, stamina - stamina_drain * delta)
		stamina_regen_timer = 0.0

		if stamina <= 0.0:
			stamina_was_empty = true
			stamina_empty_timer = 0.0
	elif stamina_was_empty:
		if wants_to_run:
			stamina_empty_timer = 0.0
		else:
			stamina_empty_timer += delta
			if stamina_empty_timer >= stamina_empty_delay:
				stamina_was_empty = false
				stamina_empty_timer = 0.0
				stamina_regen_timer = 0.0
	else:
		stamina_regen_timer += delta
		if stamina_regen_timer >= stamina_regen_interval:
			stamina = minf(max_stamina, stamina + stamina_regen_amount)
			stamina_regen_timer -= stamina_regen_interval

	_update_stamina_hud()

func _update_stamina_hud() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud and hud.has_method("update_stamina"):
		hud.update_stamina(stamina, max_stamina)

func _update_stance() -> void:
	var rectangle := body_collision.shape as RectangleShape2D
	if is_crouching:
		rectangle.size = CROUCH_SIZE
		body_collision.position.y = (STANDING_SIZE.y - CROUCH_SIZE.y) * 0.5
		body_visual.scale.y = 0.62
		body_visual.position.y = 10.0
	else:
		rectangle.size = STANDING_SIZE
		body_collision.position.y = 0.0
		body_visual.scale.y = 1.0
		body_visual.position.y = 0.0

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
