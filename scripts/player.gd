class_name Player
extends CharacterBody2D

@onready var shoot_cooldown: Timer = %"Shoot Cooldown"
@onready var weapon_container: Node2D = %"Weapon Container"
@onready var weapon: Sprite2D = %Weapon
@onready var bullet_spawn: Marker2D = %"Bullet Spawn"
@onready var gun_anims: AnimatedSprite2D = %"Gun Anims"
@onready var sprite: AnimatedSprite2D = %Sprite
@onready var camera: Camera2D = %Camera
@onready var background_bar: TextureProgressBar = %"Background Bar"
@onready var health_bar: TextureProgressBar = %"Health Bar"
@onready var camera_container: Node2D = %"Camera Container"
@onready var invincibility_timer: Timer = %"Invincibility Timer"
@onready var collision: CollisionShape2D = %Collision
@onready var left: RayCast2D = %Left
@onready var right: RayCast2D = %Right
@onready var player_light: PointLight2D = %"Player Light"

@export var CREATIVE := false
@export var WEAPON_NUMBER := 1
@export var BULLETS_NODE: Node2D
@export var AIR_DRAG: float = 1.0
@export var GROUND_FRICTION: float = 600.0
@export var INERTIA := 2

const BULLET_SCENE = preload("uid://cg0qgmbho8rij")
const AUTO_TEXTURE = preload("uid://c4d3uqi31eu05")
const PISTOL_TEXTURE = preload("uid://bg2o0knagxbuh")
const RIFLE_TEXTURE = preload("uid://ba4yg12kbfmrx")
const AUTO_AMMO = preload("uid://unnu67lax3fo")
const PISTOL_AMMO = preload("uid://dunbt0n7ilj5y")
const RIFLE_AMMO = preload("uid://558x4iyn4nnu")

const PISTOL_AMMO_POS := Vector2(6.0, -2.0)
const AUTO_AMMO_POS := Vector2(5.0, -6.0)
const RIFLE_AMMO_POS := Vector2(15.0, -2.0)

var can_control := true
var can_shoot := true
var bullets_array := []
var aim_direction := Vector2.RIGHT
var fire_timer := 0.0
var is_steady := false
var direction: float
var updndirection: float
var is_moving := false
var health := 0.0
var health_tween: Tween
var can_take_damage := true
var was_in_air := false
var fall_start_y := 0.0
var in_air: bool
var dust_ready := false
var is_flipped := false
var prev_is_moving := false
var is_squishing := false
var ammo_in_mag := 0
var reload_time := 0.0

signal bullet_wipe(bullet_num: int)
signal got_hit(change: float, shooter: CharacterBody2D)
signal collected_health(health: float)

func shoot() -> void:
	if !can_control:
		return
	var first_index_available := -1
	for i in range(bullets_array.size()):
		if bullets_array[i] == false or bullets_array[i] == null:
			first_index_available = i
			break
	if first_index_available == -1:
		return
	else:
		gun_anims.play("Muzzle")
	bullets_array[first_index_available] = true
	var bullet_to_use := BULLETS_NODE.get_child(first_index_available)
	bullet_to_use.visible = true
	bullet_to_use.global_position = bullet_spawn.global_position
	bullet_to_use.global_rotation = weapon.global_rotation
	bullet_to_use.set_physics_process(true)
	bullet_to_use.has_been_shot = true
	bullet_to_use.t = 0
	bullet_to_use.ammo_type = WEAPON_NUMBER - 1
	can_shoot = false
	shoot_cooldown.start()
	match WEAPON_NUMBER:
		1:
			change_health(Variables.PISTOL_COST, null, true)
			GameJuice.damage_indicator(Variables.PISTOL_COST, self, false)
			GameJuice.screen_shake(Variables.PISTOL_SHAKE, 0.2, camera)
		2:
			change_health(Variables.AUTO_COST, null, true)
			GameJuice.damage_indicator(Variables.AUTO_COST, self, false)
			GameJuice.screen_shake(Variables.AUTO_SHAKE, 0.1, camera)
		3:
			change_health(Variables.RIFLE_COST, null, true)
			GameJuice.damage_indicator(Variables.RIFLE_COST, self, false)
			GameJuice.screen_shake(Variables.RIFLE_SHAKE, 0.3, camera)
	apply_recoil()

func apply_recoil() -> void:
	var gun_dir := Vector2.RIGHT.rotated(weapon_container.global_rotation)
	var r_strength: float = Variables.RECOIL_STRENTGH
	if WEAPON_NUMBER == 2:
		r_strength /= 2
	elif WEAPON_NUMBER == 3:
		r_strength *= 1.2
	if is_steady:
		r_strength *= Variables.STEADY_MULTIPLYER
	velocity += -gun_dir * r_strength

