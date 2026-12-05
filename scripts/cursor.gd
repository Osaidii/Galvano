extends AnimatedSprite2D

var is_hovered := false
var is_pressed := false

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	play("idle")

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		is_pressed = event.pressed
		_update_anim()

func _process(delta: float) -> void:
	global_position = lerp(global_position, get_global_mouse_position(), 20 * delta)
	_update_hover()
	_update_anim()

func _update_hover() -> void:
	var hovered := false
	var space := get_world_2d().direct_space_state
	var params := PhysicsShapeQueryParameters2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 4.0
	params.shape = shape
	params.transform = Transform2D(0.0, get_global_mouse_position())
	params.collide_with_areas = true
	params.collide_with_bodies = false
	params.collision_mask = 1 << 5
	if space.intersect_shape(params, 1).size() > 0:
		hovered = true
	if hovered != is_hovered:
		is_hovered = hovered

func _update_anim() -> void:
	if is_pressed:
		if animation != "pressed": 
			play("pressed")
	elif is_hovered:
		if animation != "hover": 
			play("hover")
	else:
		if animation != "idle": 
			play("idle")
