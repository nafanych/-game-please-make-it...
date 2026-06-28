extends Node

var racia_picked: bool = false
var is_blinking: bool = false

@onready var camera = get_parent().get_node("CameraPivot/Camera3D")
@onready var hand_position = get_parent().get_node("CameraPivot/Camera3D/HandPosition")
@onready var dialogue_layer = get_node("/root/Main/CanvasDialog")

@onready var horror_light: OmniLight3D = get_node("/root/Main/TriggerRacia/RaciaLight")
@onready var horror_sound: AudioStreamPlayer3D = get_node("/root/Main/TriggerRacia/HorrorWarningPlayer")
@onready var horror_timer: Timer = get_node("/root/Main/TriggerRacia/HorrorTimer")
@onready var racia_danger_sound: AudioStreamPlayer3D = get_node("/root/Main/TriggerRacia/RaciaDangerPlayer")
@onready var racia = get_node("/root/Main/TriggerRacia/RaciaObject")
@onready var racia_dialog = get_node("/root/Main/Player/RaciaDialog")

func _ready():
	if horror_light:
		horror_light.light_energy = 0.0

	var trigger = get_node("/root/Main/TriggerRacia")
	if trigger:
		trigger.body_entered.connect(_on_trigger_body_entered)

func start_horror_timer():
	if horror_timer:
		horror_timer.timeout.connect(_on_horror_timer_timeout)
		horror_timer.start()

func _on_horror_timer_timeout():
	if racia_picked:
		return
	if horror_sound:
		horror_sound.play()
	is_blinking = true
	blink_loop()
	dialogue_layer.start([Settings.t("hint_1")])

	await get_tree().create_timer(20.0).timeout
	if not racia_picked:
		dialogue_layer.start([Settings.t("hint_2")])

	await get_tree().create_timer(10.0).timeout
	if not racia_picked:
		_start_danger_mode()

func _start_danger_mode():
	racia_picked = true
	is_blinking = false

	if horror_light:
		horror_light.light_color = Color(1, 0, 0)
		horror_light.light_energy = 2.0
	if horror_sound:
		horror_sound.stop()
	if racia_danger_sound:
		racia_danger_sound.play()

	_shake_escalate()

	await get_tree().create_timer(4.0).timeout
	get_tree().reload_current_scene()

func _shake_escalate():
	var elapsed = 0.0
	var duration = 5.0
	while elapsed < duration:
		var intensity = lerp(0.02, 0.3, elapsed / duration)
		camera.start_shake(intensity, 0.0)
		elapsed += 0.1
		await get_tree().create_timer(0.1).timeout

func blink_loop():
	while is_blinking and not racia_picked:
		if horror_light:
			horror_light.light_energy = 0.4
		if horror_sound and not horror_sound.playing:
			horror_sound.play()
		await get_tree().create_timer(0.3).timeout
		if not is_blinking or racia_picked:
			break
		if horror_light:
			horror_light.light_energy = 0.0
		await get_tree().create_timer(0.3).timeout

	if horror_light:
		horror_light.light_energy = 0.0
	if horror_sound:
		horror_sound.stop()

func _on_trigger_body_entered(body):
	if body == get_parent():
		if racia_picked:
			return
		racia_picked = true
		is_blinking = false
		startDialog()
		if horror_light:
			horror_light.light_energy = 0.0
		if horror_sound:
			horror_sound.stop()
		camera.stop_all()
		if racia:
			racia.reparent(hand_position, false)
			racia.position = Vector3(-0.492716, 0.132729, 0.16303)
			racia.rotation = Vector3(0.0, 5.045451, 0.0)

func startDialog():
	await get_tree().create_timer(1.2).timeout
	dialogue_layer.start([Settings.t("start_1")])

	await get_tree().create_timer(5.0).timeout
	racia_dialog.play()
	dialogue_layer.start([Settings.t("start_2")])
	await get_tree().create_timer(2.5).timeout
	racia_dialog.stop()

	await get_tree().create_timer(0.5).timeout
	racia_dialog.play()
	dialogue_layer.start([Settings.t("start_3")])
	await get_tree().create_timer(2.0).timeout
	racia_dialog.stop()

	await get_tree().create_timer(1.0).timeout
	dialogue_layer.start([Settings.t("start_4")])

	await get_tree().create_timer(4.0).timeout
	racia_dialog.play()
	dialogue_layer.start([Settings.t("start_5")])
	await get_tree().create_timer(4.0).timeout
	racia_dialog.stop()

	await get_tree().create_timer(1.0).timeout
	racia_dialog.play()
	dialogue_layer.start([Settings.t("start_6")])
	await get_tree().create_timer(5.0).timeout
	racia_dialog.stop()

	await get_tree().create_timer(5.5).timeout
	dialogue_layer.start([Settings.t("start_7")])

	await get_tree().create_timer(2.0).timeout
	dialogue_layer.start([Settings.t("start_8")])

	await get_tree().create_timer(5.0).timeout
	racia_dialog.play()
	dialogue_layer.start([Settings.t("start_9")])
	await get_tree().create_timer(1.5).timeout
	racia_dialog.stop()

	await get_tree().create_timer(1.5).timeout
	racia_dialog.play()
	dialogue_layer.start([Settings.t("start_10")])
	await get_tree().create_timer(4.0).timeout
	racia_dialog.stop()

	get_node("/root/Main/Build/Area3D").ready_to_trigger = true
