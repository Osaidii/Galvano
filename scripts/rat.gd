class_name Rat
extends CharacterBody2D

@onready var sprite: AnimatedSprite2D = %Sprite
@onready var collision: CollisionShape2D = %Collision
@onready var background_bar: ProgressBar = %"Background Bar"
@onready var health_bar: ProgressBar = %"Health Bar"
@onready var invincibility_timer: Timer = %"Invincibility Timer"

var direction: float
var is_moving := false
var health := 0.0
var health_tween: Tween
var can_take_damage := true
var was_in_air := false
var fall_start_y := 0.0
var special_anim_playing := false
var is_dead := false
var player: Player
var player_in_range := false
var is_attacking := false

func change_health(change: float) -> void:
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

func attack() -> void:
	if !(abs(player.global_position.x - global_position.x) <= Variables.RAT_ATTACK_RANGE) and player and !is_attacking:
		return
	is_attacking = true
	sprite.play("attack")
	special_anim_playing = true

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
	sprite.play("die")
	collision.disabled = true
	await get_tree().create_timer(2.0).timeout
	queue_free()

func _ready() -> void:
	health = Variables.RAT_HEALTH

func _physics_process(delta: float) -> void:
	_movement(delta)
	_face_direction()
	_anims()
	_apply_fall_damage()
	_add_gravity_and_limit_velo(delta)
	move_and_slide()

func _movement(delta: float) -> void:
	if player and player_in_range:
		if abs(player.global_position.x - global_position.x) > Variables.RAT_STOP_AWAY:
			direction = signf(player.global_position.x - global_position.x)
			is_moving = direction != 0.0
			var target := direction * Variables.SPEED
			var velo_weight: float = delta * (Variables.PLAYER_ACCELERATION if direction else 1.0 * 0.01)
			velocity.x = lerp(velocity.x, target, minf(velo_weight, 1.0))
			is_moving = true
		else:
			velocity.x /= 2
			is_moving = false
		if abs(player.global_position.x - global_position.x) <= Variables.RAT_ATTACK_RANGE:
			attack()

func _anims() -> void:
	if special_anim_playing or is_dead:
		return
	if is_moving:
		sprite.play("run")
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
	if direction > 0 and is_on_floor():
		sprite.flip_h = false

func _add_gravity_and_limit_velo(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	elif velocity.y > 0.0:
		velocity.y = 0.0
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
		add_collision_exception_with(body)
		player_in_range = true

func _on_check_zone_body_exited(body: Node2D) -> void:
	if body is Player:
		player = null
		player_in_range = false
