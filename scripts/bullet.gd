extends Sprite2D

const AUTO_AMMO = "uid://unnu67lax3fo"
const PISTOL_AMMO = "uid://dunbt0n7ilj5y"
const RIFLE_AMMO = "uid://558x4iyn4nnu"

@export var PLAYER: Player

var t := 0.0

func _on_checker_area_entered(_area: Area2D) -> void:
	PLAYER.bullet_wipe.emit(self.get_index())

func _on_checker_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		if texture.resource_path == AUTO_AMMO:
			body.take_damage(Variables.AUTO_DAMAGE)
		if texture.resource_path == PISTOL_AMMO:
			body.take_damage(Variables.PISTOL_DAMAGE)
		if texture.resource_path == RIFLE_AMMO:
			body.take_damage(Variables.RIFLE_DAMAGE)

func _process(delta: float) -> void:
	t += delta
	if t > Variables.BULLET_TIMEOUT:
		PLAYER.bullet_wipe.emit(self.get_index())
