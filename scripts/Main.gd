extends Node2D

const SAVE_PATH := "user://squishi_save.cfg"
const SKINS := [Color("#63d9b7"), Color("#ff83bd"), Color("#79baff"), Color("#ffc66b"), Color("#b899ff")]
const COSTS := [0, 100, 250, 450, 700]
const NAMES := ["Mint", "Berry", "Ocean", "Sun", "Galaxy"]
var mode := "menu"
var elapsed := 0.0
var distance := 0.0
var best := 0
var coins := 0
var owned := [true, false, false, false, false]
var skin := 0
var lane := 0.0
var target := 0.0
var jump := 0.0
var last_tap := -1000
var dragging := false
var finger := -1
var drag_offset := 0.0
var spawn := 0.0
var objects: Array[Dictionary] = []
var particles: Array[Dictionary] = []
var ui: CanvasLayer
var music: AudioStreamPlayer
var sfx: AudioStreamPlayer
var hud: Label
var clock := 0.0
var hit_flash := 0.0

func _ready() -> void:
	randomize()
	_load_save()
	music = AudioStreamPlayer.new()
	add_child(music)
	music.stream = _tone(220.0, 4.0, true)
	music.volume_db = -18
	music.play()
	sfx = AudioStreamPlayer.new()
	add_child(sfx)
	sfx.volume_db = -8
	ui = CanvasLayer.new()
	add_child(ui)
	_menu()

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
			var beat := int(t * 4.0) % notes.size()
			f = notes[beat]
			var phase := fmod(t, 0.25)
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
	sfx.stream = _tone(freq, 0.18)
	sfx.play()

func _clear_ui() -> void:
	for child in ui.get_children():
		child.queue_free()
	hud = null

func _label(text_value: String, pos: Vector2, sz: Vector2, font_size: int) -> Label:
	var l := Label.new()
	l.text = text_value
	l.position = pos
	l.size = sz
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", Color("#eafff8"))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(l)
	return l

func _button(text_value: String, pos: Vector2, sz: Vector2, action: Callable) -> void:
	var b := Button.new()
	b.text = text_value
	b.position = pos
	b.size = sz
	b.add_theme_font_size_override("font_size", 23)
	b.add_theme_color_override("font_color", Color("#102b35"))
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#9cf0d6")
	style.set_corner_radius_all(20)
	b.add_theme_stylebox_override("normal", style)
	b.pressed.connect(action)
	ui.add_child(b)

func _menu() -> void:
	mode = "menu"
	_clear_ui()
	_label("SQUISHI FALL", Vector2(20, 85), Vector2(500, 90), 48)
	_label("MOUNTAIN DROP", Vector2(20, 170), Vector2(500, 42), 22)
	_label("COINS  %d   |   BEST  %d" % [coins, best], Vector2(30, 610), Vector2(480, 50), 22)
	_button("LET SQUISHI FALL", Vector2(75, 690), Vector2(390, 82), _start)
	_button("SKINS", Vector2(155, 795), Vector2(230, 64), _skins)
	queue_redraw()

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
	queue_redraw()

func _select_skin(i: int) -> void:
	if not owned[i]:
		if coins < COSTS[i]:
			_sound(160)
			return
		coins -= COSTS[i]
		owned[i] = true
	skin = i
	_save()
	_sound(660)
	_skins()

func _start() -> void:
	_clear_ui()
	mode = "play"
	elapsed = 0
	distance = 0
	lane = 0
	target = 0
	jump = 0
	spawn = 0.4
	objects.clear()
	particles.clear()
	dragging = false
	finger = -1
	last_tap = -1000
	hit_flash = 0
	hud = _label("0 m", Vector2(15, 15), Vector2(510, 55), 28)
	_sound(440)

