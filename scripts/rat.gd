class_name Rat
extends CharacterBody2D

const METAL = preload("uid://dbe3y0ijfeduo")

@onready var sprite: AnimatedSprite2D = %Sprite
@onready var collision: CollisionShape2D = %Collision
@onready var background_bar: ProgressBar = %"Background Bar"
@onready var health_bar: ProgressBar = %"Health Bar"
@onready var invincibility_timer: Timer = %"Invincibility Timer"
@onready var attack_cooldown: Timer = $"Attack Cooldown"
@onready var floor_checker: RayCast2D = %"Floor Checker"
@onready var hit_run_cooldown: Timer = %"Hit Run Cooldown"

var direction: float
var health := 0.0
var health_tween: Tween
var is_moving := false
var can_take_damage := true
var was_in_air := false
var fall_start_y := 0.0
var special_anim_playing := false
var is_dead := false
var player: Player
var player_in_range := false
var is_attacking := false
var player_was_in_range := false
var last_moving_dir := 0.0
var keep_moving_time := 0.0
var run_away := false
var still_for_cd := false
var added_exception := false

signal got_hit(change: float, shooter: Player)

func change_health(change: float, shooter: Player = null) -> void:
	if !can_take_damage:
		return
	health += change
	update_health_bar()
	health_bar.value = health
	invincibility_timer.start()
	can_take_damage = false
	if change < -4.9:
		GameJuice.hit_flash(0.05, sprite)
		GameJuice.freeze_frame(0.1, 0.05)
	if health <= 0.0:
		die()
	else:
		special_anim_playing = true
		sprite.play("hit")
		hit_run_cooldown.start()
	if !player and shooter:
		player = shooter
		player_in_range = true

func attack() -> void:
	if not player or is_attacking or is_dead:
		return
	if !(abs(player.global_position.x - global_position.x) <= Variables.RAT_ATTACK_RANGE):
		return
	is_attacking = true
	sprite.play("attack")
	special_anim_playing = true
	direction = signf(player.global_position.x - global_position.x)
	last_moving_dir = direction
	var target_speed := direction * Variables.RAT_SPEED * 0.7
	var accel: float = Variables.RAT_ACCELERATION if direction else 1.0 * 0.01
	var weight := 1.0 - exp(-accel * get_process_delta_time())
	velocity.x = lerp(velocity.x, target_speed, weight)
	if is_on_floor():
		velocity.y = -100
	run_away = true
	attack_cooldown.start()

func update_health_bar() -> void:
	var health_for_check := health
	await get_tree().create_timer(0.5).timeout
	if health_for_check != health:
		return
	if health_tween and health_tween.is_valid():
		health_tween.kill()
	health_tween = create_tween()
	health_tween.set_trans(Tween.TRANS_LINEAR)
	health_tween.set_ease(Tween.EASE_IN_OUT) 
	health_tween.tween_property(background_bar, "value", health, 1.0).set_trans(Tween.TRANS_LINEAR)

func die() -> void:
	if is_dead:
		return
	is_dead = true
	var instance := METAL.instantiate()
	instance.global_position = global_position
	instance.global_position.y -= 10
	if player:
		instance.add_collision_exception_with(player)
		get_tree().root.call_deferred("add_child", instance)
	sprite.play("die")
	await get_tree().create_timer(2.0).timeout
	queue_free()

func _ready() -> void:
	got_hit.connect(change_health)
	health = Variables.RAT_HEALTH
	health_bar.value = Variables.RAT_HEALTH
	health_bar.max_value = Variables.RAT_HEALTH
	attack_cooldown.wait_time = Variables.RAT_COOLDOWN

func _physics_process(delta: float) -> void:
	_movement(delta)
	_face_direction()
	_anims()
	_apply_fall_damage()
	_add_gravity_and_limit_velo(delta)
	move_and_slide()

