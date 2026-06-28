extends Node

var language = "en"
var dialogs = {}
var volume: float = 1.0
var notify_running: bool = false

func _ready():
	var file = FileAccess.open("res://scripts/dialogs.json", FileAccess.READ)
	var json = JSON.new()
	json.parse(file.get_as_text())
	dialogs = json.get_data()
	file.close()

func t(key: String) -> String:
	return dialogs[language][key]

func set_language(lang: String):
	language = lang

func show_notify(text: String):
	var label = get_node("/root/Main/CanvasLayerNotify/LabelNotify")
	label.text = text
	label.visible = true
	notify_running = true
	await get_tree().create_timer(2.5).timeout
	if notify_running:
		label.visible = false
		notify_running = false

func set_volume(val: float):
	volume = val
	AudioServer.set_bus_volume_db(0, linear_to_db(val))
	notify_running = false
	show_notify('volume : ' + str(int(volume * 50)) + "%")

func _input(event):
	if get_tree().current_scene.scene_file_path == "res://scenes/end.tscn":
		return
		
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			get_tree().quit()
		if event.keycode == KEY_F1:
			swap_language()
			notify_running = false
			show_notify("language dialogs : " + language.to_upper())

	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			set_volume(clamp(volume + 0.1, 0.0, 2.0))
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			set_volume(clamp(volume - 0.1, 0.0, 2.0))

func swap_language():
	if language == "ru":
		set_language("en")
	else:
		set_language("ru")
