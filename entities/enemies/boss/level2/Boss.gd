extends AnimatedSprite2D
class_name Boss

# =========================
# Signals
# =========================
signal health_changed(current, max)
signal defeated

# =========================
# Health
# =========================
@export var max_health := 300
var health := max_health

# =========================
# Nodes
# =========================
@onready var health_bar: Sprite2D = $HealthBar

# =========================
func _ready() -> void:
	play("default")
	_update_health_bar()

# =========================
# Damage from player typing
# =========================
func take_damage(amount: int) -> void:
	if health <= 0:
		return

	health -= amount
	health = clamp(health, 0, max_health)

	_update_health_bar()
	emit_signal("health_changed", health, max_health)
	play("hurt")

	if health <= 0:
		_die()  # call private function _die()

# =========================
# Boss turn attack
# =========================
func attack_player(player: MainCharacter) -> void:
	play("attack")
	await get_tree().create_timer(0.6).timeout
	player.take_damage(15)
	play("default")

# =========================
# Private die function
# =========================
func _die() -> void:
	play("death")
	emit_signal("defeated")

# =========================
# Update health bar scale
# =========================
func _update_health_bar() -> void:
	if health_bar:
		var ratio := float(health) / max_health
		health_bar.scale.x = ratio
