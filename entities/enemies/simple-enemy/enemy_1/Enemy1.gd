extends CharacterBody2D
class_name Enemy1

# ==========================
# Enemy stats
# ==========================
@export var max_health := 20
var health := max_health
@export var speed := 50.0
@export var chase_speed := 50.0
@export var damage := 5
@export var chase_range := 200.0
@export var loop_patrol := true
@export var patrol_pause_time := 0.5
@export var gravity := 400.0

# ==========================
# Nodes
# ==========================
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox
@onready var path_follow: PathFollow2D = $Path2D/PathFollow2D

# ==========================
# State
# ==========================
var player: MainCharacter
var touching_player: bool = false
var is_paused: bool = false

var damage_timer: Timer
var pause_timer: Timer

# ==========================
# Ready
# ==========================
func _ready() -> void:
	player = get_tree().get_current_scene().get_node_or_null("MainCharacter")

	hitbox.body_entered.connect(_on_body_entered)
	hitbox.body_exited.connect(_on_body_exited)

	# Damage timer
	damage_timer = Timer.new()
	damage_timer.wait_time = 0.5
	damage_timer.one_shot = false
	damage_timer.timeout.connect(_deal_damage)
	add_child(damage_timer)

	# Pause timer
	pause_timer = Timer.new()
	pause_timer.wait_time = patrol_pause_time
	pause_timer.one_shot = true
	pause_timer.timeout.connect(_on_pause_timeout)
	add_child(pause_timer)

	path_follow.progress = 0.0

# ==========================
# Physics
# ==========================
func _physics_process(delta: float) -> void:
	if not player:
		return

	var distance_to_player = global_position.distance_to(player.global_position)

	if distance_to_player <= chase_range:
		_chase_player(delta)
	else:
		if not is_paused:
			_patrol_along_path(delta)

	# Gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0

	move_and_slide()

# ==========================
# Chase Player
# ==========================
func _chase_player(delta: float) -> void:
	var dir = (player.global_position - global_position).normalized()
	velocity.x = dir.x * chase_speed
	sprite.flip_h = velocity.x < 0
	sprite.play("walk")

# ==========================
# Patrol Path
# ==========================
func _patrol_along_path(delta: float) -> void:
	var path2d = path_follow.get_parent() as Path2D
	var path_length = path2d.curve.get_baked_length()
	var target_pos = path_follow.global_position
	var dir_vector = target_pos - global_position

	if dir_vector.x != 0:
		velocity.x = sign(dir_vector.x) * speed
	else:
		velocity.x = 0

	sprite.flip_h = velocity.x < 0
	sprite.play("walk")

	path_follow.progress += (speed * delta) / path_length

	if loop_patrol:
		path_follow.progress = fmod(path_follow.progress, 1.0)
	else:
		if path_follow.progress >= 1.0 or path_follow.progress <= 0.0:
			is_paused = true
			velocity.x = 0
			sprite.play("idle")
			pause_timer.start()

func _on_pause_timeout() -> void:
	is_paused = false

# ==========================
# Hitbox & Damage to Player
# ==========================
func _on_body_entered(body: Node) -> void:
	if body == player:
		touching_player = true
		if damage_timer.is_stopped():
			damage_timer.start()

func _on_body_exited(body: Node) -> void:
	if body == player:
		touching_player = false
		damage_timer.stop()

func _deal_damage() -> void:
	if touching_player and player and player.can_take_damage:
		var knockback_dir = (player.global_position - global_position).normalized()
		player.take_damage(damage, knockback_dir)

# ==========================
# Take damage from lasers
# ==========================
func take_damage(amount: int, knockback_dir: Vector2 = Vector2.ZERO) -> void:
	health -= amount
	if knockback_dir != Vector2.ZERO:
		velocity += knockback_dir.normalized() * 150
		velocity.y = -150

	# Play damage animation
	sprite.play("damage")  # Make sure you have a "damage" animation
	if health <= 0:
		die()

func die() -> void:
	queue_free()
