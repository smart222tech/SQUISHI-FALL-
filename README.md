# SQUISHI-FALL-

A clean, modern infographic titled "Squishy Mountain Fall — 2D Mobile Endless Runner (Godot 4 + GDScript)" on a light, dot-grid background with soft pastel blue and teal accents, structured into three main columns plus a bottom bar.
Top Banner & Header
 * Title bar: Rounded blue-to-teal gradient banner reading "Squishy Mountain Fall — 2D Mobile Endless Runner (Godot 4 + GDScript)", with a small pill badge in the top-right corner: squishy_mountain_fall.zip • Ready to Build & Run.
 * Subtitle: "Endless runner: squishy object falls down the mountain • Bounce physics • Random obstacles • Mobile controls • Distance-based score • Exportable .zip".
Left Column — Project Files & Structure + Features
 * PROJECT FILES & STRUCTURE (squishy_mountain_fall.zip):
   * project.godot
   * scenes/
     * Main.tscn — Main game scene & UI
     * Squishy.tscn — Player (RigidBody2D)
     * Obstacle.tscn — Obstacle prefab (RigidBody2D)
   * scripts/
     * Game.gd — Score, game over, spawning
     * Squishy.gd — Player movement & bounce physics
     * ObstacleSpawner.gd — Random obstacle spawner
   * assets/
     * squishy.png — Slime sprite
     * rock.png — Rock obstacle sprite
     * mountain_bg.png — Scrolling mountain background
     * ui_font.ttf — Pixel font for UI
 * FEATURES INCLUDED:
   * Squishy physics: gravity, bounce, squash & stretch effect
   * Mobile touch controls: left/right buttons for movement
   * Random obstacles spawn from top at intervals
   * Endless parallxx mountain background scrolls downward
   * Score increases with distance survived
   * Game Over screen + restart on tap
   * Mobile optimized: 1080×1920 portrait
Center Column — Gameplay Preview
 * A vertical mobile phone mockup showing a portrait 2D game screen over a dark, stylized mountain/forest background:
   * Top HUD: Two rounded dark pills — ▲ SCORE: 1523 m on the left and ▲ BEST: 2684 m on the right.
   * Character: A cute, light-blue/mint translucent slime character with a small smile, blush cheeks, and subtle highlights centered in the frame.
   * Bottom controls: Two large rounded blue touch buttons at the bottom: ◄ LEFT and RIGHT ►.
 * Caption below mockup: "Player falls continuously • Avoid rocks • Tap buttons to steer left/right • Score = meters survived".
Right Column — GDScript Code Samples
Three cards containing AI-garbled/pseudo-GDScript snippets (with noticeable typos in the image text):
 * Squishy.gd — Player Movement & Bounce: References extends RigidBody2D, move_force, bounce_damp, game, score, _integrate_forces-state(), move_right/move_left, apply_central_force, and squash stretch on collision scaling.
 * ObstaleStawner.gd — Random Obstacle Spawn: References extends Node2D, obstacle-scene, spawn_interval, timer, _reaty(), timer waint time, timer toimoot connent, _spawnt_obstacle, instantiate, randf rangn, and add chion(obs).
 * Game.gd — Score & Game Over: References extends Node, score labal, game_over ui, distance m, _process_delta(), update score, game over.:, visible = truce, and get treee, pauved = truce.
Bottom Setup & Tips Bar
 * SETUP: 1) Open Godot 4 and import project.godot | 2) Run Main.tscn to play | 3) Use Input Actions: "move_left" & "move_right" mapped to on-screen buttons | 4) Export for Android/iOS via Project > Export > Android/iOS
 * TIPS: Adjust gravity in Project Settings > Physics/2d > Dafault Gravity = 980 | All assets are placelecder, replace in /assets/ | Fully commented scripts included
 * Footer badge: MIT License • Clean • Mobile Ready • Endless Runner Template
Напрямую сгенерировать и отдать готовый .zip-файл сейчас не получится, но я подготовил для тебя готовый рабочий код по твоей схеме из картинки (Squishy Mountain Fall на Godot 4), а также четкий промпт для ChatGPT, если захочешь, чтобы он сам собрал архив или доработал детали.
(Примечание: на самой картинке код в примерах сгенерирован нейросетью с кучей синтаксических опечаток вроде add chion, truce, pauved, так что ниже — полностью исправленный и рабочий GDScript для Godot 4).
Вариант 1: Готовая структура и код (скопируй в проект и заливай на GitHub)
Создай папку squishy_mountain_fall, внутри неё папки scenes/, scripts/ и assets/, и разложи файлы так:
1. project.godot (в корень проекта)
config_version=5

[application]

config/name="Squishy Mountain Fall"
run/main_scene="res://scenes/Main.tscn"
config/features=PackedStringArray("4.2", "Mobile")

[display]

window/size/viewport_width=1080
window/size/viewport_height=1920
window/stretch/mode="canvas_items"
window/stretch/aspect="keep"
window/handheld/orientation=1

[input]

move_left={
"deadzone": 0.5,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":4194319,"physical_keycode":0,"key_label":0,"unicode":0,"echo":false,"script":null)]
}
move_right={
"deadzone": 0.5,
"events": [Object(InputEventKey,"resource_local_to_scene":false,"resource_name":"","device":-1,"window_id":0,"alt_pressed":false,"shift_pressed":false,"ctrl_pressed":false,"meta_pressed":false,"pressed":false,"keycode":4194321,"physical_keycode":0,"key_label":0,"unicode":0,"echo":false,"script":null)]
}

