extends Sprite2D

const AUTO_AMMO = "uid://unnu67lax3fo"
const PISTOL_AMMO = "uid://dunbt0n7ilj5y"
const RIFLE_AMMO = "uid://558x4iyn4nnu"

@export var PLAYER: Player

var has_been_shot := false
var t := 0.0
var damage: int

func _on_checker_area_entered(_area: Area2D) -> void:
	if has_been_shot:
		PLAYER.bullet_wipe.emit(self.get_index())

func _on_checker_body_entered(body: Node2D) -> void:
	match texture.resource_path:
		PISTOL_AMMO:
			damage = Variables.PISTOL_DAMAGE
			print("here")
		AUTO_AMMO:
			damage = Variables.AUTO_DAMAGE
		RIFLE_AMMO:
			damage = Variables.RIFLE_DAMAGE
	if has_been_shot:
		if body.has_method("take_damage"):
			body.take_damage(damage)

func _process(delta: float) -> void:
	if !has_been_shot:
		t = 0
		return
	await get_tree().create_timer(0.05).timeout
	position += transform.x * Variables.BULLET_SPEED * delta
	t += delta
	if t > Variables.BULLET_TIMEOUT:
		if is_inside_tree():
			PLAYER.bullet_wipe.emit(self.get_index())
	elif global_position.distance_to(PLAYER.global_position) > Variables.BULLET_TIMEOUT_DISTANCE:
		if is_inside_tree():
			PLAYER.bullet_wipe.emit(self.get_index())

func _ready() -> void:
	set_process(false)
