extends Node3D

# Build 3 replaces the fake perspective lane with a real 3D mountain.
const SAVE_PATH := "user://squishi_save.cfg"
const SKINS := [Color("#63d9b7"), Color("#ff83bd"), Color("#79baff"), Color("#ffc66b"), Color("#b899ff")]
const COSTS := [0, 100, 250, 450, 700]
const NAMES := ["Mint", "Berry", "Ocean", "Sun", "Galaxy"]
const TERRAIN_HALF_WIDTH := 27.0
const TERRAIN_START_Z := 30.0
const TERRAIN_END_Z := -600.0
const TERRAIN_X_STEPS := 72
const TERRAIN_Z_STEPS := 420
const GRAVITY := 22.0
const SLOPE := 0.45

var mode := "menu"
var player: CharacterBody3D
var player_visual: Node3D
var camera: Camera3D
var terrain_noise := FastNoiseLite.new()
var world_objects: Array[Dictionary] = []
var particles: Array[Dictionary] = []
var elapsed := 0.0
var distance := 0.0
var best := 0
var coins := 0
var owned := [true, false, false, false, false]
var skin := 0
var target_x := 0.0
var jump_ready := true
var last_tap := -1000
var spawn_z := -24.0
var boulders: Array[MeshInstance3D] = []
var boulder_timer := 6.0
var clock := 0.0
var braking := false
var boost_time := 0.0
var magnet_time := 0.0
var shield := false
var bubble: MeshInstance3D
var tricking := false
var trick_time := 0.0
var message := ""
var message_time := 0.0
var avalanche: Node3D
var avalanche_gap := 30.0
const GAP_FIRST := 80.0
const GAP_EVERY := 95.0
const GAP_LENGTH := 7.0
var hit_flash := 0.0
var dragging := false
var finger := -1
var ui: CanvasLayer
var hud: Label
var music: AudioStreamPlayer
var sfx: AudioStreamPlayer
var terrain_material: StandardMaterial3D

func _ready() -> void:
	randomize()
	_load_save()
	_build_world()
	_build_player()
	_build_camera()
	_build_audio()
	ui = CanvasLayer.new()
	add_child(ui)
	_menu()

