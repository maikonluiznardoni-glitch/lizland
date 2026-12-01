extends Control
signal moved(value: Vector2)
var active := -1
var mouse_active := false
var value := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(148, 148)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and (active != -1 or mouse_active):
		_release()

func _draw() -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.46
	draw_circle(center, radius, Color(0.12, 0.20, 0.32, 0.58))
	draw_arc(center, radius, 0, TAU, 64, Color(1, 1, 1, 0.7), 2.0, true)
	draw_circle(center + value * radius * 0.64, radius * 0.36, Color(0.96, 0.88, 1.0, 0.90))

func _update_stick(local_pos: Vector2) -> void:
	var radius := maxf(1.0, minf(size.x, size.y) * 0.32)
	value = ((local_pos - size * 0.5) / radius).limit_length(1.0)
	moved.emit(value)
	queue_redraw()

func _release() -> void:
	active = -1
	mouse_active = false
	value = Vector2.ZERO
	moved.emit(value)
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed and active == -1 and not mouse_active:
		active = event.index
		_update_stick(event.position)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and active == -1 and not mouse_active:
		mouse_active = true
		_update_stick(event.position)
		accept_event()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenDrag and event.index == active:
		_update_stick(get_global_transform_with_canvas().affine_inverse() * event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch and (not event.pressed or event.canceled) and event.index == active:
		_release()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and mouse_active:
		_update_stick(get_local_mouse_position())
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed and mouse_active:
		_release()
