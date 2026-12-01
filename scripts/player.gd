extends CharacterBody2D

<<<<<<< HEAD
@onready var shoot_cooldown: Timer = %"Shoot Cooldown"
@onready var weapon_container: Node2D = %"Weapon Container"
@onready var weapon: Sprite2D = %Weapon
@onready var bullet_spawn: Marker2D = %"Bullet Spawn"
=======
const BULLET = preload("uid://cg0qgmbho8rij")
const PISTOL_TEXTURE = preload("uid://bg2o0knagxbuh")
const AUTO_TEXTURE = preload("uid://c4d3uqi31eu05")
const RIFLE_TEXTURE = preload("uid://ba4yg12kbfmrx")
>>>>>>> 4cedca9c928b75616efd55c50266a2d6067e3493

@export var WEAPON := 1
@export var PISTOL_COOLDOWN := 0.35
@export var AUTO_COOLDOWN := 0.025
@export var RIFLE_COOLDOWN := 0.1
<<<<<<< HEAD
@export var WEAPON_ROTATION_SPEED: float = 15.0
@export var BULLETS: Node2D

const BULLET = preload("uid://cg0qgmbho8rij")
const AUTO_TEXTURE = preload("uid://c4d3uqi31eu05")
const PISTOL_TEXTURE = preload("uid://bg2o0knagxbuh")
const RIFLE_TEXTURE = preload("uid://ba4yg12kbfmrx")
const AUTO_AMMO = preload("uid://unnu67lax3fo")
const PISTOL_AMMO = preload("uid://dunbt0n7ilj5y")
const RIFLE_AMMO = preload("uid://558x4iyn4nnu")
const PISTOL_AMMO_POS := Vector2(21.0, -2.0)
const AUTO_AMMO_POS := Vector2(21.0, -2.0)
const RIFLE_AMMO_POS := Vector2(24.0, -2.0)

var can_shoot := true
var bullets_array := []
=======
@onready var shoot_cooldown: Timer = %"Shoot Cooldown"
@onready var weapon_container: Node2D = %"Weapon Container"
@onready var weapon: Sprite2D = %Weapon
@onready var bullet_spawn: Marker2D = %"Bullet Spawn"

@export var WEAPON_ROTATION_SPEED: float = 15.0

var can_shoot := true
>>>>>>> 4cedca9c928b75616efd55c50266a2d6067e3493

func shoot() -> void:
	if !can_shoot:
		return
<<<<<<< HEAD
	
=======
	var instance = BULLET.instantiate()
	instance.init(WEAPON)
	instance.global_position = bullet_spawn.global_position
	instance.global_position.x -= 50
	instance.global_position.y -= 50
	instance.global_rotation = weapon_container.global_rotation
	instance.z_index = z_index + 1
	get_tree().current_scene.add_child.call_deferred(instance)
	shoot_cooldown.start()
	can_shoot = false
>>>>>>> 4cedca9c928b75616efd55c50266a2d6067e3493

func change_weapon(weapon_num) -> void:
	match weapon_num:
		1:
			shoot_cooldown.wait_time = PISTOL_COOLDOWN
			weapon.texture = PISTOL_TEXTURE
<<<<<<< HEAD
			bullet_spawn.position = PISTOL_AMMO_POS
			for i in BULLETS.get_children():
				i.texture = PISTOL_AMMO
		2:
			shoot_cooldown.wait_time = AUTO_COOLDOWN
			weapon.texture = AUTO_TEXTURE
			bullet_spawn.position = AUTO_AMMO_POS
			for i in BULLETS.get_children():
				i.texture = AUTO_AMMO
		3:
			shoot_cooldown.wait_time = RIFLE_COOLDOWN
			weapon.texture = RIFLE_TEXTURE
			bullet_spawn.position = RIFLE_AMMO_POS
			for i in BULLETS.get_children():
				i.texture = RIFLE_AMMO
=======
		2:
			shoot_cooldown.wait_time = AUTO_COOLDOWN
			weapon.texture = AUTO_TEXTURE
		3:
			shoot_cooldown.wait_time = RIFLE_COOLDOWN
			weapon.texture = RIFLE_TEXTURE
>>>>>>> 4cedca9c928b75616efd55c50266a2d6067e3493

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("shoot"):
		shoot()
	if event is InputEventMouseMotion:
		_point_to_mouse()

func _ready() -> void:
	change_weapon(1)
<<<<<<< HEAD
	bullets_array.resize(BULLETS.get_child_count())
=======
>>>>>>> 4cedca9c928b75616efd55c50266a2d6067e3493

func _physics_process(delta: float) -> void:
	# Call Functions
	_add_gravity(delta)
	
	move_and_slide()

func _point_to_mouse() -> void:
	var mouse_pos = get_global_mouse_position()
	var direction = mouse_pos - weapon_container.global_position
<<<<<<< HEAD
	weapon_container.global_rotation = direction.angle()
=======
	var target_rotation = direction.angle()
	weapon_container.rotation = lerp_angle(weapon_container.rotation, target_rotation, WEAPON_ROTATION_SPEED * get_physics_process_delta_time())
>>>>>>> 4cedca9c928b75616efd55c50266a2d6067e3493
	weapon.flip_v = mouse_pos.x < global_position.x

func _add_gravity(delta) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

func _on_shoot_cooldown_timeout() -> void:
	can_shoot = true
