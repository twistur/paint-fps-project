extends Node3D

const PAINT_COLORS: Array[Color] = [
	Color("#e53935"),
	Color("#fdd835"),
	Color("#1e88e5"),
]
const PAINT_ENUMS: Array[Global.PaintColor] = [
	Global.PaintColor.RED,
	Global.PaintColor.YELLOW,
	Global.PaintColor.BLUE,
]
const NOTE_FREQUENCIES: Array[float] = [
	261.63, # C4 (red)
	392.00, # G4 (yellow, a fifth above C)
	523.25, # C5 (blue, octave above C4)
]

@export var paint_range: float = 48.0
@export var max_decals: int = 500
## Bitmask: paintable walls are on physics layer 2 (value 2).
@export var paint_collision_mask: int = 2
@export var decal_size: Vector3 = Vector3(1.4, 1.4, 0.6)
@export var projectile_speed: float = 34.0
@export var projectile_damage: float = 10.0
@export var projectile_spawn_offset: float = 0.6

var _color_index: int = 0
var _decals: Array[Decal] = []
var _splat_tex: Texture2D
var _shot_audio: AudioStreamPlayer3D
var _shot_generator: AudioStreamGenerator

@onready var _camera: Camera3D = get_parent() as Camera3D


func _ready() -> void:
	_splat_tex = _make_splat_texture(128)
	_setup_shot_audio()


func _physics_process(_delta: float) -> void:
	var player: CharacterBody3D = _find_player()
	if player and player.is_paused():
		return
	if Input.is_action_just_pressed("reset_paint"):
		_clear_decals()
	if Input.is_action_just_pressed("paint"):
		_fire_projectile()
		_try_paint()
		_play_shot_note()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and not event.pressed:
		return
	var player: CharacterBody3D = _find_player()
	if player and player.is_paused():
		return
	for i in range(PAINT_COLORS.size()):
		if event.is_action_pressed("color_%d" % (i + 1)):
			_color_index = i
			get_viewport().set_input_as_handled()
			return


func _find_player() -> CharacterBody3D:
	var n: Node = self
	while n:
		if n is CharacterBody3D:
			return n as CharacterBody3D
		n = n.get_parent()
	return null


func get_active_color() -> Color:
	return PAINT_COLORS[_color_index]


func get_color_index() -> int:
	return _color_index


func get_active_paint_enum() -> Global.PaintColor:
	return PAINT_ENUMS[_color_index]


func _fire_projectile() -> void:
	if _camera == null:
		return
	var root: Node = get_tree().current_scene
	if root == null:
		return
	var projectile: PaintProjectile = PaintProjectile.new()
	var dir: Vector3 = -_camera.global_transform.basis.z
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.12
	shape.shape = sphere
	projectile.add_child(shape)
	projectile.collision_mask = paint_collision_mask | 4
	projectile.collision_layer = 8
	var shooter_body: CollisionObject3D = _find_shooter_collision()
	if root is Node3D:
		(root as Node3D).add_child(projectile)
	else:
		root.add_child(projectile)
	projectile.global_position = _camera.global_position + dir * projectile_spawn_offset
	projectile.setup(dir, get_active_paint_enum(), get_active_color(), projectile_damage)
	projectile.speed = projectile_speed
	projectile.shooter = shooter_body


func _find_shooter_collision() -> CollisionObject3D:
	var n: Node = self
	while n != null:
		if n is CollisionObject3D:
			return n as CollisionObject3D
		n = n.get_parent()
	return null


func _setup_shot_audio() -> void:
	_shot_audio = AudioStreamPlayer3D.new()
	_shot_audio.name = "ShotAudio"
	_shot_audio.unit_size = 1.0
	_shot_audio.max_distance = 20.0
	_shot_audio.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	add_child(_shot_audio)
	_shot_generator = AudioStreamGenerator.new()
	_shot_generator.mix_rate = 44100.0
	_shot_generator.buffer_length = 0.15
	_shot_audio.stream = _shot_generator
	_shot_audio.play()


func _play_shot_note() -> void:
	if _shot_audio == null or _shot_generator == null:
		return
	if not _shot_audio.playing:
		_shot_audio.play()
	var playback := _shot_audio.get_stream_playback() as AudioStreamGeneratorPlayback
	if playback == null:
		return
	var sample_rate: float = _shot_generator.mix_rate
	var duration: float = 0.11
	var total_samples: int = int(duration * sample_rate)
	var frequency: float = NOTE_FREQUENCIES[_color_index]
	var phase: float = 0.0
	var phase_step: float = TAU * frequency / sample_rate
	for i in range(total_samples):
		var t: float = float(i) / float(total_samples)
		var envelope: float = (1.0 - t) * (1.0 - t)
		var sample: float = sin(phase) * 0.28 * envelope
		playback.push_frame(Vector2(sample, sample))
		phase += phase_step


func _try_paint() -> void:
	if _camera == null:
		return
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var origin: Vector3 = _camera.global_position
	var dir: Vector3 = -_camera.global_transform.basis.z
	var to: Vector3 = origin + dir * paint_range
	var q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, to)
	q.collision_mask = paint_collision_mask
	var hit: Dictionary = space.intersect_ray(q)
	if hit.is_empty():
		return
	var normal: Vector3 = hit.normal
	var pos: Vector3 = hit.position + normal * 0.03
	var up: Vector3 = Vector3.UP
	if absf(normal.dot(up)) > 0.95:
		up = Vector3.RIGHT
	var decal_basis: Basis = Basis.looking_at(normal, up)
	var parent: Node3D = _get_decal_parent()
	if parent == null:
		return
	var decal: Decal = Decal.new()
	decal.texture_albedo = _splat_tex
	decal.modulate = PAINT_COLORS[_color_index]
	decal.size = decal_size
	decal.global_transform = Transform3D(decal_basis, pos)
	parent.add_child(decal)
	_decals.append(decal)
	while _decals.size() > max_decals:
		var old: Decal = _decals.pop_front()
		if is_instance_valid(old):
			old.queue_free()


func _get_decal_parent() -> Node3D:
	var root: Node = get_tree().current_scene
	if root == null:
		return null
	var n: Node = root.get_node_or_null("World/Decals")
	return n as Node3D


func _clear_decals() -> void:
	for d in _decals:
		if is_instance_valid(d):
			d.queue_free()
	_decals.clear()


func _make_splat_texture(resolution: int) -> ImageTexture:
	var img: Image = Image.create(resolution, resolution, false, Image.FORMAT_RGBA8)
	var cx: float = resolution * 0.5
	var cy: float = resolution * 0.5
	var r := float(resolution) * 0.48
	for y in range(resolution):
		for x in range(resolution):
			var dx := float(x) - cx
			var dy := float(y) - cy
			var d := sqrt(dx * dx + dy * dy) / r
			var a: float = clampf(1.0 - smoothstep(0.35, 1.0, d), 0.0, 1.0)
			var soft: float = smoothstep(0.0, 0.15, a)
			img.set_pixel(x, y, Color(1, 1, 1, soft))
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	return tex
