extends RichTextLabel
class_name FallingCode

@export var fall_speed := 60.0
var start_y := 0.0
var active := false

func _ready():
	start_y = position.y
	visible = false

func start(text: String):
	clear()
	append_text(text)
	position.y = start_y
	visible = true
	active = true

func stop():
	active = false
	visible = false
	clear()

func _process(delta):
	if active:
		position.y += fall_speed * delta
		if position.y > get_viewport_rect().size.y:
			stop()
