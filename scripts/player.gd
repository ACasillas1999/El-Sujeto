extends CharacterBody2D

@export var speed := 220.0
@export var acceleration := 1400.0
@export var friction := 1400.0

const ACTION_LEFT := "move_left"
const ACTION_RIGHT := "move_right"
const ACTION_UP := "move_up"
const ACTION_DOWN := "move_down"

@onready var camera: Camera2D = $Camera2D

var bob_phase := 0.0
var idle_phase := 0.0

func _ready() -> void:
	# Ensure input actions exist even if the project Input Map is empty.
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	_ensure_action(ACTION_LEFT, [KEY_LEFT, KEY_A])
	_ensure_action(ACTION_RIGHT, [KEY_RIGHT, KEY_D])
	_ensure_action(ACTION_UP, [KEY_UP, KEY_W])
	_ensure_action(ACTION_DOWN, [KEY_DOWN, KEY_S])
	# Recover from stale scene overrides that might zero these out.
	if speed <= 0.0:
		speed = 220.0
	if acceleration <= 0.0:
		acceleration = 1400.0
	if friction <= 0.0:
		friction = 1400.0

func _ensure_action(action_name: String, keycodes: Array[Key]) -> void:
	if InputMap.has_action(action_name):
		return
	InputMap.add_action(action_name)
	for code in keycodes:
		var ev := InputEventKey.new()
		ev.keycode = code as Key
		ev.physical_keycode = code as Key
		InputMap.action_add_event(action_name, ev)

func _physics_process(delta: float) -> void:
	var action_vector := _get_action_vector()
	var direct_vector := _get_direct_vector()
	var input_vector := _merge_input_vectors(action_vector, direct_vector)

	if input_vector != Vector2.ZERO:
		velocity = velocity.move_toward(input_vector * speed, acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)

	move_and_slide()
	_update_camera_motion(delta, input_vector)

func _get_action_vector() -> Vector2:
	return Vector2(
		Input.get_action_strength(ACTION_RIGHT) - Input.get_action_strength(ACTION_LEFT),
		Input.get_action_strength(ACTION_DOWN) - Input.get_action_strength(ACTION_UP)
	)

func _get_direct_vector() -> Vector2:
	var x := 0.0
	var y := 0.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		x += 1.0
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		x -= 1.0
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		y += 1.0
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		y -= 1.0
	return Vector2(x, y)

func _merge_input_vectors(action_vector: Vector2, direct_vector: Vector2) -> Vector2:
	# InputMap first (for rebinds), with a direct-key fallback.
	if action_vector != Vector2.ZERO:
		return action_vector.normalized()
	if direct_vector != Vector2.ZERO:
		return direct_vector.normalized()
	return Vector2.ZERO

func _update_camera_motion(delta: float, input_vector: Vector2) -> void:
	if not camera:
		return
	idle_phase += delta
	var movement_ratio := velocity.length() / maxf(1.0, speed)
	var target_offset := Vector2.ZERO
	if movement_ratio > 0.05:
		bob_phase += delta * (6.0 + movement_ratio * 8.0)
		target_offset.x = sin(bob_phase * 0.55) * 1.8
		target_offset.y = absf(cos(bob_phase)) * 2.5
	else:
		target_offset.x = cos(idle_phase * 0.7) * 0.5
		target_offset.y = sin(idle_phase * 1.2) * 0.7
	if input_vector != Vector2.ZERO:
		target_offset += input_vector * 7.5
	camera.offset = camera.offset.lerp(target_offset, minf(1.0, delta * 6.5))
