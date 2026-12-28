extends Node2D

const VIEW_SIZE := Vector2(540.0, 960.0)
const PLAYER_Y := 770.0
const PLAYER_RADIUS := 31.0
const SAVE_PATH := "user://squishi_save.cfg"

var player: Area2D
var obstacles: Array[Area2D] = []
var spawn_timer := 0.0
var elapsed := 0.0
var score := 0.0
var best_score := 0
var game_over := false
var left_pressed := false
var right_pressed := false
var difficulty := 1.0

var score_label: Label
var best_label: Label
var message_label: Label
var restart_button: Button
var left_button: Button
var right_button: Button

func _ready() -> void:
	randomize()
	_load_best()
	_build_player()
	_build_ui()
	_update_hud()

func _process(delta: float) -> void:
	if game_over:
		return
	elapsed += delta
	score += delta * (12.0 + difficulty * 2.0)
	difficulty = minf(2.4, 1.0 + elapsed / 55.0)
	var direction := 0.0
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		direction -= 1.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		direction += 1.0
	if left_pressed:
		direction -= 1.0
	if right_pressed:
		direction += 1.0
	direction = clampf(direction, -1.0, 1.0)
	player.position.x = clampf(player.position.x + direction * 390.0 * delta, 48.0, 492.0)
	_update_obstacles(delta)
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		_spawn_obstacle()
		spawn_timer = randf_range(1.05, 1.55) / difficulty
	_update_hud()
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, VIEW_SIZE), Color("#102b35"))
	var drift := fmod(elapsed * 20.0, 180.0)
	for layer in range(3):
		var base_y := 420.0 + layer * 145.0
		var points := PackedVector2Array([
			Vector2(0, base_y + 100), Vector2(70, base_y - 65),
			Vector2(145, base_y + 15), Vector2(235, base_y - 115),
			Vector2(330, base_y + 10), Vector2(430, base_y - 75),
			Vector2(540, base_y + 30), Vector2(540, 960), Vector2(0, 960)
		])
		for i in range(7):
			points[i].y += drift
		var shades := [Color("#173d49"), Color("#1b4850"), Color("#20545a")]
		draw_colored_polygon(points, shades[layer])
	for i in range(12):
		var y := fposmod(float(i) * 107.0 + elapsed * (95.0 + i * 2.0), 1040.0) - 40.0
		var x := float((i * 83) % 500) + 20.0
		draw_line(Vector2(x, y), Vector2(x + 24, y + 38), Color(0.45, 0.76, 0.72, 0.16), 3.0)
	for side in [-1, 1]:
		for i in range(8):
			var y := fposmod(float(i) * 145.0 + elapsed * 125.0, 1160.0) - 100.0
			var x := 22.0 if side == -1 else 518.0
			var tree := PackedVector2Array([Vector2(x, y - 32), Vector2(x - 18 * side, y + 8), Vector2(x + 18 * side, y + 8)])
			draw_colored_polygon(tree, Color("#0c222b"))

func _build_player() -> void:
	player = Area2D.new()
	player.name = "Squishy"
	player.position = Vector2(270.0, PLAYER_Y)
	player.collision_layer = 1
	player.collision_mask = 2
	var hit_shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = PLAYER_RADIUS
	hit_shape.shape = circle
	player.add_child(hit_shape)
	var visual := Node2D.new()
	visual.set_script(load("res://scripts/SlimeVisual.gd"))
	player.add_child(visual)
	player.area_entered.connect(_on_player_area_entered)
	add_child(player)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	score_label = _make_label(layer, "SCORE  0 m", Vector2(22, 24), Vector2(240, 54), 25)
	best_label = _make_label(layer, "BEST  0 m", Vector2(330, 29), Vector2(190, 45), 18)
	best_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	left_button = _make_button(layer, "◀", Vector2(34, 835), Vector2(190, 88))
	right_button = _make_button(layer, "▶", Vector2(316, 835), Vector2(190, 88))
	left_button.button_down.connect(func(): left_pressed = true)
	left_button.button_up.connect(func(): left_pressed = false)
	right_button.button_down.connect(func(): right_pressed = true)
	right_button.button_up.connect(func(): right_pressed = false)
	message_label = _make_label(layer, "SQUISHI FALL\nGAME OVER", Vector2(55, 350), Vector2(430, 150), 38)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message_label.visible = false
	restart_button = _make_button(layer, "PLAY AGAIN", Vector2(125, 530), Vector2(290, 76))
	restart_button.visible = false
	restart_button.pressed.connect(_restart)

func _make_label(parent: Node, text_value: String, pos: Vector2, size: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.text = text_value
	label.position = pos
	label.size = size
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#eafff8"))
	parent.add_child(label)
	return label

func _make_button(parent: Node, text_value: String, pos: Vector2, size: Vector2) -> Button:
	var button := Button.new()
	button.text = text_value
	button.position = pos
	button.size = size
	button.add_theme_font_size_override("font_size", 32 if text_value.length() <= 2 else 23)
	button.add_theme_color_override("font_color", Color("#102b35"))
	button.add_theme_stylebox_override("normal", _button_style(Color("#9cf0d6")))
	button.add_theme_stylebox_override("hover", _button_style(Color("#b8ffe8")))
	button.add_theme_stylebox_override("pressed", _button_style(Color("#64cbb2")))
	parent.add_child(button)
	return button

func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 22
	style.corner_radius_top_right = 22
	style.corner_radius_bottom_left = 22
	style.corner_radius_bottom_right = 22
	style.shadow_color = Color(0, 0, 0, 0.25)
	style.shadow_size = 5
	return style

func _spawn_obstacle() -> void:
	if game_over:
		return
	var obstacle := Area2D.new()
	obstacle.position = Vector2(randf_range(62.0, 478.0), -70.0)
	obstacle.collision_layer = 2
	obstacle.collision_mask = 1
	var hit_shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = randf_range(24.0, 34.0)
	hit_shape.shape = circle
	obstacle.add_child(hit_shape)
	var visual := Node2D.new()
	visual.set_script(load("res://scripts/RockVisual.gd"))
	visual.set("rock_radius", circle.radius)
	obstacle.add_child(visual)
	obstacle.set_meta("fall_speed", randf_range(330.0, 440.0) * difficulty)
	add_child(obstacle)
	obstacles.append(obstacle)

func _update_obstacles(delta: float) -> void:
	for obstacle in obstacles.duplicate():
		if not is_instance_valid(obstacle):
			obstacles.erase(obstacle)
			continue
		obstacle.position.y += float(obstacle.get_meta("fall_speed")) * delta
		if obstacle.position.y > 1050.0:
			obstacles.erase(obstacle)
			obstacle.queue_free()

func _on_player_area_entered(_area: Area2D) -> void:
	if game_over:
		return
	game_over = true
	var final_score := int(score)
	if final_score > best_score:
		best_score = final_score
		_save_best()
	message_label.text = "SQUISHI FALL\nGAME OVER\n%d m" % final_score
	message_label.visible = true
	restart_button.visible = true
	left_button.visible = false
	right_button.visible = false
	_update_hud()

func _restart() -> void:
	get_tree().reload_current_scene()

func _update_hud() -> void:
	if is_instance_valid(score_label):
		score_label.text = "SCORE  %d m" % int(score)
	if is_instance_valid(best_label):
		best_label.text = "BEST  %d m" % best_score

func _load_best() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		best_score = int(config.get_value("score", "best", 0))

func _save_best() -> void:
	var config := ConfigFile.new()
	config.set_value("score", "best", best_score)
	config.save(SAVE_PATH)
