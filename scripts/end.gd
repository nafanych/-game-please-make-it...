extends Node

@onready var label = $CanvasLayer/Label

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	label.text = ""
	await get_tree().create_timer(15.0).timeout
	await type_text("Make it\nby nafanych\n\nThis is my first game! Thanks a lot for the playthrough :)")
	await get_tree().create_timer(5.0).timeout
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func type_text(text: String):
	for i in text.length():
		label.text += text[i]
		label.position.x = randf_range(-2, 2)
		label.position.y = randf_range(-2, 2)
		await get_tree().create_timer(0.07).timeout
	label.position = Vector2.ZERO

func shake_loop():
	while true:
		label.position.x = randf_range(-1, 1)
		label.position.y = randf_range(-1, 1)
		await get_tree().create_timer(0.05).timeout