func _over() -> void:
	mode = "over"
	dragging = false
	if int(distance) > best:
		best = int(distance)
	_save()
	_clear_ui()
	_label("GAME OVER", Vector2(30, 260), Vector2(480, 80), 42)
	_label("%d m  •  BEST %d" % [int(distance), best], Vector2(30, 350), Vector2(480, 60), 26)
	_button("PLAY AGAIN", Vector2(100, 500), Vector2(340, 75), _start)
	_button("MENU", Vector2(150, 600), Vector2(240, 65), _menu)
	_sound(110)

func _input(event: InputEvent) -> void:
	if mode != "play":
		return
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
			drag_offset = target - _screen_lane(event.position.x)
		elif event.index == finger:
			dragging = false
			finger = -1
	elif event is InputEventScreenDrag and event.index == finger:
		target = clampf(_screen_lane(event.position.x) + drag_offset, -1.0, 1.0)
	elif event is InputEventMouseButton and not OS.has_feature("mobile") and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var now := Time.get_ticks_msec()
			if now - last_tap < 300:
				_jump()
				last_tap = -1000
			else:
				last_tap = now
			dragging = true
			drag_offset = target - _screen_lane(event.position.x)
		else:
			dragging = false
	elif event is InputEventMouseMotion and dragging and not OS.has_feature("mobile"):
		target = clampf(_screen_lane(event.position.x) + drag_offset, -1.0, 1.0)

func _screen_lane(x: float) -> float:
	return (x - 270.0) / 170.0

func _jump() -> void:
	if jump <= 0:
		jump = 0.65
		_sound(520)

func _process(delta: float) -> void:
	clock += delta
	if mode == "play":
		elapsed += delta
		distance += delta * (15.0 + minf(elapsed * 0.15, 15.0))
		lane = move_toward(lane, target, delta * 5.0)
		jump = maxf(0.0, jump - delta)
		hit_flash = maxf(0.0, hit_flash - delta)
		spawn -= delta
		if spawn <= 0:
			objects.append({"lane": randf_range(-0.88, 0.88), "z": 0.0, "kind": 1 if randf() < 0.34 else (2 if randf() < 0.35 else 0)})
			spawn = randf_range(0.8, 1.25)
		var speed := 0.28 + minf(elapsed / 220.0, 0.22)
		for i in range(objects.size() - 1, -1, -1):
			var o: Dictionary = objects[i]
			o.z = float(o.z) + delta * speed
			if float(o.z) >= 0.91 and float(o.z) <= 1.06 and absf(float(o.lane) - lane) < 0.27:
				if int(o.kind) == 1:
					coins += 10
					_burst(_project(float(o.lane), float(o.z)), Color("#ffcf76"))
					_sound(780)
					_save()
					objects.remove_at(i)
					continue
				elif jump <= 0:
					_burst(_project(lane, 1.0), Color("#ff8878"))
					_over()
					break
			if float(o.z) > 1.18:
				objects.remove_at(i)
		if is_instance_valid(hud):
			hud.text = "%d m    •    %d coins" % [int(distance), coins]
	for i in range(particles.size() - 1, -1, -1):
		particles[i].life = float(particles[i].life) - delta
		if float(particles[i].life) <= 0:
			particles.remove_at(i)
	queue_redraw()

func _project(x: float, z: float) -> Vector2:
	var p := z * z
	return Vector2(270.0 + x * (35.0 + 145.0 * p), 255.0 + 535.0 * p)

func _burst(pos: Vector2, color: Color) -> void:
	for i in range(12):
		particles.append({"pos": pos + Vector2(randf_range(-30, 30), randf_range(-25, 25)), "life": randf_range(0.25, 0.65), "color": color})

