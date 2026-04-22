class_name PaintProjectile
extends Area3D

@export var speed: float = 34.0
@export var lifetime: float = 1.8
@export var damage: float = 10.0
@export var paint_color: Global.PaintColor = Global.PaintColor.NONE
@export var color: Color = Color.WHITE

var _direction: Vector3 = Vector3.FORWARD
var _life_left: float = 0.0
var shooter: Node = null


func _ready() -> void:
	monitoring = true
	monitorable = true
	_life_left = lifetime
	_add_visual()
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not area_entered.is_connected(_on_area_entered):
		area_entered.connect(_on_area_entered)


func setup(dir: Vector3, payload_color: Global.PaintColor, display_color: Color, base_damage: float) -> void:
	_direction = dir.normalized()
	paint_color = payload_color
	color = display_color
	damage = base_damage


func _physics_process(delta: float) -> void:
	global_position += _direction * speed * delta
	_life_left -= delta
	if _life_left <= 0.0:
		queue_free()


func _on_body_entered(body: Node) -> void:
	_apply_hit(body)


func _on_area_entered(area: Area3D) -> void:
	_apply_hit(area)


func _apply_hit(target: Node) -> void:
	if _is_same_or_related_to_shooter(target):
		return
	if target.has_method("take_damage"):
		target.call("take_damage", damage, paint_color)
	queue_free()


func _add_visual() -> void:
	var mesh_instance: MeshInstance3D = MeshInstance3D.new()
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = 0.08
	sphere.height = 0.16
	mesh_instance.mesh = sphere
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mesh_instance.material_override = mat
	add_child(mesh_instance)


func _is_same_or_related_to_shooter(target: Node) -> bool:
	if shooter == null:
		return false
	if target == shooter:
		return true
	if shooter.is_ancestor_of(target):
		return true
	if target.is_ancestor_of(shooter):
		return true
	return false
