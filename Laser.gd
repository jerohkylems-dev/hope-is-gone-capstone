extends Area2D
class_name Laser

@export var speed := 400
@export var damage := 10
var direction := Vector2.RIGHT

func _ready() -> void:
	await get_tree().process_frame
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

	if global_position.x < -200 or global_position.x > 6000:
		queue_free()

func _on_body_entered(body: Node) -> void:
	if body is MainCharacter:
		return

	if body is Enemy1:
		body.take_damage(damage, Vector2(direction.x, -0.5))
		queue_free()
