extends CharacterBody2D
class_name NexusPlayer

@export var move_speed: float = 130.0
@export var run_speed: float = 290.0
@export var crouch_speed: float = 37.5
@export var jump_velocity: float = -480.0
@export var climb_speed: float = 85.0
@export_range(1, 5) var max_jumps: int = 2

# Camera framing can be tuned per character without changing movement code.
@export var camera_offset: Vector2 = Vector2(0, -80)
@export var camera_zoom: Vector2 = Vector2.ONE
@export var camera_smoothing_speed: float = 5.0

@export var max_stamina: float = 200.0
@export var stamina_drain: float = 50.0
@export var stamina_regen_amount: float = 5.0
@export var stamina_regen_interval: float = 0.2
@export var stamina_empty_delay: float = 3.0

@export var dash_speed: float = 760.0
@export var dash_duration: float = 0.22
@export var dash_cooldown: float = 10.0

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

var dash_direction := Vector2.RIGHT
var dash_aim_direction := Vector2.RIGHT
var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0

var checkpoint_position: Vector2 = Vector2.ZERO

@onready var body_visual: Polygon2D = $BodyVisual
@onready var body_collision: CollisionShape2D = $CollisionShape2D
@onready var prompt: Label = $Prompt
@onready var dash_hitbox: Area2D = $DashHitbox

func _ready() -> void:
	add_to_group("player")
	checkpoint_position = global_position
	var camera := get_node_or_null("Camera2D") as Camera2D
	if camera:
		camera.offset = camera_offset
		camera.zoom = camera_zoom
		camera.position_smoothing_speed = camera_smoothing_speed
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
	_update_dash_timers(delta)
	_update_dash_hitbox()
	_update_dash_hud()

	if Input.is_action_just_pressed("dash") and dash_cooldown_timer <= 0.0 and not is_climbing and not is_crouching:
		_start_dash()

	if dash_timer > 0.0:
		velocity = dash_direction * dash_speed
		move_and_slide()
		_update_prompt()
		return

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


func activate_checkpoint(spawn_position: Vector2, checkpoint: Node) -> void:
	checkpoint_position = spawn_position
	for item in get_tree().get_nodes_in_group("checkpoints"):
		if item.has_method("set_active"):
			item.set_active(item == checkpoint)
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud and hud.has_method("show_message"):
		hud.show_message("CHECKPOINT ACTIVATED")


func respawn_at_checkpoint() -> void:
	global_position = checkpoint_position
	velocity = Vector2.ZERO
	dash_timer = 0.0
	dash_hitbox.monitoring = false
	is_climbing = false
	is_crouching = false
	jumps_used = 0


func _start_dash() -> void:
	var aim := get_global_mouse_position() - global_position
	if aim.length_squared() < 1.0:
		aim = Vector2.RIGHT * body_visual.scale.x
	dash_direction = aim.normalized()
	dash_aim_direction = dash_direction
	dash_timer = dash_duration
	dash_cooldown_timer = dash_cooldown
	is_climbing = false
	velocity = dash_direction * dash_speed
	if absf(dash_direction.x) > 0.01:
		body_visual.scale.x = sign(dash_direction.x)
	dash_hitbox.monitoring = true
	_update_dash_hitbox()

func _update_dash_timers(delta: float) -> void:
	dash_cooldown_timer = maxf(0.0, dash_cooldown_timer - delta)
	if dash_timer > 0.0:
		dash_timer = maxf(0.0, dash_timer - delta)
		if dash_timer <= 0.0:
			dash_hitbox.monitoring = false

func _update_dash_hitbox() -> void:
	var aim := get_global_mouse_position() - global_position
	if aim.length_squared() > 1.0:
		dash_aim_direction = aim.normalized()
	dash_hitbox.position = dash_aim_direction * 42.0
	dash_hitbox.rotation = dash_aim_direction.angle()


func _update_dash_hud() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud and hud.has_method("update_dash"):
		hud.update_dash(dash_cooldown_timer, dash_cooldown)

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
		prompt.text = NexusLocale.text("interact")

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