2. scripts/Squishy.gd
extends CharacterBody2D

@export var move_speed: float = 650.0
@export var smooth_accel: float = 10.0

signal hit_obstacle

func _physics_process(delta: float) -> void:
	var input_dir := Input.get_axis("move_left", "move_right")
	velocity.x = lerp(velocity.x, input_dir * move_speed, smooth_accel * delta)
	velocity.y = 0 # Слайм "падает" за счет движения фона и препятствий вверх
	
	# Эффект сквиша (растяжение при движении вбок)
	var target_scale := Vector2(1.0 + abs(input_dir) * 0.15, 1.0 - abs(input_dir) * 0.1)
	scale = scale.lerp(target_scale, 10.0 * delta)
	
	move_and_slide()
	
	# Ограничение в пределах экрана
	position.x = clamp(position.x, 80, 1000)

	# Проверка столкновений
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		if collision.get_collider().is_in_group("obstacles"):
			hit_obstacle.emit()

3. scripts/Obstacle.gd (повесь на сцену Obstacle.tscn)
extends StaticBody2D

@export var speed: float = 550.0

func _ready() -> void:
	add_to_group("obstacles")

func _process(delta: float) -> void:
	# Камни летят снизу вверх, создавая иллюзию падения
	position.y -= speed * delta
	if position.y < -200:
		queue_free()

4. scripts/ObstacleSpawner.gd
extends Node2D

@export var obstacle_scene: PackedScene
@export var spawn_interval: float = 1.2

var timer: Timer

func _ready() -> void:
	timer = Timer.new()
	timer.wait_time = spawn_interval
	timer.timeout.connect(_spawn_obstacle)
	add_child(timer)
	timer.start()

func _spawn_obstacle() -> void:
	if not obstacle_scene:
		return
	var obs = obstacle_scene.instantiate()
	var x_pos = randf_range(100, 980)
	obs.position = Vector2(x_pos, 2100) # Спавн за нижним краем экрана
	get_parent().add_child(obs)

func stop_spawning() -> void:
	timer.stop()

5. scripts/Game.gd
extends Node

@onready var score_label: Label = $UI/ScoreLabel
@onready var best_label: Label = $UI/BestLabel
@onready var game_over_panel: Control = $UI/GameOverPanel
@onready var spawner: Node2D = $ObstacleSpawner
@onready var player: CharacterBody2D = $Squishy

var distance: float = 0.0
var best_distance: float = 0.0
var is_game_over: bool = false

func _ready() -> void:
	game_over_panel.visible = false
	if player:
		player.hit_obstacle.connect(_on_game_over)
	# Загрузка рекорда (упрощенно)
	best_label.text = "BEST: %d m" % int(best_distance)

func _process(delta: float) -> void:
	if is_game_over:
		return
	distance += 15.0 * delta
	score_label.text = "SCORE: %d m" % int(distance)

func _on_game_over() -> void:
	if is_game_over:
		return
	is_game_over = true
	spawner.stop_spawning()
	if distance > best_distance:
		best_distance = distance
		best_label.text = "BEST: %d m" % int(best_distance)
	game_over_panel.visible = true
	get_tree().paused = true

func _on_restart_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

В assets/ просто закинь любые временные картинки (squishy.png, rock.png, mountain_bg.png), а в Godot настрой кнопки LEFT и RIGHT как TouchScreenButton, привязав к ним экшены move_left и move_right.
Вариант 2: Готовый промпт для ChatGPT (чтобы он сразу отдал .zip)
Скопируй и отправь ему это сообщение:
Создай для меня готовый к запуску проект мобильной игры "Squishy Mountain Fall" на движке Godot 4 (GDScript) и упакуй его в один скачиваемый .zip архив для загрузки на GitHub.

Требования к структуре и файлам:
squishy_mountain_fall.zip
├── project.godot (разрешение 1080x1920 портрет, Input Actions: move_left, move_right)
├── README.md (инструкция по запуску и экспорту на Android/iOS)
├── scenes/
│   ├── Main.tscn (основная сцена, UI с Score/Best, экран Game Over с кнопкой рестарта, экранные кнопки Left/Right)
│   ├── Squishy.tscn (игрок CharacterBody2D с коллизией)
│   └── Obstacle.tscn (препятствие-камень с коллизией)
├── scripts/
│   ├── Game.gd (подсчет дистанции в метрах, сохранение рекорда, логика Game Over и рестарта)
│   ├── Squishy.gd (плавное движение влево/вправо, эффект squash & stretch, обработка столкновений)
│   └── ObstacleSpawner.gd (рандомный спавн камней по таймеру)
│   └── Obstacle.gd (движение камней снизу вверх и удаление за экраном)
└── assets/ (сгенерируй через Python/Pillow простые цветные PNG-заглушки: милый зеленый слайм squishy.png, камень rock.png, темный фон гор mountain_bg.png)

Убедись, что все файлы .tscn и .gd синтаксически корректны для Godot 4.x и связаны друг с другом правильными путями (res://...). В конце дай ссылку на скачивание squishy_mountain_fall.zip.