func _movement(delta: float) -> void:
	if is_dead:
		velocity *= 0.6
		return
	if !hit_run_cooldown.is_stopped():
		velocity.x = 0
	is_moving = false
	if keep_moving_time > 0.0:
		keep_moving_time -= delta
		is_moving = true
	still_for_cd = false
	var in_range := player != null and player_in_range
	var target_speed := 0.0
	if run_away:
		target_speed = direction * Variables.RAT_SPEED
	elif in_range:
		var dist := Vector2(abs(player.global_position.x - global_position.x), abs(player.global_position.y - global_position.y))
		if dist.x > Variables.RAT_STOP_AWAY:
			direction = signf(player.global_position.x - global_position.x)
			last_moving_dir = direction
			is_moving = direction != 0.0
			keep_moving_time = Variables.OUT_RANGE_SEARCHING_TIME
			target_speed = direction * Variables.RAT_SPEED
			player_was_in_range = true
		if dist.x <= Variables.RAT_STOP_AWAY and dist.y <= Variables.RAT_STOP_AWAY and not run_away:
			attack()
	elif keep_moving_time > 0.0:
		direction = last_moving_dir
		target_speed = last_moving_dir * Variables.RAT_SPEED
	if direction != 0.0 and is_on_floor():
		floor_checker.position.x = 30.0 * signf(direction)
	if is_moving and is_on_floor() and not floor_checker.is_colliding():
		still_for_cd = true
		is_moving = false
		velocity.x = move_toward(velocity.x, 0.0, Variables.RAT_ACCELERATION * delta * 10)
		return
	if still_for_cd:
		is_moving = false
	if is_attacking:
		return
	var accel: float = Variables.RAT_ACCELERATION if direction else 1.0 * 0.01
	var weight := 1.0 - exp(-accel * delta)
	velocity.x = lerp(velocity.x, target_speed, weight)

func _anims() -> void:
	if special_anim_playing or is_dead:
		return
	elif !is_on_floor():
		sprite.play("jump")
	else:
		sprite.play("idle")

func _apply_fall_damage() -> void:
	if is_on_floor():
		if was_in_air:
			var fall_distance: float = abs(fall_start_y - global_position.y)
			if fall_distance >= Variables.RAT_FALL_DAMAGE_LIMIT:
				var damage: float = (fall_distance - Variables.RAT_FALL_DAMAGE_LIMIT) / 8
				damage = pow(damage, 1.5)
				change_health(-damage)
			was_in_air = false
	else:
		if !was_in_air or velocity.y < 0.0:
			fall_start_y = global_position.y
		was_in_air = true

func _face_direction() -> void:
	if is_dead:
		return
	if direction < 0 and is_on_floor():
		sprite.flip_h = true
		floor_checker.position.x = -30
	if direction > 0 and is_on_floor():
		sprite.flip_h = false
		floor_checker.position.x = 30

func _add_gravity_and_limit_velo(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	elif velocity.y > 0.0:
		velocity.y = 0.0
	if not is_attacking:
		velocity.x = clampf(velocity.x, -Variables.RAT_MAX_VELOCITY.x, Variables.RAT_MAX_VELOCITY.x)
	velocity.y = clampf(velocity.y, -Variables.RAT_MAX_VELOCITY.y, Variables.RAT_MAX_VELOCITY.y)

func _on_invincibility_timer_timeout() -> void:
	can_take_damage = true

func _on_animation_finished() -> void:
	if special_anim_playing:
		special_anim_playing = false
	if is_attacking:
		is_attacking = false

func _on_check_zone_body_entered(body: Node2D) -> void:
	if body is Player:
		player = body
		if !added_exception:
			add_collision_exception_with(body)
			added_exception = true
		player_in_range = true

func _on_check_zone_body_exited(body: Node2D) -> void:
	if body is Player:
		player = null
		player_in_range = false

func _on_attack_cooldown_timeout() -> void:
	run_away = false
	if player and not player_in_range:
		player = null

func _on_hitbox_area_entered(area: Area2D) -> void:
	if area.get_parent() is Player and area.name == "Hurtbox":
		area.get_parent().got_hit.emit(-Variables.RAT_DAMAGE)
