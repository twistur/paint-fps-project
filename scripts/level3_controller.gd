class_name Level3Controller
extends Node

@onready var _segments: Array[PaintableSurface] = [
	$"../World/CrownPuzzle/Crown1",
	$"../World/CrownPuzzle/Crown2",
	$"../World/CrownPuzzle/Crown3",
	$"../World/CrownPuzzle/Crown4",
	$"../World/CrownPuzzle/Crown5",
	$"../World/CrownPuzzle/Crown6",
]
@onready var _boss: Enemy = $"../Enemies/Boss"
@onready var _clear_label: Label = $"../UI/GameClearLabel"
@onready var _shift_timer: Timer = $"../BossShiftTimer"

var _color_cycle: Array[Global.PaintColor] = [
	Global.PaintColor.RED,
	Global.PaintColor.YELLOW,
	Global.PaintColor.BLUE,
]
var _cycle_index: int = 0
var _boss_alive: bool = true


func _ready() -> void:
	for seg in _segments:
		if seg != null and not seg.color_updated.is_connected(_on_segment_updated):
			seg.color_updated.connect(_on_segment_updated)
	if _clear_label != null:
		_clear_label.visible = false
	if _boss != null:
		_boss.tree_exited.connect(_on_boss_defeated)
	if _shift_timer != null:
		if not _shift_timer.timeout.is_connected(_on_BossShiftTimer_timeout):
			_shift_timer.timeout.connect(_on_BossShiftTimer_timeout)
		_shift_timer.wait_time = 8.0
		_shift_timer.start()


func _on_segment_updated(_surface: PaintableSurface, _current_color: Global.PaintColor, _is_match: bool) -> void:
	# Hook for future crown puzzle logic; currently visual/structure only.
	pass


func _on_BossShiftTimer_timeout() -> void:
	if not _boss_alive or _boss == null:
		return
	_cycle_index = (_cycle_index + 1) % _color_cycle.size()
	_boss.set_paint_color(_color_cycle[_cycle_index])


func _on_boss_defeated() -> void:
	_boss_alive = false
	if _clear_label != null:
		_clear_label.visible = true
		_clear_label.text = "Game Clear"
