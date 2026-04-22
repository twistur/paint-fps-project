class_name Enemy
extends CharacterBody3D

@export var max_health: float = 100.0
@export var paint_color: Global.PaintColor = Global.PaintColor.RED
@export var move_speed: float = 1.25
@export var detection_range: float = 18.0

var health: float = 0.0
var enemy_state: Global.EnemyState = Global.EnemyState.IDLE
var _player: CharacterBody3D = null
var _health_bar_root: Node3D = null
var _health_bar_fill: MeshInstance3D = null
var _hit_audio: AudioStreamPlayer3D = null
var _hit_generator: AudioStreamGenerator = null


func _ready() -> void:
	health = max_health
	add_to_group("enemies")
	# Collide with floor (1), walls/paintables (2), and other dynamic bodies including enemies/player (4).
	collision_mask = 7
	_apply_visual_color()
	_setup_hit_audio()
	_setup_health_bar()
	_player = _find_player()


func _physics_process(delta: float) -> void:
	_update_health_bar()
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
	# Mild damping reduces jitter when enemies push into each other.
	velocity.x = move_toward(velocity.x, 0.0, delta * 0.1) if dir == Vector3.ZERO else velocity.x
	velocity.z = move_toward(velocity.z, 0.0, delta * 0.1) if dir == Vector3.ZERO else velocity.z
	move_and_slide()


func take_damage(amount: float, incoming_color: Global.PaintColor) -> void:
	var multiplier: float = _get_rps_multiplier(incoming_color, paint_color)
	var final_damage: float = amount * multiplier
	_play_hit_feedback(multiplier, incoming_color)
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


func _is_debug_health_bars_enabled() -> bool:
	var input_singleton: Node = get_node_or_null("/root/GameInput")
	if input_singleton == null:
		return false
	return bool(input_singleton.get("debug_show_enemy_health_bars"))


func _setup_health_bar() -> void:
	_health_bar_root = Node3D.new()
	_health_bar_root.name = "HealthBarRoot"
	_health_bar_root.position = Vector3(0.0, 2.3, 0.0)
	add_child(_health_bar_root)

	var bg := MeshInstance3D.new()
	bg.name = "HealthBarBG"
	var bg_mesh := QuadMesh.new()
	bg_mesh.size = Vector2(1.2, 0.12)
	bg.mesh = bg_mesh
	var bg_mat := StandardMaterial3D.new()
	bg_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bg_mat.albedo_color = Color(0.15, 0.15, 0.15, 1.0)
	bg.material_override = bg_mat
	_health_bar_root.add_child(bg)

	_health_bar_fill = MeshInstance3D.new()
	_health_bar_fill.name = "HealthBarFill"
	var fill_mesh := QuadMesh.new()
	fill_mesh.size = Vector2(1.16, 0.08)
	_health_bar_fill.mesh = fill_mesh
	_health_bar_fill.position = Vector3(0.0, 0.0, 0.01)
	var fill_mat := StandardMaterial3D.new()
	fill_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fill_mat.albedo_color = Color(0.2, 1.0, 0.35, 1.0)
	_health_bar_fill.material_override = fill_mat
	_health_bar_root.add_child(_health_bar_fill)


func _update_health_bar() -> void:
	if _health_bar_root == null or _health_bar_fill == null:
		return
	_health_bar_root.visible = _is_debug_health_bars_enabled()
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		_health_bar_root.look_at(cam.global_position, Vector3.UP, true)
	var ratio: float = 0.0
	if max_health > 0.0:
		ratio = clampf(health / max_health, 0.0, 1.0)
	_health_bar_fill.scale.x = maxf(0.001, ratio)
	_health_bar_fill.position.x = -0.58 * (1.0 - ratio)


func _setup_hit_audio() -> void:
	_hit_audio = AudioStreamPlayer3D.new()
	_hit_audio.name = "EnemyHitAudio"
	_hit_audio.unit_size = 1.0
	_hit_audio.max_distance = 22.0
	_hit_audio.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	add_child(_hit_audio)
	_hit_generator = AudioStreamGenerator.new()
	_hit_generator.mix_rate = 44100.0
	_hit_generator.buffer_length = 0.2
	_hit_audio.stream = _hit_generator
	_hit_audio.play()


func _play_hit_feedback(multiplier: float, incoming_color: Global.PaintColor) -> void:
	if _hit_audio == null or _hit_generator == null:
		return
	if not _hit_audio.playing:
		_hit_audio.play()
	var playback := _hit_audio.get_stream_playback() as AudioStreamGeneratorPlayback
	if playback == null:
		return
	var freq: float = 220.0
	var amp: float = 0.12
	if multiplier < 1.0:
		# Weak hit: flatter, softer staccato.
		freq = 170.0
		amp = 0.08
	elif multiplier > 1.0:
		# Strong hit: brighter, higher-pitched ping.
		freq = 740.0
		amp = 0.20
	else:
		# Matching/normal hit: color-tinted pitch, slightly louder than weak.
		match incoming_color:
			Global.PaintColor.RED:
				freq = 261.63
			Global.PaintColor.YELLOW:
				freq = 392.00
			Global.PaintColor.BLUE:
				freq = 523.25
			_:
				freq = 240.0
		amp = 0.14
	var sample_rate: float = _hit_generator.mix_rate
	var duration: float = 0.07
	var total_samples: int = int(duration * sample_rate)
	var phase: float = 0.0
	var step: float = TAU * freq / sample_rate
	for i in range(total_samples):
		var t: float = float(i) / float(total_samples)
		var env: float = (1.0 - t) * (1.0 - t)
		var s: float = sin(phase) * amp * env
		playback.push_frame(Vector2(s, s))
		phase += step
