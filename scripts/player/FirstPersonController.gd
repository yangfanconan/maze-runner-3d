class_name FirstPersonController
extends CharacterBody3D

signal jumped
signal landed
signal moved(velocity: Vector3)

@export_group("Movement")
@export var walk_speed: float = 5.0
@export var sprint_speed: float = 8.0
@export var jump_velocity: float = 4.5
@export var gravity_multiplier: float = 1.0

@export_group("Mouse Look")
@export var mouse_sensitivity: float = 0.002
@export var max_look_angle: float = 89.0
@export var invert_y: bool = false

@export_group("Collision")
@export var collision_bounce: float = 0.3

@onready var camera: Camera3D = $Camera3D

var is_grounded: bool = true
var was_grounded: bool = true
var current_speed: float = 0.0
var vertical_velocity: float = 0.0
var look_rotation: Vector2 = Vector2.ZERO

const CELL_SIZE: float = 2.0

func _ready() -> void:
	call_deferred("_setup_camera")

func _setup_camera() -> void:
	if camera == null:
		camera = get_node_or_null("Camera3D")
	if camera == null:
		camera = Camera3D.new()
		camera.name = "Camera3D"
		add_child(camera)
		camera.position = Vector3(0, 0.7, 0)

func _physics_process(delta: float) -> void:
	if GameManager == null or GameManager.current_state != GameManager.GameState.PLAYING:
		return
	
	apply_gravity(delta)
	handle_movement(delta)
	handle_jump()
	
	was_grounded = is_grounded
	is_grounded = is_on_floor()
	
	if is_grounded and not was_grounded:
		emit_signal("landed")
	
	move_and_slide()

func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		vertical_velocity += -9.8 * gravity_multiplier * delta
	else:
		vertical_velocity = min(vertical_velocity, 0.0)

func handle_movement(_delta: float) -> void:
	var input_dir = Vector2.ZERO
	input_dir.x = Input.get_axis("move_left", "move_right")
	input_dir.y = Input.get_axis("move_forward", "move_backward")
	
	var speed = walk_speed
	if Input.is_action_pressed("sprint"):
		speed = sprint_speed
	
	current_speed = speed
	
	var direction = Vector3.ZERO
	direction.x = input_dir.x
	direction.z = input_dir.y
	
	direction = direction.rotated(Vector3.UP, look_rotation.x)
	
	velocity.x = direction.x * current_speed
	velocity.z = direction.z * current_speed
	velocity.y = vertical_velocity
	
	if direction.length_squared() > 0.01:
		emit_signal("moved", velocity)

func handle_jump() -> void:
	if is_on_floor() and Input.is_action_just_pressed("jump"):
		vertical_velocity = jump_velocity
		emit_signal("jumped")

func _input(event: InputEvent) -> void:
	if GameManager == null or GameManager.current_state != GameManager.GameState.PLAYING:
		return
	
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var delta = event.relative * mouse_sensitivity
		if invert_y:
			delta.y = -delta.y
		apply_look_delta(delta)
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		set_mouse_captured(true)
	elif event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			set_mouse_captured(false)

func apply_look_delta(delta: Vector2) -> void:
	look_rotation.x -= delta.x
	look_rotation.y -= delta.y
	
	look_rotation.y = clamp(look_rotation.y, deg_to_rad(-max_look_angle), deg_to_rad(max_look_angle))
	
	rotation.y = look_rotation.x
	if camera != null:
		camera.rotation.x = look_rotation.y

func get_forward_direction() -> Vector3:
	return -global_transform.basis.z

func get_right_direction() -> Vector3:
	return global_transform.basis.x

func teleport_to(position: Vector3) -> void:
	global_position = position
	velocity = Vector3.ZERO
	vertical_velocity = 0.0

func get_world_position() -> Vector3:
	return global_position

func get_maze_cell() -> Vector2i:
	var cell_x = int(round(global_position.x / CELL_SIZE))
	var cell_y = int(round(global_position.z / CELL_SIZE))
	return Vector2i(cell_x, cell_y)

func set_mouse_captured(captured: bool) -> void:
	if captured:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
