class_name Player
extends CharacterBody2D

@onready var shoot_cooldown: Timer = %"Shoot Cooldown"
@onready var weapon_container: Node2D = %"Weapon Container"
@onready var weapon: Sprite2D = %Weapon
@onready var bullet_spawn: Marker2D = %"Bullet Spawn"

@export var WEAPON_NUMBER := 1
@export var WEAPON_ROTATION_SPEED: float = 6.0
@export var BULLETS_NODE: Node2D

const BULLET_SCENE = preload("uid://cg0qgmbho8rij")
const AUTO_TEXTURE = "uid://c4d3uqi31eu05"
const PISTOL_TEXTURE = "uid://bg2o0knagxbuh"
const RIFLE_TEXTURE = "uid://ba4yg12kbfmrx"
const AUTO_AMMO = "uid://unnu67lax3fo"
const PISTOL_AMMO = "uid://dunbt0n7ilj5y"
const RIFLE_AMMO = "uid://558x4iyn4nnu"

const PISTOL_AMMO_POS := Vector2(6, 0)
const AUTO_AMMO_POS := Vector2(21.0, -2.0)
const RIFLE_AMMO_POS := Vector2(24.0, -2.0)

var can_shoot := true
var bullets_array := []

signal bullet_wipe(bullet_num: int)

func shoot() -> void:
	if !can_shoot:
		return
	var first_index_available: int
	for i in range(bullets_array.size()):
		if bullets_array[i] == false or bullets_array[i] == null:
			first_index_available = i
			break
	if first_index_available == null:
		first_index_available = 0
	bullets_array[first_index_available] = true
	var bullet_to_use := BULLETS_NODE.get_child(first_index_available)
	bullet_to_use.visible = true
	bullet_to_use.global_position = bullet_spawn.global_position
	bullet_to_use.global_rotation = weapon.global_rotation
	print(first_index_available)

func change_weapon(weapon_num: int) -> void:
	match weapon_num:
		1:
			shoot_cooldown.wait_time = Variables.PISTOL_COOLDOWN
			weapon.texture = load(PISTOL_TEXTURE)
			bullet_spawn.position = PISTOL_AMMO_POS
			for i in BULLETS_NODE.get_children():
				i.texture = load(PISTOL_AMMO)
		2:
			shoot_cooldown.wait_time = Variables.AUTO_COOLDOWN
			weapon.texture = load(AUTO_TEXTURE)
			bullet_spawn.position = AUTO_AMMO_POS
			for i in BULLETS_NODE.get_children():
				i.texture = load(AUTO_AMMO)
		3:
			shoot_cooldown.wait_time = Variables.RIFLE_COOLDOWN
			weapon.texture = load(RIFLE_TEXTURE)
			bullet_spawn.position = RIFLE_AMMO_POS
			for i in BULLETS_NODE.get_children():
				i.texture = load(RIFLE_AMMO)

func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("shoot"):
		shoot()

func _ready() -> void:
	bullet_wipe.connect(_on_bullet_wipe)
	bullets_array.resize(BULLETS_NODE.get_child_count())
	change_weapon(1)

func _physics_process(delta: float) -> void:
	# Call Functions
	_add_gravity(delta)
	
	_point_to_mouse(delta)
	
	move_and_slide()

func _point_to_mouse(delta: float) -> void:
	var mouse_pos := get_global_mouse_position()
	var direction := mouse_pos - weapon_container.global_position
	if direction.length_squared() > 1.0:
		var target_rotation := direction.angle()
		weapon_container.global_rotation = lerp_angle(weapon_container.global_rotation, target_rotation, WEAPON_ROTATION_SPEED * delta)
	if cos(weapon_container.global_rotation) < -0.05:
		weapon.flip_v = true
	elif cos(weapon_container.global_rotation) > 0.05:
		weapon.flip_v = false
	#print("im not sure why but  this print makes the gun rotation smoother by a big margin")

func _add_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	elif velocity.y > 0.0:
		velocity.y = 0.0

func _on_shoot_cooldown_timeout() -> void:
	can_shoot = true

func _on_bullet_wipe(bullet_index: int) -> void:
	bullets_array[bullet_index] = false
	var bullet := BULLETS_NODE.get_child(bullet_index)
	bullet.visible = false
	bullet.global_position = Vector2(0, 0)
	bullet.global_rotation = 0
