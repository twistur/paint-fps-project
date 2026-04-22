extends CanvasLayer

@onready var _swatch: ColorRect = $Root/VBox/Swatch
@onready var _version: Label = $Root/VBox/VersionLabel


func _process(_delta: float) -> void:
	var gun: Node = _find_paint_gun()
	if gun:
		_swatch.color = gun.get_active_color()
	_version.text = "v%s — WASD move · Space jump · LMB paint · 1-4 color · R reset · P freeze enemies · H hp bars · Esc pause" % ProjectSettings.get_setting("application/config/version", "0.0.0")


func _find_paint_gun() -> Node:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return null
	var player: Node = scene.get_node_or_null("Player")
	if player == null:
		return null
	return player.get_node_or_null("CameraYaw/CameraPitch/Camera3D/PaintGun")
