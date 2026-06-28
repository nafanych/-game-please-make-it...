extends Area3D

var triggered = false
var ready_to_trigger = false
var sleep_mode: bool = false

@onready var dialogue_layer = get_node("/root/Main/CanvasDialog")
@onready var racia_dialog = get_node("/root/Main/Player/RaciaDialog")
@onready var label_notify = get_node("/root/Main/CanvasLayerNotify/LabelNotify")
@onready var camera = get_node("/root/Main/Player/CameraPivot/Camera3D")

func _ready():
	body_entered.connect(_on_body_entered)
	label_notify.visible = false

func _process(_delta):
	if ready_to_trigger and not triggered:
		var bodies = get_overlapping_bodies()
		for body in bodies:
			if body.name == "Player":
				triggered = true
				_continue_dialog()
				break

	if sleep_mode:
		var bodies = get_overlapping_bodies()
		var player_inside = false
		for body in bodies:
			if body.name == "Player":
				player_inside = true
				break

		label_notify.text = "[ E ] - Sleep"
		label_notify.visible = player_inside

		if player_inside and Input.is_action_just_pressed("interact"):
			_start_sleep()

func _on_body_entered(body):
	if triggered or not ready_to_trigger:
		return
	if body.name == "Player":
		triggered = true
		_continue_dialog()

func _start_sleep():
	sleep_mode = false
	label_notify.visible = false
	dialogue_layer.bar.visible = false
	get_node("/root/Main/Player").set_process(false)
	get_node("/root/Main/Player").set_physics_process(false)
	get_node("/root/Main/Player/CameraPivot/Camera3D/HandPosition").visible = false
	get_node("/root/Main/Player/CameraPivot/Camera3D").current = false
	get_node("/root/Main/CameraAnimationStart").current = true
	var anim = get_node("/root/Main/CameraAnimationStart/AnimationPlayer")
	anim.play("sleep")
	anim.animation_finished.connect(_on_sleep_finished)

func _on_sleep_finished(anim_name):
	if anim_name == "sleep":
		get_tree().change_scene_to_file("res://scenes/end.tscn")

func _start_pressure_timer():
	await get_tree().create_timer(15.0).timeout
	if not sleep_mode:
		return

	camera.start_shake(0.05, 0.0)

	for i in 2:
		if not sleep_mode:
			camera.stop_all()
			return
		dialogue_layer.start([Settings.t("pressure")])
		await get_tree().create_timer(5.0).timeout

	if sleep_mode:
		sleep_mode = false
		label_notify.visible = false
		camera.stop_all()
		racia_dialog.stop()
		get_node("/root/Main/Player/CinematicHitWhile").stop()
		
		var world_env = get_node("/root/Main/Build")
		world_env.environment.fog_light_color = Color(0.283, 0.283, 0.283)
		get_node("/root/Main/Build/SpotLight3D").visible = true
		
		await get_tree().create_timer(1.0).timeout
		racia_dialog.play()
		dialogue_layer.start([Settings.t("pressure_end")])
		await get_tree().create_timer(2.5).timeout
		camera.start_shake(0.20, 0.0)
		await get_tree().create_timer(1.5).timeout
		racia_dialog.stop()
		get_tree().reload_current_scene()

func _continue_dialog():
	dialogue_layer.start([Settings.t("bunk_1")])

	await get_tree().create_timer(3.0).timeout
	dialogue_layer.start([Settings.t("bunk_2")])

	await get_tree().create_timer(4.0).timeout
	dialogue_layer.start([Settings.t("bunk_3")])

	await get_tree().create_timer(4.5).timeout
	racia_dialog.play()
	dialogue_layer.start([Settings.t("bunk_4")])
	await get_tree().create_timer(1.5).timeout
	racia_dialog.stop()

	await get_tree().create_timer(1.5).timeout
	racia_dialog.play()
	dialogue_layer.start([Settings.t("bunk_5")])
	await get_tree().create_timer(2.7).timeout
	racia_dialog.stop()
	get_node("/root/Main/Player/CinematicHit").play()

	await get_tree().create_timer(3.0).timeout
	dialogue_layer.start([Settings.t("bunk_6")])

	await get_tree().create_timer(4.0).timeout
	racia_dialog.play()
	dialogue_layer.start([Settings.t("bunk_7")])
	await get_tree().create_timer(4.0).timeout
	racia_dialog.stop()

	await get_tree().create_timer(3.0).timeout
	racia_dialog.play()
	dialogue_layer.start([Settings.t("bunk_8")])
	await get_tree().create_timer(2.5).timeout
	racia_dialog.stop()

	await get_tree().create_timer(1.5).timeout
	dialogue_layer.start([Settings.t("bunk_9")])

	await get_tree().create_timer(4.0).timeout
	racia_dialog.play()
	dialogue_layer.start([Settings.t("bunk_10")])
	await get_tree().create_timer(3.0).timeout
	racia_dialog.stop()

	await get_tree().create_timer(2.0).timeout
	racia_dialog.play()
	dialogue_layer.start([Settings.t("bunk_11")])
	await get_tree().create_timer(3.5).timeout
	racia_dialog.stop()

	await get_tree().create_timer(1.5).timeout
	dialogue_layer.start([Settings.t("bunk_12")])

	await get_tree().create_timer(3.0).timeout
	racia_dialog.play()
	dialogue_layer.start([Settings.t("bunk_13")])
	await get_tree().create_timer(3.0).timeout
	racia_dialog.stop()

	get_node("/root/Main/Build/Area3D2").ready_to_trigger = true