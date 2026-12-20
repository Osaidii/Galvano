extends Sprite2D

const AUTO_AMMO = "uid://unnu67lax3fo"
const PISTOL_AMMO = "uid://dunbt0n7ilj5y"
const RIFLE_AMMO = "uid://558x4iyn4nnu"

@export var PLAYER: Player

var has_been_shot := false
var t := 0.0
var damage: int
var ammo_type: int

func change_ammo(ammo_num: int) -> void:
	match ammo_num:
		0:
			texture.resource_path = "res://assets/guns/pistolammo.png"
		1:
			texture.resource_path = "res://assets/guns/autoammo.png"
		2:
			texture.resource_path = "res://assets/guns/rifleammo.png"

func _on_checker_area_entered(area: Area2D) -> void:
	if area == PLAYER or area.get_parent() == PLAYER:
		return
	if has_been_shot:
		PLAYER.bullet_wipe.emit(self.get_index())

func _on_checker_body_entered(body: Node2D) -> void:
	if body == PLAYER or body.get_parent() == PLAYER:
		return
	match ammo_type:
		0:
			damage = Variables.PISTOL_DAMAGE
		1:
			damage = Variables.AUTO_DAMAGE
		2:
			damage = Variables.RIFLE_DAMAGE
	if has_been_shot:
		if body.has_signal("got_hit"):
			body.got_hit.emit(-damage, PLAYER)
			PLAYER.bullet_wipe.emit(self.get_index())

func _process(delta: float) -> void:
	if !has_been_shot:
		t = 0
		return
	position += transform.x * (Variables.BULLET_SPEED * 0.8) * delta
	if ammo_type == 0 and texture.resource_path != "res://assets/guns/pistolammo.png":
		change_ammo(0)
	if ammo_type == 1 and texture.resource_path != "res://assets/guns/autoammo.png":
		change_ammo(1)
	if ammo_type == 2 and texture.resource_path != "res://assets/guns/rifleammo.png":
		change_ammo(2)
	t += delta
	if t > Variables.BULLET_TIMEOUT:
		if is_inside_tree():
			PLAYER.bullet_wipe.emit(self.get_index())
	elif global_position.distance_to(PLAYER.global_position) > Variables.BULLET_TIMEOUT_DISTANCE:
		if is_inside_tree():
			PLAYER.bullet_wipe.emit(self.get_index())

func _ready() -> void:
	set_process(false)
