class_name CastleShieldPuzzle
extends Node

var _seg_red: PaintableSurface = null
var _seg_yellow: PaintableSurface = null
var _seg_blue: PaintableSurface = null
var _stairs_to_l2: StairsToL2 = null

var _solved: bool = false


func _ready() -> void:
	_resolve_nodes()
	_connect_segment(_seg_red)
	_connect_segment(_seg_yellow)
	_connect_segment(_seg_blue)
	_check_completion()


func _process(_delta: float) -> void:
	# Fallback polling avoids missed signal wiring/order issues.
	if not _solved:
		_check_completion()


func _resolve_nodes() -> void:
	var root: Node = get_tree().current_scene
	if root == null:
		return
	_seg_red = root.get_node_or_null("World/CastleShieldMural/SegRed") as PaintableSurface
	_seg_yellow = root.get_node_or_null("World/CastleShieldMural/SegYellow") as PaintableSurface
	_seg_blue = root.get_node_or_null("World/CastleShieldMural/SegBlue") as PaintableSurface
	_stairs_to_l2 = root.get_node_or_null("Stairs_to_L2") as StairsToL2


func _connect_segment(segment: PaintableSurface) -> void:
	if segment == null:
		return
	if not segment.color_updated.is_connected(_on_segment_color_updated):
		segment.color_updated.connect(_on_segment_color_updated)


func _on_segment_color_updated(_surface: PaintableSurface, _current_color: Global.PaintColor, _is_match: bool) -> void:
	_check_completion()


func _check_completion() -> void:
	if _solved:
		return
	if _seg_red == null or _seg_yellow == null or _seg_blue == null or _stairs_to_l2 == null:
		return
	if _seg_red.is_target_matched() and _seg_yellow.is_target_matched() and _seg_blue.is_target_matched():
		_solved = true
		_stairs_to_l2.open_stairs()
