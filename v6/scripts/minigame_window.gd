extends ColorRect

signal closed
signal won
const CasaAtelie = preload("res://scripts/casa_atelie.gd")
const JardimVila = preload("res://scripts/jardim_vila.gd")

var location_id: String
var body: VBoxContainer
var content: VBoxContainer
var footer: HBoxContainer
var result: Label
var replay: Button
var finger := -1
var finger_start := Vector2.ZERO
var initial_scroll := 0
var scroll: ScrollContainer
var dragging := false
var rewarded := false
var finished := false

func _style(color_value: Color, radius: int, inset: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color_value
	style.set_corner_radius_all(radius)
	for edge in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		style.set_content_margin(edge, inset)
	return style

func open_game(id: String, title: String, already_rewarded: bool) -> void:
	location_id = id
	rewarded = already_rewarded
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color = Color(0.06, 0.06, 0.15, 0.77)
	var skin := Theme.new()
	skin.default_font_size = 21
	skin.set_stylebox("normal", "Button", _style(Color("#514783"), 10, 10))
	skin.set_stylebox("hover", "Button", _style(Color("#67599d"), 10, 10))
	skin.set_stylebox("pressed", "Button", _style(Color("#7865aa"), 10, 10))
	theme = skin
	var panel := PanelContainer.new()
	add_child(panel)
	panel.anchor_left = .13
	panel.anchor_right = .87
	panel.anchor_top = .045
	panel.anchor_bottom = .955
	panel.add_theme_stylebox_override("panel", _style(Color("#28253e"), 18, 22))
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	panel.add_child(layout)
	var header := HBoxContainer.new()
	layout.add_child(header)
	var heading := Label.new()
	heading.text = title
	heading.add_theme_font_size_override("font_size", 30)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(heading)
	var back := Button.new()
	back.text = "Voltar ao vale"
	back.custom_minimum_size.y = 52
	back.pressed.connect(func(): closed.emit())
	header.add_child(back)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)
	footer = HBoxContainer.new()
	layout.add_child(footer)
	result = Label.new()
	result.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(result)
	replay = Button.new()
	replay.text = "Jogar de novo"
	replay.custom_minimum_size.y = 52
	replay.pressed.connect(_start)
	footer.add_child(replay)
	_start()

func _start() -> void:
	if is_instance_valid(content):
		body.remove_child(content)
		content.queue_free()
	finished = false
	footer.hide()
	scroll.scroll_vertical = 0
	if location_id in ["house", "studio"]:
		content = CasaAtelie.new()
	else:
		content = JardimVila.new()
	body.add_child(content)
	content.connect("completed", _complete)
	content.call("start_game", location_id)

func _complete() -> void:
	if finished:
		return
	finished = true
	result.text = "Atividade concluída!" if rewarded else "Atividade concluída! +5 estrelas"
	rewarded = true
	footer.show()
	won.emit()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		closed.emit()
		return
	if event is InputEventScreenDrag and event.index == finger:
		get_viewport().set_input_as_handled()
		var dy: float = event.position.y - finger_start.y
		if scroll.get_global_rect().has_point(finger_start) and scroll.get_v_scroll_bar().visible and absf(dy) > 14:
			dragging = true
			scroll.scroll_vertical = initial_scroll - roundi(dy)
		return
	if not event is InputEventScreenTouch:
		return
	get_viewport().set_input_as_handled()
	if event.pressed and not event.canceled and finger < 0:
		finger = event.index
		finger_start = event.position
		initial_scroll = scroll.scroll_vertical
		dragging = false
	elif event.index == finger and (not event.pressed or event.canceled):
		finger = -1
		if event.canceled or dragging or finger_start.distance_to(event.position) > 20:
			return
		# O mundo usa multitoque. Aqui um toque completo aciona os botões da interface.
		var viewport := get_viewport()
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = event.position
		click.global_position = event.position
		click.pressed = true
		viewport.push_input(click, true)
		var release := click.duplicate() as InputEventMouseButton
		release.pressed = false
		viewport.push_input(release, true)
