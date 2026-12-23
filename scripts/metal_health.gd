class_name HealthMetal
extends RigidBody2D

var already_entered := false

func _on_player_checker_body_entered(body: Node2D) -> void:
	if body.health >= Variables.PLAYER_HEALTH or not body is Player or already_entered:
		return
	already_entered = true
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.3)
	tween.tween_property(self, "global_position:y", global_position.y - 10, 0.2)
	tween.finished.connect(anim_over.bind(body))

func anim_over(body: Player) -> void:
	if body is Player and body.has_signal("collected_health"):
		body.collected_health.emit(Variables.METAL_HEALTH_ADD)
	print("here")
	queue_free()