func _draw() -> void:
	draw_rect(Rect2(0, 0, 540, 960), Color("#102b35"))
	draw_circle(Vector2(400, 155), 55, Color("#83b8a5"))
	for i in range(3):
		var y := 210.0 + i * 70.0
		draw_colored_polygon(PackedVector2Array([Vector2(0,y+90),Vector2(90,y-80),Vector2(160,y+10),Vector2(270,y-110),Vector2(390,y+10),Vector2(470,y-65),Vector2(540,y+30),Vector2(540,960),Vector2(0,960)]), [Color("#244956"),Color("#20515a"),Color("#193b43")][i])
	draw_colored_polygon(PackedVector2Array([Vector2(235,255),Vector2(305,255),Vector2(530,960),Vector2(10,960)]), Color("#526b61"))
	draw_line(Vector2(235,255),Vector2(10,960),Color("#8cae8c"),4)
	draw_line(Vector2(305,255),Vector2(530,960),Color("#8cae8c"),4)
	if mode == "play" or mode == "over":
		for i in range(12):
			var z := fposmod(float(i) / 12.0 + elapsed * 0.16, 1.0)
			var a := _project(-1.0, z)
			var b := _project(1.0, z)
			draw_line(a,b,Color(0.7,0.8,0.65,0.22),2)
		for o in objects:
			var z := float(o.z)
			var p := _project(float(o.lane), z)
			var r := 8.0 + 29.0 * z * z
			if int(o.kind) == 1:
				_slime(p,r,Color("#ffc66b"))
			elif int(o.kind) == 2:
				draw_rect(Rect2(p.x-r*0.13,p.y-r*0.1,r*0.26,r*0.9),Color("#684d3e"))
				draw_colored_polygon(PackedVector2Array([p+Vector2(0,-r*1.6),p+Vector2(-r,-r*0.05),p+Vector2(r,-r*0.05)]),Color("#3c9877"))
			else:
				draw_colored_polygon(PackedVector2Array([p+Vector2(-r, r*0.5),p+Vector2(-r*0.8,-r*0.4),p+Vector2(0,-r),p+Vector2(r*0.8,-r*0.5),p+Vector2(r,r*0.5),p+Vector2(0,r*0.8)]),Color("#748989"))
		var p := _project(lane, 1.0)
		var lift := sin(jump / 0.65 * PI) * 95.0
		draw_circle(p + Vector2(0, 27), 38, Color(0,0,0,0.28))
		_back_slime(p - Vector2(0,lift), 43, SKINS[skin])
	else:
		_slime(Vector2(270, 420), 95, SKINS[skin])
		if mode == "skins":
			for i in range(SKINS.size()):
				_slime(Vector2(73,231+i*112),30,SKINS[i])
	for p in particles:
		draw_circle(p.pos, 5, p.color)

func _back_slime(p: Vector2, r: float, c: Color) -> void:
	draw_circle(p + Vector2(0,r*0.15),r,Color("#102b35"))
	draw_circle(p,r,c)
	draw_circle(p+Vector2(-r*0.25,-r*0.4),r*0.35,c.lightened(0.35))
	draw_arc(p+Vector2(0,r*0.1),r*0.72,0.2,2.7,24,c.darkened(0.2),3)

func _slime(p: Vector2, r: float, c: Color) -> void:
	draw_circle(p + Vector2(0,r*0.15),r,Color("#102b35"))
	draw_circle(p,r,c)
	draw_circle(p+Vector2(-r*0.25,-r*0.4),r*0.35,c.lightened(0.35))
	draw_circle(p+Vector2(-r*0.28,-r*0.55),r*0.12,Color.WHITE)
	draw_circle(p+Vector2(-r*0.28,r*0.05),r*0.09,Color("#173d49"))
	draw_circle(p+Vector2(r*0.28,r*0.05),r*0.09,Color("#173d49"))
	draw_arc(p+Vector2(0,r*0.23),r*0.18,0.1,PI-0.1,16,Color("#173d49"),2)

func _load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		best = int(cfg.get_value("progress","best",0))
		coins = int(cfg.get_value("progress","coins",0))
		owned = cfg.get_value("progress","owned",owned)
		skin = clampi(int(cfg.get_value("progress","skin",0)),0,SKINS.size()-1)

func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress","best",best)
	cfg.set_value("progress","coins",coins)
	cfg.set_value("progress","owned",owned)
	cfg.set_value("progress","skin",skin)
	cfg.save(SAVE_PATH)
