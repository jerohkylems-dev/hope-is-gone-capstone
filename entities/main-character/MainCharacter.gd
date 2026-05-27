extends CharacterBody2D
class_name MainCharacter

# =========================
# Signals
# =========================
signal health_changed(value)
signal died()

# =========================
# Movement constants
# =========================
const WALK_SPEED := 120.0
const CRAWL_SPEED := 60.0
const JUMP_VELOCITY := -400.0
const GRAVITY := 1200.0

# =========================
# Health
# =========================
@export var max_health := 100
var health := max_health

# =========================
# Attack
var can_attack := false
var laser_scene: PackedScene = null # Assigned when picking up weapon
@export var attack_cooldown := 0.5
var attack_timer: Timer
var is_attacking := false

# =========================
# State
var direction := 0.0
var is_crawling := false
var is_hurt := false
var can_take_damage := true

# =========================
# Nodes
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var invuln_timer: Timer = Timer.new()

# =========================
# Collision cache
var stand_size: Vector2
var stand_position: Vector2
var crawl_size: Vector2
var crawl_position: Vector2

# =========================
# Weapon pickup
var nearby_weapon: Node = null
@onready var pickup_label: Label = $"../UI/PickupLabel"

# =========================
func _ready() -> void:
	# Timers
	add_child(invuln_timer)
	invuln_timer.wait_time = 0.5
	invuln_timer.one_shot = true
	invuln_timer.timeout.connect(_on_invuln_timeout)

	attack_timer = Timer.new()
	attack_timer.wait_time = attack_cooldown
	attack_timer.one_shot = true
	add_child(attack_timer)

	# Collision sizes
	if collision.shape is RectangleShape2D:
		stand_size = collision.shape.size
		stand_position = collision.position
		crawl_size = Vector2(stand_size.x, stand_size.y * 0.5)
		crawl_position = stand_position + Vector2(0, stand_size.y * 0.25)

	if pickup_label:
		pickup_label.visible = false

# =========================
func _physics_process(delta: float) -> void:
	handle_input()
	apply_gravity(delta)
	update_collision_shape()
	move_and_slide()
	update_facing()
	update_animation()
	update_pickup_label()

# =========================
func handle_input() -> void:
	if is_hurt or is_attacking:
		velocity.x = 0
		return

	# Movement
	direction = Input.get_axis("ui_left", "ui_right")
	is_crawling = Input.is_action_pressed("crawl")
	var speed := CRAWL_SPEED if is_crawling else WALK_SPEED
	velocity.x = direction * speed

	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor() and not is_crawling:
		velocity.y = JUMP_VELOCITY

	# Attack
	if can_attack and Input.is_action_just_pressed("attack") and attack_timer.is_stopped():
		await _play_attack()

	# Pickup weapon
	if nearby_weapon and Input.is_action_just_pressed("interact"):
		_pickup_weapon()

# =========================
func _play_attack() -> void:
	if laser_scene == null:
		push_error("Laser scene NOT assigned!")
		return

	is_attacking = true

	# Play attack animation
	sprite.play("attack")
	sprite.frame = 0

	# Shoot laser
	var laser = laser_scene.instantiate()
	var offset := 20
	laser.global_position = global_position + Vector2(-offset if sprite.flip_h else offset, 0)
	laser.direction = Vector2.LEFT if sprite.flip_h else Vector2.RIGHT
	get_tree().current_scene.add_child(laser)
	attack_timer.start()

	# Calculate attack animation duration manually
	var frames = sprite.sprite_frames.get_frame_count("attack")
	var speed = sprite.sprite_frames.get_animation_speed("attack")
	var anim_len = frames / speed

	# Wait for the attack animation to finish
	var t := Timer.new()
	t.wait_time = anim_len
	t.one_shot = true
	add_child(t)
	t.start()
	await t.timeout

	is_attacking = false

# =========================
func _pickup_weapon() -> void:
	if nearby_weapon == null:
		return

	if nearby_weapon.has_meta("laser_scene"):
		laser_scene = nearby_weapon.get_meta("laser_scene")
	can_attack = true

	nearby_weapon.queue_free()
	nearby_weapon = null
	if pickup_label:
		pickup_label.visible = false

# =========================
func update_pickup_label() -> void:
	if pickup_label:
		pickup_label.visible = nearby_weapon != null

func _on_weapon_area_entered(area: Area2D) -> void:
	if area.name == "Weapon":
		nearby_weapon = area

func _on_weapon_area_exited(area: Area2D) -> void:
	if area == nearby_weapon:
		nearby_weapon = null

# =========================
func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta

func update_collision_shape() -> void:
	if not (collision.shape is RectangleShape2D):
		return
	if is_crawling:
		collision.shape.size = crawl_size
		collision.position = crawl_position
	else:
		collision.shape.size = stand_size
		collision.position = stand_position

func update_facing() -> void:
	if direction != 0:
		sprite.flip_h = direction < 0

func update_animation() -> void:
	if is_hurt or is_attacking:
		return
	if not is_on_floor():
		sprite.play("jump")
		return
	if is_crawling:
		sprite.play("crawl" if abs(velocity.x) > 5 else "crawl_idle")
		return
	sprite.play("walk" if abs(velocity.x) > 10 else "idle")

# =========================
func take_damage(amount: int, knockback_dir: Vector2 = Vector2.ZERO) -> void:
	if not can_take_damage:
		return
	can_take_damage = false
	is_hurt = true

	health -= amount
	health = clamp(health, 0, max_health)
	emit_signal("health_changed", health)

	if knockback_dir != Vector2.ZERO:
		velocity += knockback_dir.normalized() * 200
		velocity.y = -200

	sprite.play("damage")
	sprite.animation_finished.connect(_on_damage_finished, CONNECT_ONE_SHOT)
	invuln_timer.start()

	if health <= 0:
		die()

func _on_damage_finished() -> void:
	is_hurt = false

func _on_invuln_timeout() -> void:
	can_take_damage = true

func die() -> void:
	emit_signal("died")
	queue_free()
	
# =========================
# Allow weapon activation externally (for Level2)
# =========================
func enable_weapon(laser: PackedScene) -> void:
	laser_scene = laser
	can_attack = true
