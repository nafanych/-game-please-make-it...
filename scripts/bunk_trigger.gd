extends Area3D

var triggered = false
var ready_to_trigger = false

@onready var dialogue_layer = get_node("/root/Main/CanvasDialog")
@onready var racia_dialog = get_node("/root/Main/Player/RaciaDialog")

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
