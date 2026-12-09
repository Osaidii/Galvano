extends Node2D

const DAMAGE_INDICATOR = preload("uid://dbtygkn2gx5qh")
const DUST = preload("uid://ddfrt23b7d6qc")

var shake_intensity := 0.0
var active_shake_time := 0.0
var shake_decay := 5.0
var shake_time := 0.0
var shake_time_speed := 20.0
var noise := FastNoiseLite.new()
var shake_camera: Camera2D
var dust_spawned := false
var squish_tween: Tween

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

func screen_shake(intensity: float, time: float, camera: Camera2D) -> void:
	if active_shake_time > 0 and shake_intensity > intensity:
		return
	randomize()
	noise.seed = randi()
	noise.frequency = 2.0
	shake_intensity = intensity
	active_shake_time = time
	shake_time = 0.0
	shake_camera = camera

func freeze_frame(timescale: float, duration: float) -> void:
	Engine.time_scale = timescale
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0

func damage_indicator(damage: int, parent: Node, critical := false) -> void:
	var instance := DAMAGE_INDICATOR.instantiate()
	instance.text = str(abs(damage))
	if critical:
		instance.add_theme_color_override("font_color", Color(1.0, 0.0, 0.0, 1.0))
	instance.z_index = 50
	parent.add_child(instance)
	instance.reset_size()
	instance.position -= Vector2((instance.size.x / 2.0) + randi_range(-10, 10), instance.size.y + 5)
	var target_rise_pos:Vector2 = instance.position + Vector2(randf_range(-5.0, 5.0), randf_range(-22.0, -16.0))
	var tween_length: float = 0.92
	var tween := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(instance, "position", target_rise_pos, tween_length)
	tween.parallel().tween_property(instance, "scale", Vector2.ONE * 1.35, tween_length)
	tween.parallel().tween_property(instance, "modulate:a", 0.0, tween_length).connect("finished", instance.queue_free)

func dust_particles(spawn_position: Vector2, parent: Node, side := 0) -> void:
	if dust_spawned:
		return
	var instance := DUST.instantiate()
	instance.global_position = spawn_position
	instance.z_index += 1
	parent.add_child(instance)
	match side:
		-1:
			instance.play("half dust")
		0:
			instance.play("full dust")
		1:
			instance.play("half dust")
			instance.flip_h = true
	dust_spawned = true
	await get_tree().create_timer(0.4).timeout
	instance.queue_free()
	dust_spawned = false

func squish_and_stretch(squish: bool, node: Node2D) -> void:
	if node == null or squish_tween != null:
		return
	var current_scale := node.scale
	node.scale = Vector2(node.scale.x * 0.7, node.scale.y * 1.3) if squish else Vector2(node.scale.x * 1.3, node.scale.y * 0.7)
	squish_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	squish_tween.tween_property(node, "scale", current_scale, 0.25)
	await squish_tween.finished
	squish_tween = null

func hit_flash(duration: float, sprite: AnimatedSprite2D) -> void:
	var mat := sprite.material as ShaderMaterial
	if mat:
		mat.set_shader_parameter("hit_flash_on", true)
		await get_tree().create_timer(duration).timeout
		mat.set_shader_parameter("hit_flash_on", false)