func change_weapon(weapon_num: int) -> void:
	if !can_control or CREATIVE:
		return
	match weapon_num:
		1:
			shoot_cooldown.wait_time = Variables.PISTOL_COOLDOWN
			weapon.texture = PISTOL_TEXTURE
			bullet_spawn.position = PISTOL_AMMO_POS
			WEAPON_NUMBER = 1
			ammo_in_mag = Variables.PISTOL_MAG
			reload_time = Variables.PISTOL_RELOAD
			for i in BULLETS_NODE.get_children():
				i.texture = PISTOL_AMMO
		2:
			shoot_cooldown.wait_time = Variables.AUTO_COOLDOWN
			weapon.texture = AUTO_TEXTURE
			bullet_spawn.position = AUTO_AMMO_POS
			ammo_in_mag = Variables.AUTO_MAG
			reload_time = Variables.AUTO_RELOAD
			WEAPON_NUMBER = 2
			for i in BULLETS_NODE.get_children():
				i.texture = AUTO_AMMO
		3:
			shoot_cooldown.wait_time = Variables.RIFLE_COOLDOWN
			weapon.texture = RIFLE_TEXTURE
			bullet_spawn.position = RIFLE_AMMO_POS
			ammo_in_mag = Variables.RIFLE_MAG
			reload_time = Variables.RIFLE_RELOAD
			WEAPON_NUMBER = 3
			for i in BULLETS_NODE.get_children():
				i.texture = RIFLE_AMMO

func change_health(change: float, _shooter: CharacterBody2D = null,is_cost := false) -> void:
	if !can_take_damage and change < 0:
		return
	health += change
	if !is_cost:
		update_health_bar()
		can_take_damage = false
		invincibility_timer.start()
	health_bar.value = health
	if change < -4.9:
		GameJuice.hit_flash(0.05, sprite)
		GameJuice.freeze_frame(0.1, 0.05)
	if health <= 0.0:
		die()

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
	if CREATIVE:
		return
	sprite.play("die")
	weapon_container.visible = false
	can_control = false
	player_light.enabled = false

func _input(_event: InputEvent) -> void:
	if !can_control:
		return
	if Input.is_action_just_pressed("creative"):
		CREATIVE = !CREATIVE
	if Input.is_action_just_pressed("shoot") and can_shoot:
		shoot()
	is_steady = Input.is_action_pressed("steady")

func _ready() -> void:
	bullet_wipe.connect(_on_bullet_wipe)
	got_hit.connect(change_health)
	collected_health.connect(change_health)
	bullets_array.resize(BULLETS_NODE.get_child_count())
	invincibility_timer.wait_time = Variables.INVINC_TIME 
	player_light.enabled = true
	change_weapon(1)
	_init_hud()

func _physics_process(delta: float) -> void:
	_recoil_damping(delta)
	_movement(delta)
	_face_direction(delta)
	_anims()
	_point_to_mouse(delta)
	_apply_fall_damage()
	_apply_head_nudge()
	_add_gravity_and_limit_velo(delta)
	if !CREATIVE:
		move_and_slide()
		_spawn_dust_and_ss()
	sprite.offset.x = -2.0 if sprite.flip_h else 0.0

func _apply_head_nudge() -> void:
	var head_collision := [left.is_colliding(), right.is_colliding()]
	match head_collision:
		[true, false]:
			global_position.x += 5
		[false, true]:
			global_position.x -= 5

func _spawn_dust_and_ss() -> void:
	if !dust_ready:
		dust_ready = true
		in_air = !is_on_floor()
		return
	if prev_is_moving == false and is_moving == true:
		GameJuice.dust_particles(Vector2(global_position.x, global_position.y + 5), get_tree().root, int(direction))
	prev_is_moving = is_moving
	if !is_on_floor() and !in_air:
		if !GameJuice.dust_spawned:
			GameJuice.dust_particles(Vector2(global_position.x, global_position.y + 5), get_tree().root)
		GameJuice.squish_and_stretch(true, sprite)
	if is_on_floor() and in_air:
		if !GameJuice.dust_spawned:
			GameJuice.dust_particles(Vector2(global_position.x, global_position.y + 4), get_tree().root)
		GameJuice.squish_and_stretch(false, sprite)
	in_air = !is_on_floor()

func _apply_fall_damage() -> void:
	if CREATIVE:
		return
	if is_on_floor():
		if was_in_air:
			var fall_distance: float = abs(fall_start_y - global_position.y)
			if fall_distance >= Variables.FALL_DAMAGE_LIMIT:
				var damage := (fall_distance - Variables.FALL_DAMAGE_LIMIT) / 8
				damage = pow(damage, 1.5)
				change_health(-damage)
			was_in_air = false
	else:
		if !was_in_air or velocity.y < 0.0:
			fall_start_y = global_position.y
		was_in_air = true

func _init_hud() -> void:
	health = Variables.PLAYER_HEALTH
	health_bar.max_value = health
	background_bar.max_value = health
	health_bar.value = health
	background_bar.value = health

