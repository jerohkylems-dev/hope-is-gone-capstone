extends Control

@onready var credits_label: RichTextLabel = $RichTextLabel
@onready var scroll_timer: Timer = $Timer

@export var scroll_speed := 50.0  # pixels per second

func _ready():
	credits_label.bbcode_enabled = true
	credits_label.clear()
	credits_label.append_bbcode("[center][color=white][size=24]CAPSTONE PROJECT\n\nBy: Your Name\n\nSpecial Thanks:\n- Teacher\n- Friends\n\nTHE END[/size][/color][/center]")
	scroll_timer.start()

func _process(delta: float):
	if credits_label.rect_position.y + credits_label.rect_size.y > 0:
		credits_label.rect_position.y -= scroll_speed * delta
