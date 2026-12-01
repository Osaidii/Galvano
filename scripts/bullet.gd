extends Node2D

var ammo_type := 0

@onready var pistol: Sprite2D = %Pistol
@onready var auto: Sprite2D = %Auto
@onready var rifle: Sprite2D = %Rifle

func init(passed_ammo_type: int):
	ammo_type = passed_ammo_type

func _ready() -> void:
	match ammo_type:
		1:
			pistol.visible = true
		2:
			auto.visible = true
		3:
			rifle.visible = true
