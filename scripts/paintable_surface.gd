class_name PaintableSurface
extends StaticBody3D

signal color_updated(surface: PaintableSurface, current_color: Global.PaintColor, is_match: bool)

@export var target_color: Global.PaintColor = Global.PaintColor.NONE
@export var current_color: Global.PaintColor = Global.PaintColor.NONE

@export var color_none: Color = Color("#d9dce2")
@export var color_red: Color = Color("#e53935")
@export var color_yellow: Color = Color("#fdd835")
@export var color_blue: Color = Color("#1e88e5")

@onready var _mesh: MeshInstance3D = get_node_or_null("MeshInstance3D")
var _target_hint: MeshInstance3D = null


func _ready() -> void:
	add_to_group("puzzle_pieces")
	_setup_target_hint()
	_update_target_hint_visual()
	_apply_visual_color()


## Projectile compatibility: paint projectiles call take_damage when present.
func take_damage(_amount: float, incoming_color: Global.PaintColor) -> void:
	apply_paint(incoming_color)


func apply_paint(incoming_color: Global.PaintColor) -> void:
	current_color = incoming_color
	_apply_visual_color()
	color_updated.emit(self, current_color, is_target_matched())


func is_target_matched() -> bool:
	if target_color == Global.PaintColor.NONE:
		return true
	return current_color == target_color


func _apply_visual_color() -> void:
	if _mesh == null:
		return
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = _color_for(current_color)
	_mesh.material_override = mat


func _color_for(paint: Global.PaintColor) -> Color:
	match paint:
		Global.PaintColor.RED:
			return color_red
		Global.PaintColor.YELLOW:
			return color_yellow
		Global.PaintColor.BLUE:
			return color_blue
		_:
			return color_none


func _setup_target_hint() -> void:
	if _target_hint != null:
		return
	_target_hint = MeshInstance3D.new()
	_target_hint.name = "TargetHint"
	var sphere := SphereMesh.new()
	sphere.radius = 0.08
	sphere.height = 0.16
	_target_hint.mesh = sphere
	_target_hint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_target_hint)
	var hint_pos := Vector3(0.0, 0.45, 0.08)
	if _mesh != null and _mesh.mesh != null:
		var aabb: AABB = _mesh.mesh.get_aabb()
		hint_pos = Vector3(-aabb.size.x * 0.32, aabb.size.y * 0.32, aabb.size.z * 0.5 + 0.05)
	_target_hint.position = hint_pos


func _update_target_hint_visual() -> void:
	if _target_hint == null:
		return
	_target_hint.visible = target_color != Global.PaintColor.NONE
	if not _target_hint.visible:
		return
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = _color_for(target_color)
	mat.emission_enabled = true
	mat.emission = _color_for(target_color) * 0.45
	_target_hint.material_override = mat
