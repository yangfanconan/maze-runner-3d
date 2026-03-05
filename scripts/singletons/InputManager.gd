extends Node

signal touch_joystick_input(direction: Vector2)
signal touch_look_input(delta: Vector2)

enum InputMode { KEYBOARD_MOUSE, TOUCH }

var current_input_mode: InputMode = InputMode.KEYBOARD_MOUSE
var is_mobile: bool = false
var look_sensitivity: float = 0.002
var invert_y: bool = false

func _ready() -> void:
	detect_platform()

func detect_platform() -> void:
	var os_name = OS.get_name()
	if os_name == "Android" or os_name == "iOS":
		is_mobile = true
		current_input_mode = InputMode.TOUCH
	else:
		is_mobile = false
		current_input_mode = InputMode.KEYBOARD_MOUSE

func get_movement_input() -> Vector2:
	var input_dir = Vector2.ZERO
	input_dir.x = Input.get_axis("move_left", "move_right")
	input_dir.y = Input.get_axis("move_forward", "move_backward")
	return input_dir

func get_look_delta(event: InputEvent) -> Vector2:
	if event is InputEventMouseMotion:
		var delta = event.relative * look_sensitivity
		if invert_y:
			delta.y = -delta.y
		return delta
	return Vector2.ZERO

func is_action_just_pressed(action: String) -> bool:
	return Input.is_action_just_pressed(action)

func is_action_pressed(action: String) -> bool:
	return Input.is_action_pressed(action)

func is_sprinting() -> bool:
	return is_action_pressed("sprint")

func is_jumping() -> bool:
	return is_action_just_pressed("jump")

func is_pausing() -> bool:
	return is_action_just_pressed("pause")

func set_sensitivity(value: float) -> void:
	look_sensitivity = clamp(value, 0.0005, 0.01)

func set_invert_y(value: bool) -> void:
	invert_y = value

func is_touch_mode() -> bool:
	return current_input_mode == InputMode.TOUCH
