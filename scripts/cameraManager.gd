extends Camera3D

var shake_intensity: float = 0.0
var shake_decay: float = 5.0

var sway_intensity: float = 0.0
var sway_speed: float = 1.0
var noise: FastNoiseLite
var noise_time: float = 0.0

func _ready() -> void:
	noise = FastNoiseLite.new()
	noise.seed = randi()
	noise.frequency = 0.1

func _process(delta: float) -> void:
	var final_offset = Vector2.ZERO
	
	if shake_intensity > 0.0:
		shake_intensity = move_toward(shake_intensity, 0.0, shake_decay * delta)
		final_offset += Vector2(
			randf_range(-shake_intensity, shake_intensity),
			randf_range(-shake_intensity, shake_intensity)
		)
	
	if sway_intensity > 0.0:
		noise_time += delta * sway_speed
		final_offset += Vector2(
			noise.get_noise_1d(noise_time) * sway_intensity,
			noise.get_noise_1d(noise_time + 100.0) * sway_intensity
		)
		
	h_offset = final_offset.x
	v_offset = final_offset.y

func start_shake(intensity: float, decay: float = 5.0) -> void:
	shake_intensity = intensity
	shake_decay = decay

func stop_shake() -> void:
	shake_intensity = 0.0

func start_sway(intensity: float, speed: float = 1.0) -> void:
	sway_intensity = intensity
	sway_speed = speed

func stop_sway() -> void:
	sway_intensity = 0.0

func stop_all() -> void:
	shake_intensity = 0.0
	sway_intensity = 0.0
	h_offset = 0.0
	v_offset = 0.0