extends Area3D

var triggered = false
var ready_to_trigger = false

@onready var dialogue_layer = get_node("/root/Main/CanvasDialog")
@onready var racia_dialog = get_node("/root/Main/Player/RaciaDialog")
@onready var cinematic_hit = get_node("/root/Main/Player/CinematicHit")
@onready var cinematic_hit_while = get_node("/root/Main/Player/CinematicHitWhile")

func _ready():
	body_entered.connect(_on_body_entered)

func _process(_delta):
	if ready_to_trigger and not triggered:
		var bodies = get_overlapping_bodies()
		for body in bodies:
			if body.name == "Player":
				triggered = true
				_continue_dialog()
				break

func _on_body_entered(body):
	if triggered or not ready_to_trigger:
		return
	if body.name == "Player":
		triggered = true
		_continue_dialog()

func _continue_dialog():
	racia_dialog.play()
	dialogue_layer.start([Settings.t("pipe_1")])
	await get_tree().create_timer(4.0).timeout
	racia_dialog.stop()

	await get_tree().create_timer(3.0).timeout
	racia_dialog.play()
	dialogue_layer.start([Settings.t("pipe_2")])
	await get_tree().create_timer(2.5).timeout
	racia_dialog.stop()

	await get_tree().create_timer(5.0).timeout
	dialogue_layer.start([Settings.t("pipe_3")])

	await get_tree().create_timer(3.0).timeout
	dialogue_layer.start([Settings.t("pipe_4")])

	await get_tree().create_timer(4.0).timeout
	racia_dialog.play()
	dialogue_layer.start([Settings.t("pipe_5")])
	await get_tree().create_timer(2.0).timeout
	racia_dialog.stop()

	await get_tree().create_timer(1.5).timeout
	racia_dialog.play()
	dialogue_layer.start([Settings.t("pipe_6")])
	await get_tree().create_timer(2.0).timeout
	racia_dialog.stop()

	get_node("/root/Main/Player/BodyMusic").stop()
	cinematic_hit_while.play()

	var world_env = get_node("/root/Main/Build")
	world_env.environment.fog_light_color = Color(0, 0, 0)
	get_node("/root/Main/Build/SpotLight3D").visible = false

	await get_tree().create_timer(3.0).timeout
	racia_dialog.play()
	dialogue_layer.start([Settings.t("pipe_7")])
	await get_tree().create_timer(3.5).timeout
	racia_dialog.stop()

	await get_tree().create_timer(2.0).timeout
	dialogue_layer.start([Settings.t("pipe_8")])

	await get_tree().create_timer(3.0).timeout
	dialogue_layer.start([Settings.t("pipe_9")])

	await get_tree().create_timer(4.0).timeout
	dialogue_layer.start([Settings.t("pipe_10")])

	await get_tree().create_timer(4.0).timeout
	get_node("/root/Main/Build/Area3D").ready_to_trigger = true
	get_node("/root/Main/Build/Area3D").sleep_mode = true
	get_node("/root/Main/Build/Area3D")._start_pressure_timer()
