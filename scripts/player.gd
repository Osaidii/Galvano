class_name Player
extends CharacterBody2D

@onready var shoot_cooldown: Timer = %"Shoot Cooldown"
@onready var weapon_container: Node2D = %"Weapon Container"
@onready var weapon: Sprite2D = %Weapon
@onready var bullet_spawn: Marker2D = %"Bullet Spawn"
@onready var gun_anims: AnimatedSprite2D = %"Gun Anims"
@onready var sprite: AnimatedSprite2D = %Sprite
@onready var camera: Camera2D = $Camera
@onready var background_bar: TextureProgressBar = %"Background Bar"
@onready var health_bar: TextureProgressBar = %"Health Bar"

@export var WEAPON_NUMBER := 1
@export var WEAPON_ROTATION_SPEED: float = 6.0
@export var BULLETS_NODE: Node2D

@export var max_speed: float = 1100.0
@export var air_drag: float = 1.0
@export var ground_friction: float = 600.0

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
var is_moving := false
var health := 0.0
var health_tween: Tween

signal bullet_wipe(bullet_num: int)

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
	bullet_to_use.set_process(true)
	bullet_to_use.has_been_shot = true
	bullet_to_use.t = 0
	can_shoot = false
	shoot_cooldown.start()
	match WEAPON_NUMBER:
		1:
			change_health(-1)
			GameJuice.screen_shake(Variables.PISTOL_SHAKE, 0.2, camera)
		2:
			change_health(-0.5)
			GameJuice.screen_shake(Variables.AUTO_SHAKE, 0.1, camera)
		3:
			change_health(-1.5)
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
	if !can_control:
		return
	match weapon_num:
		1:
			shoot_cooldown.wait_time = Variables.PISTOL_COOLDOWN
			weapon.texture = PISTOL_TEXTURE
			bullet_spawn.position = PISTOL_AMMO_POS
			for i in BULLETS_NODE.get_children():
				i.texture = PISTOL_AMMO
		2:
			shoot_cooldown.wait_time = Variables.AUTO_COOLDOWN
			weapon.texture = AUTO_TEXTURE
			bullet_spawn.position = AUTO_AMMO_POS
			for i in BULLETS_NODE.get_children():
				i.texture = AUTO_AMMO
		3:
			shoot_cooldown.wait_time = Variables.RIFLE_COOLDOWN
			weapon.texture = RIFLE_TEXTURE
			bullet_spawn.position = RIFLE_AMMO_POS
			for i in BULLETS_NODE.get_children():
				i.texture = RIFLE_AMMO

func change_health(change: float) -> void:
	health += change
	update_health_bar()
	health_bar.value = health
	GameJuice.freeze_frame(0.1, 0.05)
	if change < -4.9:
		GameJuice.hit_flash(0.05, sprite)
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
	health_tween.set_parallel(true)

func die() -> void:
	sprite.play("die")
	weapon_container.visible = false
	can_control = false
	await get_tree().create_timer(6.0).timeout
	get_tree().reload_current_scene()

func _input(_event: InputEvent) -> void:
	if !can_control:
		return
	if Input.is_action_just_pressed("shoot") and can_shoot:
		shoot()
	if Input.is_action_pressed("steady"):
		is_steady = true
	else:
		is_steady = false

func _ready() -> void:
	bullet_wipe.connect(_on_bullet_wipe)
	bullets_array.resize(BULLETS_NODE.get_child_count()) 
	change_weapon(3)
	_init_hud()

func _physics_process(delta: float) -> void:
	# Call Functions
	_add_gravity(delta)
	_recoil_damping(delta)
	_movement()
	_face_direction(delta)
	_anims()
	_point_to_mouse(delta)
	move_and_slide()

func _init_hud() -> void:
	health = Variables.PLAYER_HEALTH
	health_bar.max_value = health
	background_bar.max_value = health
	health_bar.value = health
	background_bar.value = health

func _movement() -> void:
	if !can_control:
		return
	var multiplier := 1.0
	if is_steady:
		multiplier = 0.5
	direction = Input.get_axis("left", "right")
	if direction:
		is_moving = true
		velocity.x = direction * Variables.SPEED * multiplier
	else:
		is_moving = false

func _recoil_damping(delta: float) -> void:
	if air_drag > 0.0 and not is_on_floor():
		velocity *= 1.0 - air_drag * delta
	if is_on_floor() and ground_friction > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, ground_friction * delta * 2)
	velocity = velocity.limit_length(max_speed)

func _face_direction(delta: float) -> void:
	if !can_control:
		return
	if direction < 0 and is_on_floor():
		sprite.flip_h = true
		if is_moving:
			camera.offset.x = lerp(camera.offset.x, -50.0, 1.0 - exp(-2.0 * delta))
	if direction > 0 and is_on_floor():
		sprite.flip_h = false
		if is_moving:
			camera.offset.x = lerp(camera.offset.x, 50.0, 1.0 - exp(-2.0 * delta))
 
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
	elif cos(weapon_container.global_rotation) > 0.05:
		weapon.flip_v = false
		bullet_spawn.position.y = -2
		if !is_moving:
			sprite.flip_h = false
	var mouse_pos := get_global_mouse_position()
	var mouse_direction := mouse_pos - weapon_container.global_position
	if mouse_direction.length_squared() > 1.0:
		var target_rotation := mouse_direction.angle()
		target_rotation = rad_to_deg(target_rotation)
		if is_moving:
			if !sprite.flip_h:
				target_rotation = clampf(target_rotation, -35, 67)
			if sprite.flip_h:
				if target_rotation > 0:
					target_rotation = clampf(target_rotation, 133, 180)
				else:
					target_rotation = clampf(target_rotation, -180, -133)
		target_rotation = deg_to_rad(target_rotation)
		weapon_container.global_rotation = lerp_angle(weapon_container.global_rotation, target_rotation, WEAPON_ROTATION_SPEED * delta)
	print("im not sure why but this line sometimes makes the screen tearing just not happen")

func _add_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += (get_gravity() * Variables.GRAVITY_MULTIPLIER) * delta
	elif velocity.y > 0.0:
		velocity.y = 0.0

func _on_shoot_cooldown_timeout() -> void:
	can_shoot = true

func _on_bullet_wipe(bullet_index: int) -> void:
	bullets_array[bullet_index] = false
	var bullet := BULLETS_NODE.get_child(bullet_index)
	bullet.visible = false
	bullet.global_position = Vector2(0, 0)
	bullet.has_been_shot = false
	bullet.global_rotation = 0
	bullet.set_process(false)
