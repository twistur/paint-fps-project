class_name Level2Controller
extends Node

@export var level3_scene_path: String = "res://scenes/level_3.tscn"

@onready var _segments: Array[PaintableSurface] = [
	$"../World/CompassRose/SegNorth",
	$"../World/CompassRose/SegEast",
	$"../World/CompassRose/SegSouth",
	$"../World/CompassRose/SegWest",
]
@onready var _enemy_root: Node3D = $"../Enemies"
@onready var _miniboss_spawn: Marker3D = $"../World/MinibossSpawn"
@onready var _l3_key: Node3D = $"../World/L3_Key"

var _miniboss_spawned: bool = false
var _l3_key_dropped: bool = false
var _miniboss: Enemy = null
var _miniboss_shot_cooldown: float = 0.0


func _ready() -> void:
	for seg in _segments:
		if seg != null and not seg.color_updated.is_connected(_on_segment_updated):
			seg.color_updated.connect(_on_segment_updated)
	if _l3_key != null:
		_l3_key.visible = false
	_check_compass_completion()


func _on_segment_updated(_surface: PaintableSurface, _current_color: Global.PaintColor, _is_match: bool) -> void:
	_check_compass_completion()


func _check_compass_completion() -> void:
	if _miniboss_spawned:
		return
	for seg in _segments:
		if seg == null or not seg.is_target_matched():
			return
	_spawn_miniboss()


func _spawn_miniboss() -> void:
	_miniboss_spawned = true
	var enemy_scene: PackedScene = preload("res://scenes/enemy.tscn")
	var miniboss: Enemy = enemy_scene.instantiate() as Enemy
	if miniboss == null:
		return
	miniboss.name = "MiniBoss"
	miniboss.max_health = 240.0
	miniboss.health = 240.0
	miniboss.move_speed = 3.2
	miniboss.set_paint_color(Global.PaintColor.BLUE)
	if _miniboss_spawn != null:
		miniboss.global_position = _miniboss_spawn.global_position
	if _enemy_root != null:
		_enemy_root.add_child(miniboss)
	else:
		get_tree().current_scene.add_child(miniboss)
	_miniboss = miniboss
	miniboss.tree_exited.connect(_on_miniboss_tree_exited)


func _on_miniboss_tree_exited() -> void:
	_l3_key_dropped = true
	_miniboss = null
	if _l3_key != null:
		_l3_key.visible = true


func _process(delta: float) -> void:
	_update_miniboss_attack(delta)
	if not _l3_key_dropped:
		return
	var player: CharacterBody3D = get_tree().current_scene.get_node_or_null("Player")
	if player == null or _l3_key == null:
		return
	if player.global_position.distance_to(_l3_key.global_position) < 1.6:
		get_tree().change_scene_to_file(level3_scene_path)


func _update_miniboss_attack(delta: float) -> void:
	if _miniboss == null or not is_instance_valid(_miniboss):
		return
	var player: CharacterBody3D = get_tree().current_scene.get_node_or_null("Player")
	if player == null:
		return
	_miniboss_shot_cooldown -= delta
	if _miniboss_shot_cooldown > 0.0:
		return
	_miniboss_shot_cooldown = 1.6
	var to_player: Vector3 = player.global_position - _miniboss.global_position
	if to_player.length_squared() < 0.0001:
		return
	var projectile := PaintProjectile.new()
	var direction: Vector3 = to_player.normalized()
	projectile.global_position = _miniboss.global_position + Vector3(0, 1.0, 0) + direction * 0.6
	projectile.setup(direction, _miniboss.paint_color, _color_for_paint(_miniboss.paint_color), 6.0)
	projectile.speed = 8.0
	projectile.lifetime = 4.0
	projectile.shooter = _miniboss
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.16
	shape.shape = sphere
	projectile.add_child(shape)
	projectile.collision_layer = 8
	projectile.collision_mask = 5 # geometry + player body layer
	get_tree().current_scene.add_child(projectile)


func _color_for_paint(paint_color: Global.PaintColor) -> Color:
	match paint_color:
		Global.PaintColor.RED:
			return Color("#e53935")
		Global.PaintColor.YELLOW:
			return Color("#fdd835")
		Global.PaintColor.BLUE:
			return Color("#1e88e5")
		_:
			return Color.WHITE
