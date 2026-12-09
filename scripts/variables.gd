extends Node2D

# PLAYER
@export var PLAYER_HEALTH := 200.0
@export var SPEED := 200.0
@export var PLAYER_ACCELERATION := 12.5
@export var MAX_VELOCITY := Vector2(300, 800)
@export var GRAVITY_MULTIPLIER := 0.70
@export var RECOIL_STRENTGH := 400
@export var STEADY_MULTIPLYER := 0.5
@export var INVINC_TIME := 0.1
@export var FALL_DAMAGE_LIMIT := 100.0
@export var WEAPON_ROTATION_SPEED: float = 6.0


# WEAPONS
@export var PISTOL_DAMAGE:= 20
@export var AUTO_DAMAGE:= 10
@export var RIFLE_DAMAGE:= 15
@export var PISTOL_COOLDOWN := 0.5
@export var AUTO_COOLDOWN := 0.1
@export var RIFLE_COOLDOWN := 0.2
@export var PISTOL_COST := -2
@export var AUTO_COST := -1
@export var RIFLE_COST:= -3
@export var PISTOL_SHAKE := 2.5
@export var AUTO_SHAKE := 2.0 
@export var RIFLE_SHAKE := 3.0
@export var BULLET_TIMEOUT := 5.0
@export var BULLET_SPEED := 1500
@export var BULLET_TIMEOUT_DISTANCE := 1000

# RAT
@export var RAT_HEALTH := 50.0
@export var RAT_SPEED := 300.0
@export var RAT_ACCELERATION := 15
@export var RAT_INVINC_TIME := 0.05
@export var RAT_FALL_DAMAGE_LIMIT := 75.0
@export var RAT_STOP_AWAY := 20.0
@export var RAT_ATTACK_RANGE := 30.0
@export var RAT_MAX_VELOCITY := Vector2(600, 800)

# IDEAS
# magnet
# can rust metal
# electricity