func _build_world() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#477b9a")
	sky_mat.sky_horizon_color = Color("#d8b58c")
	sky_mat.ground_bottom_color = Color("#263d37")
	sky_mat.ground_horizon_color = Color("#b5a18a")
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#c8d8d1")
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.environment = env
	add_child(environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 90.0
	add_child(sun)

	terrain_noise.seed = randi()
	terrain_noise.frequency = 0.035
	terrain_noise.fractal_octaves = 3
	terrain_noise.fractal_gain = 0.52
	terrain_noise.fractal_lacunarity = 2.1
	terrain_material = StandardMaterial3D.new()
	terrain_material.vertex_color_use_as_albedo = true
	terrain_material.roughness = 1.0
	terrain_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_create_terrain()

func _terrain_height(x: float, z: float) -> float:
	# The slope is always steeper than the bumps, so the track never goes uphill.
	var broad := terrain_noise.get_noise_2d(x, z) * 1.6
	var detail := sin(x * 0.23 + z * 0.075) * 0.6 + cos(x * 0.13 - z * 0.11) * 0.4
	return z * SLOPE + broad + detail

func _in_gap(z: float) -> bool:
	var d := -z - GAP_FIRST
	return d >= 0.0 and fposmod(d, GAP_EVERY) < GAP_LENGTH

func _create_terrain() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for zi in range(TERRAIN_Z_STEPS):
		var z0 := TERRAIN_START_Z + (TERRAIN_END_Z - TERRAIN_START_Z) * float(zi) / TERRAIN_Z_STEPS
		var z1 := TERRAIN_START_Z + (TERRAIN_END_Z - TERRAIN_START_Z) * float(zi + 1) / TERRAIN_Z_STEPS
		if _in_gap((z0 + z1) * 0.5):
			continue
		for xi in range(TERRAIN_X_STEPS):
			var x0 := -TERRAIN_HALF_WIDTH + 2.0 * TERRAIN_HALF_WIDTH * float(xi) / TERRAIN_X_STEPS
			var x1 := -TERRAIN_HALF_WIDTH + 2.0 * TERRAIN_HALF_WIDTH * float(xi + 1) / TERRAIN_X_STEPS
			var a := Vector3(x0, _terrain_height(x0, z0), z0)
			var b := Vector3(x1, _terrain_height(x1, z0), z0)
			var c := Vector3(x0, _terrain_height(x0, z1), z1)
			var d := Vector3(x1, _terrain_height(x1, z1), z1)
			_add_terrain_vertex(surface, a)
			_add_terrain_vertex(surface, c)
			_add_terrain_vertex(surface, b)
			_add_terrain_vertex(surface, b)
			_add_terrain_vertex(surface, c)
			_add_terrain_vertex(surface, d)
	surface.generate_normals()
	var terrain_mesh := surface.commit()
	terrain_mesh.surface_set_material(0, terrain_material)
	var body := StaticBody3D.new()
	body.name = "UnevenMountainTerrain"
	var visual := MeshInstance3D.new()
	visual.mesh = terrain_mesh
	body.add_child(visual)
	var collision := CollisionShape3D.new()
	collision.shape = terrain_mesh.create_trimesh_shape()
	body.add_child(collision)
	add_child(body)

func _add_terrain_vertex(surface: SurfaceTool, point: Vector3) -> void:
	var edge := _in_gap(point.z - 2.0) or _in_gap(point.z + 2.0)
	var n := terrain_noise.get_noise_2d(point.x * 0.8, point.z * 0.8)
	var color := Color("#4c755b").lerp(Color("#9b9270"), clampf((n + 0.35) * 0.85, 0.0, 0.8))
	if point.y - point.z * SLOPE > 0.6:
		color = color.lerp(Color("#d0c9b0"), clampf((point.y - point.z * SLOPE - 0.6) / 3.0, 0.0, 0.65))
	if edge:
		color = Color("#e8503a")
	surface.set_color(color)
	surface.add_vertex(point)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "FallingSquishi"
	player.position = Vector3(0.0, _terrain_height(0.0, 0.0) + 1.15, 0.0)
	player.floor_snap_length = 0.65
	player.floor_max_angle = deg_to_rad(68.0)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 0.67
	collision.shape = shape
	player.add_child(collision)

	player_visual = Node3D.new()
	player_visual.name = "SquishiVisual"
	player.add_child(player_visual)
	var body_mesh := SphereMesh.new()
	body_mesh.radius = 0.66
	body_mesh.height = 1.32
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = SKINS[skin]
	body_mat.roughness = 0.32
	body_mat.metallic = 0.04
	var body_visual := MeshInstance3D.new()
	body_visual.mesh = body_mesh
	body_visual.material_override = body_mat
	body_visual.scale = Vector3(1.0, 0.88, 0.92)
	player_visual.add_child(body_visual)
	_add_eye(Vector3(-0.24, 0.12, -0.53), player_visual)
	_add_eye(Vector3(0.24, 0.12, -0.53), player_visual)
	var mouth := MeshInstance3D.new()
	var mouth_mesh := SphereMesh.new()
	mouth_mesh.radius = 0.075
	mouth_mesh.height = 0.045
	mouth.mesh = mouth_mesh
	var mouth_mat := StandardMaterial3D.new()
	mouth_mat.albedo_color = Color("#173d49")
	mouth.material_override = mouth_mat
	mouth.position = Vector3(0.0, -0.12, -0.61)
	mouth.scale = Vector3(1.3, 0.45, 0.4)
	player_visual.add_child(mouth)
	bubble = _ball(1.05, Color(0.4, 0.8, 1.0, 0.3))
	bubble.visible = false
	player.add_child(bubble)
	add_child(player)
	avalanche = Node3D.new()
	for i in range(24):
		var lump := _ball(randf_range(2.0, 3.5), Color("#eef6ff"))
		lump.position = Vector3(-24.0 + i % 12 * 4.4, randf_range(0.0, 1.5), i / 12 * 3.0 + 2.0)
		avalanche.add_child(lump)
	avalanche.visible = false
	add_child(avalanche)

func _add_eye(pos: Vector3, parent: Node3D) -> void:
	var eye := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.105
	mesh.height = 0.12
	eye.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE
	eye.material_override = mat
	eye.position = pos
	parent.add_child(eye)
	var pupil := MeshInstance3D.new()
	var pupil_mesh := SphereMesh.new()
	pupil_mesh.radius = 0.052
	pupil_mesh.height = 0.06
	pupil.mesh = pupil_mesh
	var pupil_mat := StandardMaterial3D.new()
	pupil_mat.albedo_color = Color("#173d49")
	pupil.material_override = pupil_mat
	pupil.position = pos + Vector3(0.0, -0.015, -0.075)
	parent.add_child(pupil)

func _ball(radius: float, tint: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 12
	mesh.rings = 6
	node.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	if tint.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	node.material_override = mat
	return node

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "ThirdPersonFollowCamera"
	camera.fov = 72.0
	camera.near = 0.1
	camera.far = 500.0
	add_child(camera)
	camera.global_position = player.global_position + Vector3(0.0, 10.0, 11.5)
	camera.look_at(player.global_position + Vector3(0.0, -2.5, -8.0), Vector3.UP)
	camera.current = true

func _build_audio() -> void:
	music = AudioStreamPlayer.new()
	add_child(music)
	music.stream = _tone(220.0, 4.0, true)
	music.volume_db = -20.0
	music.play()
	sfx = AudioStreamPlayer.new()
	add_child(sfx)
	sfx.volume_db = -8.0

func _tone(freq: float, duration: float, song: bool = false) -> AudioStreamWAV:
	var rate := 22050
	var count := int(duration * rate)
	var data := PackedByteArray()
	data.resize(count * 2)
	var notes := [220.0, 261.63, 329.63, 293.66, 220.0, 196.0, 261.63, 164.81]
	for i in range(count):
		var t := float(i) / rate
		var f := freq
		var env := exp(-t * 9.0)
		if song:
			f = notes[int(t * 4.0) % notes.size()]
			var phase := fposmod(t, 0.25)
			env = minf(phase * 35.0, 1.0) * exp(-phase * 7.0)
		var sample := int(10000.0 * env * (sin(TAU * f * t) + 0.22 * sin(TAU * f * 2.0 * t)))
		data.encode_s16(i * 2, clampi(sample, -32768, 32767))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	if song:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_end = count
	return wav

func _sound(freq: float) -> void:
	# Prefer bundled CC0 samples; retain the procedural tone as a safe fallback.
	var asset_path := ""
	match int(freq):
		160:
			asset_path = "res://audio/cartoon-bonk-01.mp3"
		660, 780:
			asset_path = "res://audio/casino-jackpot-chime-01.mp3"
		440:
			asset_path = "res://audio/cartoon-pop-01.mp3"
		110:
			asset_path = "res://audio/body-fall-01.mp3"
		520:
			asset_path = "res://audio/cartoon-boing-01.mp3"
		900, 300:
			asset_path = "res://audio/angelic-choir-01.mp3"
		90:
			asset_path = "res://audio/blizzard-wind-01.mp3"
	if not asset_path.is_empty() and ResourceLoader.exists(asset_path):
		sfx.stream = load(asset_path)
	else:
		sfx.stream = _tone(freq, 0.18)
	sfx.play()

func _clear_ui() -> void:
	for child in ui.get_children():
		child.queue_free()
	hud = null

func _label(text_value: String, pos: Vector2, size: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.text = text_value
	label.position = pos
	label.size = size
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#f1fff8"))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(label)
	return label

func _button(text_value: String, pos: Vector2, size: Vector2, action: Callable) -> void:
	var button := Button.new()
	button.text = text_value
	button.position = pos
	button.size = size
	button.add_theme_font_size_override("font_size", 22)
	button.add_theme_color_override("font_color", Color("#102b35"))
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#9cf0d6")
	style.set_corner_radius_all(18)
	button.add_theme_stylebox_override("normal", style)
	button.pressed.connect(action)
	ui.add_child(button)

func _menu() -> void:
	mode = "menu"
	_clear_ui()
	_label("SQUISHI FALL", Vector2(20, 85), Vector2(500, 90), 48)
	_label("REAL 3D MOUNTAIN DESCENT", Vector2(20, 170), Vector2(500, 42), 19)
	_label("COINS  %d   |   BEST  %d" % [coins, best], Vector2(30, 610), Vector2(480, 50), 22)
	_button("LET SQUISHI FALL", Vector2(75, 690), Vector2(390, 82), _start)
	_button("SKINS", Vector2(155, 795), Vector2(230, 64), _skins)

func _skins() -> void:
	mode = "skins"
	_clear_ui()
	_label("SQUISHI SKINS", Vector2(20, 55), Vector2(500, 65), 36)
	_label("COINS  %d" % coins, Vector2(20, 120), Vector2(500, 40), 22)
	for i in range(SKINS.size()):
		var caption: String = NAMES[i]
		if i == skin:
			caption += "  • EQUIPPED"
		elif owned[i]:
			caption += "  • SELECT"
		else:
			caption += "  • %d" % COSTS[i]
		_button(caption, Vector2(120, 195 + i * 112), Vector2(380, 72), _select_skin.bind(i))
	_button("BACK", Vector2(170, 810), Vector2(200, 64), _menu)

func _select_skin(index: int) -> void:
	if not owned[index]:
		if coins < COSTS[index]:
			_sound(160.0)
			return
		coins -= COSTS[index]
		owned[index] = true
	skin = index
	var material := player_visual.get_child(0) as MeshInstance3D
	var skin_material := material.material_override as StandardMaterial3D
	skin_material.albedo_color = SKINS[skin]
	_save()
	_sound(660.0)
	_skins()

func _start() -> void:
	mode = "play"
	elapsed = 0.0
	distance = 0.0
	target_x = 0.0
	last_tap = -1000
	dragging = false
	finger = -1
	spawn_z = -24.0
	world_objects.clear()
	boulders.clear()
	boulder_timer = 6.0
	particles.clear()
	for child in get_tree().get_nodes_in_group("run_objects"):
		child.queue_free()
	player.global_position = Vector3(0.0, _terrain_height(0.0, 0.0) + 1.2, 0.0)
	player.velocity = Vector3.ZERO
	player_visual.rotation = Vector3.ZERO
	jump_ready = true
	braking = false
	boost_time = 0.0
	magnet_time = 0.0
	shield = false
	bubble.visible = false
	tricking = false
	message_time = 0.0
	avalanche_gap = 30.0
	avalanche.visible = true
	camera.global_position = player.global_position + Vector3(0.0, 10.0, 11.5)
	_clear_ui()
	hud = _label("0 m     •     %d coins" % coins, Vector2(12, 14), Vector2(516, 55), 24)
	_sound(440.0)

func _over() -> void:
	if mode != "play":
		return
	mode = "over"
	dragging = false
	best = maxi(best, int(distance))
	_save()
	_clear_ui()
	braking = false
	_label("MOUNTAIN WIPEOUT", Vector2(20, 250), Vector2(500, 85), 36)
	_label("%d m  •  BEST %d" % [int(distance), best], Vector2(20, 345), Vector2(500, 55), 25)
	_button("TRY AGAIN", Vector2(100, 500), Vector2(340, 75), _start)
	_button("MENU", Vector2(150, 600), Vector2(240, 65), _menu)
	_sound(110.0)

func _input(event: InputEvent) -> void:
	if mode != "play":
		return
	if event is InputEventScreenTouch or event is InputEventScreenDrag or event is InputEventMouseButton:
		var released: bool = (event is InputEventScreenTouch or event is InputEventMouseButton) and not event.pressed
		braking = not released and event.position.y > 720.0
	if event is InputEventScreenTouch:
		if event.pressed:
			var now := Time.get_ticks_msec()
			if now - last_tap < 300:
				_jump()
				last_tap = -1000
			else:
				last_tap = now
			finger = event.index
			dragging = true
			target_x = _touch_world_x(event.position.x)
		elif event.index == finger:
			dragging = false
			finger = -1
	elif event is InputEventScreenDrag and event.index == finger:
		target_x = _touch_world_x(event.position.x)
	elif event is InputEventMouseButton and not OS.has_feature("mobile") and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var now := Time.get_ticks_msec()
			if now - last_tap < 300:
				_jump()
				last_tap = -1000
			else:
				last_tap = now
			dragging = true
			target_x = _touch_world_x(event.position.x)
		else:
			dragging = false
	elif event is InputEventMouseMotion and dragging and not OS.has_feature("mobile"):
		target_x = _touch_world_x(event.position.x)

func _touch_world_x(screen_x: float) -> float:
	return clampf((screen_x / 540.0 - 0.5) * 34.0, -15.0, 15.0)

func _jump() -> void:
	if jump_ready and player.is_on_floor():
		player.velocity.y = 9.5
		jump_ready = false
		_sound(520.0)

func _process(delta: float) -> void:
	clock += delta
	if mode == "play":
		elapsed += delta
		distance = maxf(distance, -player.position.z)
		hit_flash = maxf(0.0, hit_flash - delta)
		_update_camera(delta)
		_spawn_ahead()
		_update_objects()
		_update_boulders(delta)
		if is_instance_valid(hud):
			hud.text = "%d m     •     %d coins" % [int(distance), coins]
			hud.text += "\nAVALANCHE %d m  •  hold bottom to brake" % int(avalanche_gap)
			if not boulders.is_empty():
				hud.text += "\nBOULDER! DODGE OR JUMP"
			if message_time > 0.0:
				hud.text += "\n" + message
		if player.position.x < -TERRAIN_HALF_WIDTH + 1.0 or player.position.x > TERRAIN_HALF_WIDTH - 1.0:
			_over()
		if player.position.y < _terrain_height(player.position.x, player.position.z) - 7.0 or (_in_gap(player.position.z) and player.position.y < _terrain_height(player.position.x, player.position.z) + 0.2):
			_over()
		if distance >= 570.0:
			_over()
	for i in range(particles.size() - 1, -1, -1):
		particles[i].life -= delta
		if particles[i].life <= 0.0:
			var node: Node3D = particles[i].node
			if is_instance_valid(node):
				node.queue_free()
			particles.remove_at(i)

func _physics_process(delta: float) -> void:
	if mode != "play":
		return
	var speed := 9.0 + minf(elapsed * 0.16, 8.0)
	boost_time = maxf(0.0, boost_time - delta)
	magnet_time = maxf(0.0, magnet_time - delta)
	message_time = maxf(0.0, message_time - delta)
	if boost_time > 0.0:
		speed += 10.0
	elif braking:
		speed *= 0.5
	# The avalanche gains on a slow squishi and drops back otherwise.
	var gain := -7.0 if braking and boost_time <= 0.0 else (6.0 if boost_time > 0.0 else 1.5)
	avalanche_gap = clampf(avalanche_gap + gain * delta, 0.0, 30.0)
	avalanche.position = Vector3(0.0, _terrain_height(0.0, player.position.z + avalanche_gap), player.position.z + avalanche_gap)
	if avalanche_gap <= 1.0:
		_over()
		return
	if tricking:
		trick_time += delta
		player_visual.rotation.x = -TAU * minf(trick_time / 0.9, 1.0)
		if trick_time > 0.4 and player.is_on_floor():
			tricking = false
			player_visual.rotation.x = 0.0
			coins += 30
			_say("FLIP! +30")
			_save()
	player.velocity.x = move_toward(player.velocity.x, target_x - player.position.x, delta * 24.0)
	player.velocity.z = -speed
	if not player.is_on_floor():
		player.velocity.y -= GRAVITY * delta
	elif player.velocity.y < 0.0:
		player.velocity.y = -speed * SLOPE
		jump_ready = true
	player.move_and_slide()
	var slope_pitch := atan2(player.velocity.y, maxf(absf(player.velocity.z), 0.1))
	if not tricking:
		player_visual.rotation.x = lerpf(player_visual.rotation.x, clampf(-slope_pitch * 0.65, -0.55, 0.55), delta * 5.0)
	player_visual.rotation.z = lerpf(player_visual.rotation.z, clampf(-player.velocity.x * 0.045, -0.55, 0.55), delta * 6.0)
	var squash := 1.0 + sin(clock * 10.0) * 0.025
	player_visual.scale = Vector3(1.0 / sqrt(squash), squash, 1.0 / sqrt(squash))

func _update_camera(delta: float) -> void:
	var desired := player.global_position + Vector3(player.velocity.x * 0.12, 10.0, 11.5)
	camera.global_position = camera.global_position.lerp(desired, 1.0 - exp(-delta * 3.8))
	var look_target := player.global_position + Vector3(0.0, -2.5, -9.0)
	camera.look_at(look_target, Vector3.UP)
	camera.fov = lerpf(camera.fov, 72.0 + minf(elapsed * 0.06, 7.0), delta * 1.5)

func _spawn_ahead() -> void:
	while spawn_z > player.position.z - 105.0:
		var x := clampf(player.position.x + randf_range(-9.0, 9.0), -18.0, 18.0)
		var roll := randf()
		var kind := "coin" if roll < 0.3 else ("tree" if roll < 0.5 else ("rock" if roll < 0.65 else ("ramp" if roll < 0.75 else ("boost" if roll < 0.85 else ("shield" if roll < 0.92 else "magnet")))))
		if not (_in_gap(spawn_z) or _in_gap(spawn_z - 4.0) or _in_gap(spawn_z + 9.0)):
			# A ramp jump is long, so no ramps shortly before a chasm.
			if kind == "ramp":
				for ahead in range(4, 32, 3):
					if _in_gap(spawn_z - ahead):
						kind = "coin"
			_create_world_object(kind, Vector3(x, _terrain_height(x, spawn_z), spawn_z))
		spawn_z -= randf_range(6.0, 10.0)

func _create_world_object(kind: String, at: Vector3) -> void:
	var root := Node3D.new()
	root.position = at
	root.add_to_group("run_objects")
	add_child(root)
	if kind == "ramp" or kind == "boost":
		var pad := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(3.0, 0.25, 2.6)
		pad.mesh = box
		var pad_mat := StandardMaterial3D.new()
		pad_mat.albedo_color = Color("#ff9f1c") if kind == "ramp" else Color("#00e5ff")
		pad.material_override = pad_mat
		pad.position.y = 0.6
		pad.rotation.x = 0.15 if kind == "ramp" else -SLOPE * 0.9
		root.add_child(pad)
	elif kind == "shield" or kind == "magnet":
		var orb := _ball(0.6, Color("#2f7bff") if kind == "shield" else Color("#c93cff"))
		orb.position.y = 1.0
		root.add_child(orb)
	elif kind == "rock":
		var rock := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = randf_range(0.65, 1.15)
		mesh.height = mesh.radius * 1.55
		rock.mesh = mesh
		var mat := StandardMaterial3D.new()
		mat.albedo_color = [Color("#777e7a"), Color("#8d8174"), Color("#596c70")][randi() % 3]
		mat.roughness = 1.0
		rock.material_override = mat
		rock.position.y = mesh.radius * 0.52
		rock.scale = Vector3(randf_range(0.85, 1.35), 1.0, randf_range(0.8, 1.25))
		root.add_child(rock)
	elif kind == "tree":
		var trunk := MeshInstance3D.new()
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.13
		trunk_mesh.bottom_radius = 0.23
		trunk_mesh.height = 2.2
		trunk.mesh = trunk_mesh
		var trunk_mat := StandardMaterial3D.new()
		trunk_mat.albedo_color = Color("#73543c")
		trunk.material_override = trunk_mat
		trunk.position.y = 1.1
		root.add_child(trunk)
		var crown := MeshInstance3D.new()
		var crown_mesh := CylinderMesh.new()
		crown_mesh.top_radius = 0.0
		crown_mesh.bottom_radius = 1.0
		crown_mesh.height = 2.8
		crown.mesh = crown_mesh
		var crown_mat := StandardMaterial3D.new()
		crown_mat.albedo_color = Color("#28664e")
		crown_mat.roughness = 1.0
		crown.material_override = crown_mat
		crown.position.y = 2.8
		root.add_child(crown)
	else:
		var slime := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 0.52
		mesh.height = 1.04
		slime.mesh = mesh
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#ffcf76")
		mat.emission_enabled = true
		mat.emission = Color("#b8752c")
		slime.material_override = mat
		slime.position.y = 0.72
		root.add_child(slime)
		world_objects.append({"node": root, "kind": kind, "x": at.x, "z": at.z, "y": at.y})
		return
	world_objects.append({"node": root, "kind": kind, "x": at.x, "z": at.z, "y": at.y})

func _update_objects() -> void:
	for i in range(world_objects.size() - 1, -1, -1):
		var item: Dictionary = world_objects[i]
		var node: Node3D = item.node
		if not is_instance_valid(node):
			world_objects.remove_at(i)
			continue
		if magnet_time > 0.0 and item.kind == "coin" and node.position.distance_to(player.position) < 10.0:
			node.position = node.position.move_toward(player.position - Vector3(0.0, 0.7, 0.0), 0.6)
			item.x = node.position.x
			item.y = node.position.y
			item.z = node.position.z
		var dx := absf(player.position.x - float(item.x))
		var dz := absf(player.position.z - float(item.z))
		var dy := absf(player.position.y - (float(item.y) + 0.7))
		if dx < 1.25 and dz < 1.35 and dy < 2.0:
			if item.kind == "coin":
				coins += 10
				_burst(node.global_position + Vector3.UP, Color("#ffcf76"))
				_sound(780.0)
				_save()
				node.queue_free()
				world_objects.remove_at(i)
				continue
			elif item.kind != "rock" and item.kind != "tree":
				if item.kind == "ramp":
					if not player.is_on_floor():
						continue
					player.velocity.y = 12.0
					tricking = true
					trick_time = 0.0
				elif item.kind == "boost":
					boost_time = 3.0
					_say("BOOST! SMASH THE TREES")
				elif item.kind == "shield":
					shield = true
					bubble.visible = true
					_say("SHIELD")
				else:
					magnet_time = 8.0
					_say("MAGNET")
				_sound(900.0)
				node.queue_free()
				world_objects.remove_at(i)
				continue
			elif player.position.y > float(item.y) + 1.6:
				continue
			elif (item.kind == "tree" and boost_time > 0.0) or _use_shield():
				_burst(node.global_position + Vector3.UP, Color("#28664e"))
				node.queue_free()
				world_objects.remove_at(i)
				continue
			else:
				_burst(player.global_position, Color("#ff8878"))
				_over()
				return
		if float(item.z) > player.position.z + 15.0:
			node.queue_free()
			world_objects.remove_at(i)

func _update_boulders(delta: float) -> void:
	if mode != "play":
		return
	boulder_timer -= delta
	if boulder_timer <= 0.0:
		boulder_timer = randf_range(5.0, 8.0)
		var rock := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 1.3
		mesh.height = 2.6
		mesh.radial_segments = 9
		mesh.rings = 5
		rock.mesh = mesh
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#8a4b38")
		rock.material_override = mat
		rock.position = Vector3(player.position.x, 0.0, player.position.z + 28.0)
		rock.position.y = _terrain_height(rock.position.x, rock.position.z) + 1.3
		rock.add_to_group("run_objects")
		add_child(rock)
		boulders.append(rock)
		_sound(90.0)
	for i in range(boulders.size() - 1, -1, -1):
		var rock := boulders[i]
		var speed := 9.0 + minf(elapsed * 0.16, 8.0) + 8.0
		rock.position.z -= speed * delta
		rock.position.y = _terrain_height(rock.position.x, rock.position.z) + 1.3
		rock.rotate_x(-speed * delta / 1.3)
		var flat := Vector2(rock.position.x - player.position.x, rock.position.z - player.position.z)
		if flat.length() < 1.7 and player.position.y < rock.position.y + 0.9:
			_burst(player.global_position, Color("#ff8878"))
			if not _use_shield():
				_over()
				return
			rock.queue_free()
			boulders.remove_at(i)
			continue
		if rock.position.z < player.position.z - 40.0:
			rock.queue_free()
			boulders.remove_at(i)

func _say(text_value: String) -> void:
	message = text_value
	message_time = 2.0

func _use_shield() -> bool:
	if not shield:
		return false
	shield = false
	bubble.visible = false
	_say("SHIELD SAVED YOU")
	_sound(300.0)
	return true

func _burst(at: Vector3, tint: Color) -> void:
	for j in range(10):
		var particle := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 0.08
		mesh.height = 0.16
		particle.mesh = mesh
		var mat := StandardMaterial3D.new()
		mat.albedo_color = tint
		particle.material_override = mat
		particle.position = at + Vector3(randf_range(-0.6, 0.6), randf_range(-0.3, 0.7), randf_range(-0.5, 0.5))
		add_child(particle)
		particles.append({"node": particle, "life": randf_range(0.25, 0.6)})

func _load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		best = int(cfg.get_value("progress", "best", 0))
		coins = int(cfg.get_value("progress", "coins", 0))
		owned = cfg.get_value("progress", "owned", owned)
		skin = clampi(int(cfg.get_value("progress", "skin", 0)), 0, SKINS.size() - 1)

func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "best", best)
	cfg.set_value("progress", "coins", coins)
	cfg.set_value("progress", "owned", owned)
	cfg.set_value("progress", "skin", skin)
	cfg.save(SAVE_PATH)