func _movement(delta: float) -> void:
	direction = Input.get_axis("left", "right")
	is_moving = direction != 0.0
	if CREATIVE:
		updndirection = Input.get_axis("up", "down")
		var input_vec := Vector2(direction, updndirection)
		if input_vec.length() > 0.0:
			global_position += input_vec.normalized() * Variables.SPEED * 2.0 * delta
		velocity = Vector2.ZERO
		return
	if !can_control or !is_on_floor():
		return
	var target := direction * Variables.SPEED * (0.5 if is_steady else 1.0)
	var velo_weight: float = delta * (Variables.PLAYER_ACCELERATION if direction else INERTIA * 0.01)
	velocity.x = lerp(velocity.x, target, minf(velo_weight, 1.0))

func _recoil_damping(delta: float) -> void:
	if AIR_DRAG > 0.0 and not is_on_floor():
		velocity *= 1.0 - AIR_DRAG * delta
	if is_on_floor() and GROUND_FRICTION > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, GROUND_FRICTION * delta * 2)

func _face_direction(delta: float) -> void:
	if !can_control:
		return
	if direction < 0 and is_on_floor():
		sprite.flip_h = true
		if is_moving:
			camera_container.position.x = lerp(camera_container.position.x, -100.0, 1.0 - exp(-2.0 * delta))
		else:
			camera_container.position.x = lerp(camera_container.position.x, 0.0, 1.0 - exp(-2.0 * delta))
		sprite.offset.x = -2
	if direction > 0 and is_on_floor():
		sprite.flip_h = false
		if is_moving:
			camera_container.position.x = lerp(camera_container.position.x, 100.0, 1.0 - exp(-1.0 * delta))
		else:
			camera_container.position.x = lerp(camera_container.position.x, 0.0, 1.0 - exp(-2.0 * delta))
		sprite.offset.x = 0
	if !is_on_floor() and velocity.y < 0.0:
		camera_container.position.y = lerp(camera_container.position.y, 75.0, 1.0 - exp(-1.0 * delta))
	else:
		camera_container.position.y = lerp(camera_container.position.y, -40.0, 1.0 - exp(-2.0 * delta))
	is_flipped = sprite.flip_h
 
func _anims() -> void:
	if !can_control:
		return
	if !is_on_floor():
		if velocity.y > 0:
			sprite.play("fall")
		else:
			sprite.play("jump")
	elif is_moving:
		if is_steady:
			sprite.play("walk")
			return
		sprite.play("run")
	elif abs(velocity.x) > 50 or abs(velocity.y) > 50:
		sprite.play("jump")
	else:
		sprite.play("idle")

func _point_to_mouse(delta: float) -> void:
	if !can_control:
		return
	if cos(weapon_container.global_rotation) < -0.05:
		weapon.flip_v = true
		if !is_moving:
			sprite.flip_h = true
		bullet_spawn.position.y = 2
		sprite.offset.x = -2
	elif cos(weapon_container.global_rotation) > 0.05:
		weapon.flip_v = false
		bullet_spawn.position.y = -2
		if !is_moving:
			sprite.flip_h = false
		sprite.offset.x = 0
	var mouse_pos := get_global_mouse_position()
	var mouse_direction := mouse_pos - weapon_container.global_position
	if mouse_direction.length_squared() > 1.0:
		var target_rotation := mouse_direction.angle()
		target_rotation = rad_to_deg(target_rotation)
		if is_moving:
			if !sprite.flip_h:
				target_rotation = clampf(target_rotation, -90, 90)
			if sprite.flip_h:
				if target_rotation > 0:
					target_rotation = clampf(target_rotation, 90, 180)
				else:
					target_rotation = clampf(target_rotation, -180, -90)
		target_rotation = deg_to_rad(target_rotation)
		weapon_container.global_rotation = lerp_angle(weapon_container.global_rotation, target_rotation, Variables.WEAPON_ROTATION_SPEED * delta)

func _add_gravity_and_limit_velo(delta: float) -> void:
	if CREATIVE:
		return
	if not is_on_floor():
		velocity += (get_gravity() * Variables.GRAVITY_MULTIPLIER) * delta
	elif velocity.y > 0.0:
		velocity.y = 0.0
	velocity.x = clampf(velocity.x, -Variables.MAX_VELOCITY.x, Variables.MAX_VELOCITY.x)
	velocity.y = clampf(velocity.y, -Variables.MAX_VELOCITY.y, Variables.MAX_VELOCITY.y)

func _on_bullet_wipe(bullet_index: int) -> void:
	bullets_array[bullet_index] = false
	var bullet := BULLETS_NODE.get_child(bullet_index)
	bullet.visible = false
	bullet.global_position = Vector2(0, 0)
	bullet.has_been_shot = false
	bullet.global_rotation = 0
	bullet.set_physics_process(false)

func _on_shoot_cooldown_timeout() -> void:
	can_shoot = true

func _on_invincibility_timer_timeout() -> void:
	can_take_damage = true
