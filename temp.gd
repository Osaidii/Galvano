extends Control

func _ready() -> void:
	print("viewport: ", get_viewport_rect().size, " window: ", get_window().size)
	print("hud pos: ", global_position, " size: ", size,
		" anchors: ", anchor_top, "/", anchor_bottom,
		" offsets: ", offset_top, "/", offset_bottom)
	await get_tree().process_frame
	print("AFTER FRAME — hud pos: ", global_position, " size: ", size)
