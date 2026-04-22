class_name StairsToL2
extends StaticBody3D

@export var opened_offset: Vector3 = Vector3(0.0, 3.0, 0.0)
@export var open_duration: float = 1.2
@export_file("*.tscn") var next_scene_path: String = "res://scenes/level_2.tscn"
@export_node_path("Area3D") var exit_trigger_path: NodePath = NodePath("../ExitTriggerArea")
@export_node_path("Node3D") var door_guide_path: NodePath = NodePath("../DoorGuideOutline")

@onready var _collision: CollisionShape3D = get_node_or_null("CollisionShape3D")
@onready var animation_player: AnimationPlayer = get_node_or_null("animation_player")
@onready var _exit_trigger: Area3D = get_node_or_null(exit_trigger_path)
@onready var _door_guide: Node3D = get_node_or_null(door_guide_path)

var _is_open: bool = false
var _open_audio: AudioStreamPlayer
var _open_generator: AudioStreamGenerator


func _ready() -> void:
	_setup_open_audio()
	if _door_guide != null:
		_door_guide.visible = false
	if _exit_trigger != null and not _exit_trigger.body_entered.is_connected(_on_exit_trigger_body_entered):
		_exit_trigger.body_entered.connect(_on_exit_trigger_body_entered)


func open_stairs() -> void:
	if _is_open:
		return
	_is_open = true
	_play_open_chord()
	if _door_guide != null:
		_door_guide.visible = true
	if animation_player != null and animation_player.has_animation("open_stairs_to_l2"):
		animation_player.play("open_stairs_to_l2")
	else:
		_play_fallback_open()
	if _collision != null:
		# Avoid physics "flushing queries" error when called from collision callbacks.
		_collision.set_deferred("disabled", true)


func _play_fallback_open() -> void:
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "position", position + opened_offset, open_duration)


func _setup_open_audio() -> void:
	_open_audio = AudioStreamPlayer.new()
	_open_audio.name = "DoorOpenAudio"
	_open_audio.volume_db = -4.0
	add_child(_open_audio)
	_open_generator = AudioStreamGenerator.new()
	_open_generator.mix_rate = 44100.0
	_open_generator.buffer_length = 0.5
	_open_audio.stream = _open_generator


func _play_open_chord() -> void:
	if _open_audio == null or _open_generator == null:
		return
	_open_audio.play()
	# Stream playback can be null in the same tick as play(); defer one frame.
	call_deferred("_push_open_chord_frames")


func _push_open_chord_frames() -> void:
	if _open_audio == null or _open_generator == null:
		return
	var playback: AudioStreamGeneratorPlayback = _open_audio.get_stream_playback() as AudioStreamGeneratorPlayback
	if playback == null:
		call_deferred("_push_open_chord_frames")
		return
	var sample_rate: float = _open_generator.mix_rate
	var duration: float = 0.45
	var total_samples: int = int(duration * sample_rate)
	var f1: float = 261.63 # C4
	var f2: float = 392.00 # G4
	var f3: float = 523.25 # C5
	var p1: float = 0.0
	var p2: float = 0.0
	var p3: float = 0.0
	var s1: float = TAU * f1 / sample_rate
	var s2: float = TAU * f2 / sample_rate
	var s3: float = TAU * f3 / sample_rate
	for i in range(total_samples):
		var t: float = float(i) / float(total_samples)
		var env: float = (1.0 - t) * (1.0 - t)
		var sample: float = (sin(p1) + sin(p2) + sin(p3)) * 0.12 * env
		playback.push_frame(Vector2(sample, sample))
		p1 += s1
		p2 += s2
		p3 += s3


func _on_exit_trigger_body_entered(body: Node) -> void:
	if not _is_open:
		return
	if body is CharacterBody3D:
		call_deferred("_go_to_next_scene")


func _go_to_next_scene() -> void:
	get_tree().change_scene_to_file(next_scene_path)
