extends CharacterBody3D

@export var move_speed: float = 9.0
@export var mouse_sensitivity: float = 0.0022
@export var invert_mouse_y: bool = false
@export var jump_velocity: float = 4.8

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))

@onready var _yaw: Node3D = $CameraYaw
@onready var _pitch: Node3D = $CameraYaw/CameraPitch
@onready var _pause_overlay: Control = get_node("../UI/PauseOverlay")

var _paused: bool = false
var _mouse_captured: bool = true


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_pause_overlay.hide()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_toggle_pause()
		get_viewport().set_input_as_handled()
		return
	if _paused:
		return
	if event is InputEventMouseMotion and _mouse_captured:
		var motion: InputEventMouseMotion = event as InputEventMouseMotion
		var invert: float = -1.0 if invert_mouse_y else 1.0
		var dy: float = motion.relative.y * mouse_sensitivity * invert
		_yaw.rotate_y(-motion.relative.x * mouse_sensitivity)
		_pitch.rotate_x(-dy)
		var limit: float = deg_to_rad(89.0)
		_pitch.rotation.x = clampf(_pitch.rotation.x, -limit, limit)


func _physics_process(delta: float) -> void:
	if _paused:
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump_velocity
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var wish: Vector3 = (_yaw.global_transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	if wish.length_squared() > 0.0001:
		velocity.x = wish.x * move_speed
		velocity.z = wish.z * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta * 8.0)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * delta * 8.0)
	move_and_slide()


func _toggle_pause() -> void:
	_paused = not _paused
	if _paused:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_pause_overlay.show()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		_pause_overlay.hide()


func is_paused() -> bool:
	return _paused
