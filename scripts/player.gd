extends CharacterBody3D

const SPEED = 1.0
const MOUSE_SENSITIVITY = 0.003

@export var step_delay: float = 0.55
@export var bob_freq: float = 2.0
@export var bob_amp: float = 0.05

var step_timer: float = 0.0
var is_moving: bool = false
var t_bob: float = 0.0
var intro_playing: bool = true

@onready var camera_pivot = $CameraPivot
@onready var footsteps_player = $FootstepsPlayer
@onready var camera = $CameraPivot/Camera3D

@export var anim_player: AnimationPlayer
@export var intro_camera: Camera3D

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	camera.start_sway(0.04, 1.2)
	intro_camera.current = true
	camera.current = false
	anim_player.animation_finished.connect(_on_animation_finished)

func _on_animation_finished(anim_name):
	if anim_name == "morning":
		intro_playing = false
		intro_camera.current = false
		camera.current = true

func _unhandled_input(event):
	if intro_playing:
		return
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		camera_pivot.rotation.x -= event.relative.y * MOUSE_SENSITIVITY
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-89), deg_to_rad(89))

func _physics_process(delta):
	if intro_playing:
		return
	if not is_on_floor():
		velocity += get_gravity() * delta

	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
	handle_footsteps(delta)
	handle_head_bob(delta)

func handle_footsteps(delta):
	var horizontal_velocity = Vector3(velocity.x, 0, velocity.z)
	
	if is_on_floor() and horizontal_velocity.length() > 0.1:
		if not is_moving:
			footsteps_player.play()
			is_moving = true
			step_timer = 0.0
		
		step_timer += delta
		
		if step_timer >= step_delay:
			footsteps_player.play()
			step_timer = 0.0
	else:
		is_moving = false
		step_timer = 0.0

func handle_head_bob(delta):
	var horizontal_velocity = Vector3(velocity.x, 0, velocity.z)
	
	if is_on_floor() and horizontal_velocity.length() > 0.1:
		t_bob += delta * 3.5
		
		var sway_x = sin(t_bob) * 0.02 + sin(t_bob * 0.3) * 0.01
		var sway_y = cos(t_bob * 0.7) * 0.02 + cos(t_bob * 0.4) * 0.01
		
		camera_pivot.position.x = lerp(camera_pivot.position.x, sway_x, 0.1)
		camera_pivot.position.y = lerp(camera_pivot.position.y, sway_y, 0.1)
		
		var tilt = sin(t_bob * 0.5) * 0.03
		camera_pivot.rotation.z = lerp(camera_pivot.rotation.z, tilt, 0.1)
	else:
		t_bob = 0
		camera_pivot.position.x = lerp(camera_pivot.position.x, 0.0, delta * 3.0)
		camera_pivot.position.y = lerp(camera_pivot.position.y, 0.0, delta * 3.0)
		camera_pivot.rotation.z = lerp(camera_pivot.rotation.z, 0.0, delta * 3.0)
