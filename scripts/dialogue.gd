
extends CanvasLayer

@onready var label = $ColorRect/Label
@onready var bar = $ColorRect

var lines = []
var current = 0
var full_text = ""
var displayed = ""
var char_index = 0
var typing = false
var type_speed = 0.075

var shake_timer = 0.0
var hide_timer = 0.0
var waiting_to_hide = false


func start(text_lines: Array):
	lines = text_lines
	current = 0
	bar.visible = true
	type_line()

func type_line():
	if current >= lines.size():
		return
	full_text = lines[current]
	displayed = ""
	char_index = 0
	typing = true
	waiting_to_hide = false
	hide_timer = 0.0

func _process(delta):
	if not bar.visible:
		return

	if typing:
		shake_timer += delta
		if shake_timer >= type_speed:
			shake_timer = 0.0
			if char_index < full_text.length():
				displayed += full_text[char_index]
				char_index += 1
				label.text = displayed
				label.position.x = randf_range(-2, 2)
				label.position.y = randf_range(-2, 2)
			else:
				typing = false
				label.position = Vector2.ZERO
				if current >= lines.size() - 1:
					waiting_to_hide = true
				else:
					pass

	if waiting_to_hide:
		hide_timer += delta
		if hide_timer >= 2.5:
			bar.visible = false
			waiting_to_hide = false

func _input(event):
	if not bar.visible:
		return
	if event.is_action_pressed("ui_accept"):
		if typing:
			displayed = full_text
			label.text = displayed
			char_index = full_text.length()
			typing = false
			label.position = Vector2.ZERO
			if current >= lines.size() - 1:
				waiting_to_hide = true
		elif not waiting_to_hide:
			current += 1
			type_line()

func _ready():bar.visible = false
