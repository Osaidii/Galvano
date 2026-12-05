extends Node2D

var shake_intensity := 0.0
var active_shake_time := 0.0
var shake_decay := 5.0
var shake_time := 0.0
var shake_time_speed := 20.0
var noise := FastNoiseLite.new()
var shake_camera: Camera2D

func _process(delta: float) -> void:
	if active_shake_time > 0:
		shake_time += delta * shake_time_speed
		active_shake_time -= delta
		if shake_camera:
			shake_camera.offset = Vector2(noise.get_noise_2d(shake_time, 0) * shake_intensity, noise.get_noise_2d(0, shake_time) * shake_intensity)
		shake_intensity = max(shake_intensity - shake_decay * delta, 0)
	else:
		if shake_camera:
			shake_camera.offset = lerp(shake_camera.offset, Vector2.ZERO, 10.5 * delta)

func screen_shake(intensity: int, time: float, camera: Camera2D) -> void:
	randomize()
	noise.seed = randi()
	noise.frequency = 2.0
	shake_intensity = intensity
	active_shake_time = time
	shake_time = 0.0
	shake_camera = camera

func freeze_frame(timescale: int, duration: float) -> void:
	Engine.time_scale = timescale
	await get_tree().create_timer(duration, true, false, true). timeout
	Engine.time_scale = 1.0

func hit_flash(duration: float, sprite: AnimatedSprite2D) -> void:
	sprite.material.set_shader_parameter("hit_flash_on", true)
	await get_tree().create_timer(duration).timeout
	sprite.material.set_shader_parameter("hit_flash_on", false)
