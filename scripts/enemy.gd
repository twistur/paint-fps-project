class_name Enemy
extends CharacterBody3D

@export var max_health: float = 100.0
@export var paint_color: Global.PaintColor = Global.PaintColor.RED
@export var move_speed: float = 2.5
@export var detection_range: float = 18.0

var health: float = 0.0
var enemy_state: Global.EnemyState = Global.EnemyState.IDLE
var _player: CharacterBody3D = null


func _ready() -> void:
	health = max_health
	add_to_group("enemies")
	_apply_visual_color()
	_player = _find_player()


func _physics_process(_delta: float) -> void:
	if _is_debug_enemy_freeze_enabled():
		enemy_state = Global.EnemyState.IDLE
		velocity = Vector3.ZERO
		move_and_slide()
		return

	if _player == null or not is_instance_valid(_player):
		_player = _find_player()
	if _player == null:
		enemy_state = Global.EnemyState.IDLE
		velocity = Vector3.ZERO
		move_and_slide()
		return

	var to_player: Vector3 = _player.global_position - global_position
	var distance: float = to_player.length()
	if distance > detection_range:
		enemy_state = Global.EnemyState.IDLE
		velocity = Vector3.ZERO
		move_and_slide()
		return

	var player_color: Global.PaintColor = _get_player_paint_color()
	var vulnerable: bool = _is_strong_against(player_color, paint_color)
	var dir: Vector3 = Vector3.ZERO
	if distance > 0.001:
		dir = to_player / distance

	if vulnerable:
		enemy_state = Global.EnemyState.FLEE
		velocity = Vector3(-dir.x * move_speed, velocity.y, -dir.z * move_speed)
	else:
		enemy_state = Global.EnemyState.CHASE
		velocity = Vector3(dir.x * move_speed, velocity.y, dir.z * move_speed)
	move_and_slide()


func take_damage(amount: float, incoming_color: Global.PaintColor) -> void:
	var multiplier: float = _get_rps_multiplier(incoming_color, paint_color)
	var final_damage: float = amount * multiplier
	health = maxf(0.0, health - final_damage)
	if health <= 0.0:
		queue_free()


func set_paint_color(new_color: Global.PaintColor) -> void:
	paint_color = new_color
	_apply_visual_color()


func _apply_visual_color() -> void:
	var body_mesh: MeshInstance3D = get_node_or_null("BodyMesh")
	if body_mesh == null:
		return
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = _get_display_color()
	body_mesh.material_override = mat


func _get_display_color() -> Color:
	match paint_color:
		Global.PaintColor.RED:
			return Color("#e53935")
		Global.PaintColor.YELLOW:
			return Color("#fdd835")
		Global.PaintColor.BLUE:
			return Color("#1e88e5")
		_:
			return Color("#9e9e9e")


func _get_rps_multiplier(attacker: Global.PaintColor, defender: Global.PaintColor) -> float:
	if attacker == Global.PaintColor.NONE or defender == Global.PaintColor.NONE:
		return 1.0
	if attacker == defender:
		return 1.0

	match attacker:
		Global.PaintColor.YELLOW:
			if defender == Global.PaintColor.BLUE:
				return 2.0
			if defender == Global.PaintColor.RED:
				return 0.5
		Global.PaintColor.BLUE:
			if defender == Global.PaintColor.RED:
				return 2.0
			if defender == Global.PaintColor.YELLOW:
				return 0.5
		Global.PaintColor.RED:
			if defender == Global.PaintColor.YELLOW:
				return 2.0
			if defender == Global.PaintColor.BLUE:
				return 0.5

	return 1.0


func _find_player() -> CharacterBody3D:
	var root: Node = get_tree().current_scene
	if root == null:
		return null
	var p: Node = root.get_node_or_null("Player")
	if p is CharacterBody3D:
		return p as CharacterBody3D
	return null


func _get_player_paint_color() -> Global.PaintColor:
	if _player == null:
		return Global.PaintColor.NONE
	var gun: Node = _player.get_node_or_null("CameraYaw/CameraPitch/Camera3D/PaintGun")
	if gun != null and gun.has_method("get_active_paint_enum"):
		var c: Variant = gun.call("get_active_paint_enum")
		return c as Global.PaintColor
	return Global.PaintColor.NONE


func _is_strong_against(attacker: Global.PaintColor, defender: Global.PaintColor) -> bool:
	return _get_rps_multiplier(attacker, defender) > 1.0


func _is_debug_enemy_freeze_enabled() -> bool:
	var input_singleton: Node = get_node_or_null("/root/GameInput")
	if input_singleton == null:
		return false
	return bool(input_singleton.get("debug_freeze_enemies"))
