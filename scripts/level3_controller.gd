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
var _chord_audio: AudioStreamPlayer = null
var _chord_generator: AudioStreamGenerator = null
var _sequence_played: bool = false


func _ready() -> void:
	for seg in _segments:
		if seg != null and not seg.color_updated.is_connected(_on_segment_updated):
			seg.color_updated.connect(_on_segment_updated)
	if _clear_label != null:
		_clear_label.visible = false
	if _boss != null:
		_boss.tree_exited.connect(_on_boss_defeated)
	_setup_chord_audio()
	if _shift_timer != null:
		if not _shift_timer.timeout.is_connected(_on_BossShiftTimer_timeout):
			_shift_timer.timeout.connect(_on_BossShiftTimer_timeout)
		_shift_timer.wait_time = 8.0
		_shift_timer.start()


func _on_segment_updated(_surface: PaintableSurface, _current_color: Global.PaintColor, _is_match: bool) -> void:
	_check_crown_sequence()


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


func _setup_chord_audio() -> void:
	_chord_audio = AudioStreamPlayer.new()
	_chord_audio.name = "CrownChordAudio"
	_chord_audio.volume_db = -3.0
	add_child(_chord_audio)
	_chord_generator = AudioStreamGenerator.new()
	_chord_generator.mix_rate = 44100.0
	_chord_generator.buffer_length = 1.2
	_chord_audio.stream = _chord_generator
	_chord_audio.play()


func _check_crown_sequence() -> void:
	if _sequence_played:
		return
	var expected: Array[Global.PaintColor] = [
		Global.PaintColor.RED,
		Global.PaintColor.YELLOW,
		Global.PaintColor.BLUE,
		Global.PaintColor.RED,
		Global.PaintColor.YELLOW,
		Global.PaintColor.BLUE,
	]
	for i in range(expected.size()):
		if _segments[i] == null or _segments[i].current_color != expected[i]:
			return
	_sequence_played = true
	call_deferred("_play_crown_progression")


func _play_crown_progression() -> void:
	await _play_chord_for_seconds([261.63, 329.63, 392.00], 1.0) # C major
	await _play_chord_for_seconds([349.23, 440.00, 523.25], 1.0) # F major
	await _play_chord_for_seconds([392.00, 493.88, 587.33], 1.0) # G major
	await _play_chord_for_seconds([261.63, 329.63, 392.00], 1.0) # C major


func _play_chord_for_seconds(freqs: Array[float], seconds: float) -> Signal:
	_push_chord(freqs, seconds)
	return get_tree().create_timer(seconds).timeout


func _push_chord(freqs: Array[float], duration: float) -> void:
	if _chord_audio == null or _chord_generator == null:
		return
	if not _chord_audio.playing:
		_chord_audio.play()
	var playback := _chord_audio.get_stream_playback() as AudioStreamGeneratorPlayback
	if playback == null:
		return
	var sample_rate: float = _chord_generator.mix_rate
	var total_samples: int = int(duration * sample_rate)
	var phase: Array[float] = []
	var step: Array[float] = []
	for f in freqs:
		phase.append(0.0)
		step.append(TAU * f / sample_rate)
	for i in range(total_samples):
		var t: float = float(i) / float(total_samples)
		var env: float = 0.85 - (t * 0.15)
		var s: float = 0.0
		for j in range(freqs.size()):
			s += sin(phase[j])
			phase[j] += step[j]
		s = (s / float(max(1, freqs.size()))) * 0.22 * env
		playback.push_frame(Vector2(s, s))
