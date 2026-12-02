extends VBoxContainer

signal completed

const SAVE_PATH := "user://lizland6-decoracao.cfg"
const FURNITURE := ["Cama", "Sofá", "Tapete", "Mesa", "Armário"]
const WOOD := Color("#8c6152")
const ROOM_SLOTS := [Vector3(-2.05, 0, -0.30), Vector3(1.75, 0, -0.28),
	Vector3(0.1, 0, 1.45), Vector3(-0.55, 0, -1.55), Vector3(1.95, 0, -1.62)]
const PALETTE := {"Coral": "#ec8d98", "Mel": "#e9b35b", "Menta": "#78bda8",
	"Céu": "#7baed5", "Lilás": "#ac98d4", "Creme": "#f3e5cd"}
const MODELS := [
	{"title": "Cachorrinho", "parts": [
		["Corpo", Vector3(0, 0.85, 0), Vector3(1.5, 1, 1.05), "#f3d1a1"],
		["Cabeça", Vector3(0, 1.55, -0.65), Vector3(1.18, 1.05, 1.05), "#f7e4c7"],
		["Orelha E", Vector3(-0.62, 1.5, -0.63), Vector3(0.36, 0.85, 0.44), "#aa795e"],
		["Orelha D", Vector3(0.62, 1.5, -0.63), Vector3(0.36, 0.85, 0.44), "#aa795e"],
		["Patas", Vector3(-0.48, 0.28, -0.3), Vector3(0.38, 0.55, 0.44), "#f7e4c7"],
		["Cauda", Vector3(0, 1.12, 0.85), Vector3(0.42, 0.64, 0.42), "#aa795e"],
	]},
	{"title": "Foguete", "parts": [
		["Fuselagem", Vector3(0, 1.2, 0), Vector3(0.95, 2.15, 0.95), "#f7f2fd"],
		["Ponta", Vector3(0, 2.48, 0), Vector3(0.82, 0.73, 0.82), "#f3a4c6"],
		["Janela", Vector3(0, 1.48, -0.48), Vector3(0.43, 0.43, 0.16), "#75c8ee"],
		["Asa esquerda", Vector3(-0.66, 0.55, 0), Vector3(0.42, 0.9, 0.38), "#b19beb"],
		["Asa direita", Vector3(0.66, 0.55, 0), Vector3(0.42, 0.9, 0.38), "#b19beb"],
		["Base", Vector3(0, 0.2, 0), Vector3(0.65, 0.4, 0.65), "#f6c36e"],
	]},
	{"title": "Castelo", "parts": [
		["Centro", Vector3(0, 1, 0), Vector3(1.8, 2, 1.45), "#f1b1dc"],
		["Torre E", Vector3(-1.15, 1.4, 0), Vector3(0.66, 2.8, 0.66), "#b69ae8"],
		["Torre D", Vector3(1.15, 1.4, 0), Vector3(0.66, 2.8, 0.66), "#b69ae8"],
		["Telhado E", Vector3(-1.15, 3, 0), Vector3(0.87, 0.4, 0.87), "#f9dc81"],
		["Telhado D", Vector3(1.15, 3, 0), Vector3(0.87, 0.4, 0.87), "#f9dc81"],
		["Portão", Vector3(0, 0.5, -0.76), Vector3(0.65, 1, 0.12), "#8b7196"],
		["Janela", Vector3(0, 1.55, -0.76), Vector3(0.48, 0.55, 0.12), "#93d5e5"],
	]},
	{"title": "Unicórnio", "parts": [
		["Corpo", Vector3(0, 0.95, 0.3), Vector3(1.38, 1.14, 1.78), "#fff5fc"],
		["Cabeça", Vector3(0, 1.9, -0.65), Vector3(1.05, 1.15, 0.93), "#fff5fc"],
		["Focinho", Vector3(0, 1.62, -1.03), Vector3(0.73, 0.47, 0.5), "#f3b1c9"],
		["Crina", Vector3(0, 2, 0.04), Vector3(0.58, 1.45, 0.63), "#b58de9"],
		["Chifre", Vector3(0, 2.74, -0.62), Vector3(0.26, 0.69, 0.26), "#ffde82"],
		["Orelhas", Vector3(-0.35, 2.47, -0.43), Vector3(0.25, 0.48, 0.3), "#f3c0dc"],
		["Cauda", Vector3(0, 1.1, 1.37), Vector3(0.5, 1, 0.55), "#85d4e6"],
		["Patas", Vector3(-0.44, 0.33, -0.27), Vector3(0.32, 0.66, 0.35), "#e8c9f6"],
	]},
	{"title": "Dragão das Estrelas", "parts": [
		["Corpo", Vector3(0, 1, 0.15), Vector3(1.3, 1.2, 1.65), "#a7d9a1"],
		["Cabeça", Vector3(0, 1.95, -0.62), Vector3(1, 1.05, 1), "#c0ebae"],
		["Focinho", Vector3(0, 1.72, -1.08), Vector3(0.7, 0.45, 0.5), "#f4dfa4"],
		["Asa E", Vector3(-0.96, 1.65, 0.35), Vector3(1, 0.88, 0.36), "#b69aeb"],
		["Asa D", Vector3(0.96, 1.65, 0.35), Vector3(1, 0.88, 0.36), "#b69aeb"],
		["Chifre E", Vector3(-0.3, 2.56, -0.49), Vector3(0.24, 0.53, 0.25), "#f6ca79"],
		["Chifre D", Vector3(0.3, 2.56, -0.49), Vector3(0.24, 0.53, 0.25), "#f6ca79"],
		["Cauda", Vector3(0, 1, 1.22), Vector3(0.45, 0.66, 1), "#86cba0"],
		["Patas", Vector3(-0.44, 0.33, -0.27), Vector3(0.32, 0.66, 0.35), "#8ed7ad"],
	]},
]

var activity: String
var model_index := 0
var part_index := 0
var finished := false
var rotation_step := 0
var edits: Dictionary = {}
var config := ConfigFile.new()
var slots: Array = []
var materials: Dictionary = {}
var furniture_nodes: Array[Node3D] = []

var preview: SubViewport
var model_root: Node3D
var tools_box: VBoxContainer
var model_label: Label
var part_label: Label
var status: Label
var finish_button: Button

func start_game(id: String) -> void:
	for old in get_children():
		remove_child(old)
		old.queue_free()
	activity = id
	finished = false
	model_index = 0
	part_index = 0
	rotation_step = 0
	edits.clear()
	config = ConfigFile.new()
	config.load(SAVE_PATH)
	slots = [0, 1, 2, 3, 4]
	var saved_slots = config.get_value("casa", "lugares", slots)
	if saved_slots is Array:
		var ordered: Array = saved_slots.duplicate()
		ordered.sort()
		if ordered == slots:
			slots = saved_slots.duplicate()
	var hint := "Mude a cor ou a posição de três móveis e salve seu quarto."
	if activity == "studio":
		hint = "Escolha uma escultura, pinte cada parte e assine a obra."
	var instructions := _label(hint)
	instructions.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(instructions)
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 16)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(body)
	var frame := SubViewportContainer.new()
	frame.stretch = true
	frame.custom_minimum_size = Vector2(240, 235)
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(frame)
	preview = SubViewport.new()
	preview.own_world_3d = true
	preview.handle_input_locally = false
	frame.add_child(preview)
	tools_box = VBoxContainer.new()
	tools_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tools_box.size_flags_stretch_ratio = 0.8
	tools_box.alignment = BoxContainer.ALIGNMENT_CENTER
	tools_box.add_theme_constant_override("separation", 6)
	body.add_child(tools_box)
	if activity == "studio":
		model_label = _selector(tools_box, _select_model)
	part_label = _selector(tools_box, _select_part)
	var palette := GridContainer.new()
	palette.columns = 3
	tools_box.add_child(palette)
	for swatch_name in PALETTE:
		var swatch := _button(swatch_name, _paint.bind(swatch_name))
		var shade := Color(PALETTE[swatch_name])
		for state in ["normal", "hover", "pressed", "hover_pressed"]:
			var style := StyleBoxFlat.new()
			style.bg_color = shade.darkened(0.1) if state == "pressed" else shade
			style.set_corner_radius_all(8)
			swatch.add_theme_stylebox_override(state, style)
		for key in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
			swatch.add_theme_color_override(key, Color("#29203e"))
		palette.add_child(swatch)
	if activity == "studio":
		tools_box.add_child(_button("Girar escultura", _rotate_model))
	else:
		tools_box.add_child(_button("Trocar de lugar", _move_furniture))
	status = _label("")
	tools_box.add_child(status)
	finish_button = _button("Salvar quarto" if activity == "house" else "Assinar obra", _finish)
	tools_box.add_child(finish_button)
	_build_preview()
	_update_ui()

func _label(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 18)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _button(title: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = title
	button.custom_minimum_size = Vector2(52, 48)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(action)
	return button

func _selector(parent: Control, action: Callable) -> Label:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var previous := _button("‹", action.bind(-1))
	previous.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	row.add_child(previous)
	var label := _label("")
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	var next := _button("›", action.bind(1))
	next.size_flags_horizontal = Control.SIZE_SHRINK_END
	row.add_child(next)
	return label

func _section() -> String:
	return "casa" if activity == "house" else str(MODELS[model_index].title)

func _parts_count() -> int:
	return FURNITURE.size() if activity == "house" else MODELS[model_index].parts.size()

func _part_name(index: int) -> String:
	if activity == "house":
		return FURNITURE[index]
	return str(MODELS[model_index].parts[index][0])

func _update_ui() -> void:
	var edited: Dictionary = edits.get(_section(), {})
	var title := _part_name(part_index)
	part_label.text = "%s  %d/%d" % [title, part_index + 1, _parts_count()]
	var goal := 3 if activity == "house" else _parts_count()
	if activity == "studio":
		model_label.text = _section()
	status.text = ("%d de %d móveis decorados" if activity == "house" else "%d de %d partes pintadas") % [mini(edited.size(), goal), goal]
	finish_button.disabled = finished or edited.size() < goal

func _select_part(direction: int) -> void:
	part_index = posmod(part_index + direction, _parts_count())
	_update_ui()

func _select_model(direction: int) -> void:
	model_index = posmod(model_index + direction, MODELS.size())
	part_index = 0
	rotation_step = 0
	_build_art()
	_update_ui()

func _mark_edited() -> void:
	if not edits.has(_section()):
		edits[_section()] = {}
	edits[_section()][part_index] = true
	preview.render_target_update_mode = SubViewport.UPDATE_ONCE
	_update_ui()

func _paint(swatch_name: String) -> void:
	if finished:
		return
	var shade := Color(PALETTE[swatch_name])
	var material: StandardMaterial3D = materials[part_index]
	material.albedo_color = shade
	config.set_value(_section(), _part_name(part_index), shade.to_html(false))
	_mark_edited()

func _move_furniture() -> void:
	if finished:
		return
	var next_slot := (int(slots[part_index]) + 1) % slots.size()
	var other := slots.find(next_slot)
	slots[other] = slots[part_index]
	slots[part_index] = next_slot
	furniture_nodes[other].position = ROOM_SLOTS[slots[other]]
	furniture_nodes[part_index].position = ROOM_SLOTS[next_slot]
	_mark_edited()

func _rotate_model() -> void:
	rotation_step = (rotation_step + 1) % 8
	model_root.rotation.y = rotation_step * TAU / 8.0
	preview.render_target_update_mode = SubViewport.UPDATE_ONCE

func _finish() -> void:
	if finished or finish_button.disabled:
		return
	if activity == "house":
		config.set_value("casa", "lugares", slots)
	if config.save(SAVE_PATH) != OK:
		status.text = "Não foi possível salvar. Tente de novo."
		return
	finished = true
	finish_button.disabled = true
	completed.emit()

func _build_preview() -> void:
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("#d2e1df") if activity == "house" else Color("#ded7ec")
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color.WHITE
	world.environment.ambient_light_energy = 0.66
	preview.add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -24, 0)
	sun.light_energy = 0.75
	preview.add_child(sun)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.current = true
	preview.add_child(camera)
	if activity == "house":
		camera.size = 7.6
		camera.look_at_from_position(Vector3(5.3, 5.8, 8.0), Vector3(0, 0.85, 0))
		_build_room()
	else:
		camera.size = 4.5
		camera.look_at_from_position(Vector3(3.4, 3.0, -7.5), Vector3(0, 1.25, 0))
		_build_art()
	preview.render_target_update_mode = SubViewport.UPDATE_ONCE

func _part_material(index: int, initial: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.from_string(str(config.get_value(_section(), _part_name(index), initial.to_html(false))), initial)
	materials[index] = material
	return material

func _shape(parent: Node3D, mesh: Mesh, pos: Vector3, dimensions: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = pos
	instance.scale = dimensions
	parent.add_child(instance)
	return instance

func _solid(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	return material

func _build_room() -> void:
	materials.clear()
	furniture_nodes.clear()
	model_root = Node3D.new()
	preview.add_child(model_root)
	var block := BoxMesh.new()
	var wood := _solid(WOOD)
	var linen := _solid(Color("#f6e9d5"))
	_shape(model_root, block, Vector3(0,-0.14,0), Vector3(6.6,0.28,4.8), _solid(Color("#cfab88")))
	_shape(model_root, block, Vector3(0,1.05,-2.35), Vector3(6.6,2.1,0.14), _solid(Color("#e6ccb9")))
	_shape(model_root, block, Vector3(-3.24,1.05,0), Vector3(0.14,2.1,4.8), _solid(Color("#d8bca9")))
	var window_frame := _solid(Color("#fff2d4"))
	_shape(model_root, block, Vector3(-0.8,1.36,-2.24), Vector3(2.2,1.1,0.13), window_frame)
	_shape(model_root, block, Vector3(-0.8,1.36,-2.15), Vector3(1.98,0.9,0.06), _solid(Color("#91cdda")))
	_shape(model_root, block, Vector3(-0.8,1.36,-2.10), Vector3(0.10,0.95,0.05), window_frame)
	for index in range(FURNITURE.size()):
		var group := Node3D.new()
		group.position = ROOM_SLOTS[slots[index]]
		model_root.add_child(group)
		furniture_nodes.append(group)
		var fabric := _part_material(index, [Color("#b8a4db"), Color("#88bbae"), Color("#db9f9a"), Color("#c78b68"), Color("#a7abc9")][index])
		match index:
			0:
				_shape(group, block, Vector3(0,0.23,0), Vector3(1.36,0.4,1.65), wood)
				_shape(group, block, Vector3(0,0.5,0.14), Vector3(1.4,0.22,1.36), fabric)
				_shape(group, block, Vector3(0,0.52,-0.61), Vector3(1.05,0.19,0.34), linen)
			1:
				_shape(group, block, Vector3(0,0.41,0), Vector3(1.5,0.36,0.85), fabric)
				_shape(group, block, Vector3(0,0.72,-0.34), Vector3(1.5,0.60,0.26), fabric)
				for x in [-0.70, 0.70]:
					_shape(group, block, Vector3(x,0.52,0), Vector3(0.20,0.46,0.90), fabric)
			2:
				_shape(group, block, Vector3(0,0.04,0), Vector3(1.52,0.08,0.96), fabric)
				for x in [-0.58,0.58]:
					_shape(group, block, Vector3(x,0.084,0), Vector3(0.045,0.01,0.92), linen)
			3:
				_shape(group, block, Vector3(0,0.70,0), Vector3(1.24,0.16,0.80), fabric)
				for x in [-0.46,0.46]:
					for z in [-0.25,0.25]:
						_shape(group, block, Vector3(x,0.32,z), Vector3(0.12,0.65,0.12), wood)
			4:
				_shape(group, block, Vector3(0,0.85,0), Vector3(1.05,1.70,0.6), fabric)
				for x in [-0.14,0.14]:
					_shape(group, block, Vector3(x,0.87,0.34), Vector3(0.07,0.16,0.08), linen)

func _build_art() -> void:
	if is_instance_valid(model_root) and model_root.get_parent() == preview:
		model_root.hide()
		model_root.queue_free()
	model_root = Node3D.new()
	preview.add_child(model_root)
	materials.clear()
	var block := BoxMesh.new()
	var ball := SphereMesh.new()
	ball.radial_segments = 16
	ball.rings = 8
	var title := _section()
	var sculpt_mesh: Mesh = block if title == "Castelo" else ball
	_shape(model_root, block, Vector3(0,-0.1,0), Vector3(3.3,0.2,3.3), _solid(Color("#bcabcf")))
	var parts: Array = MODELS[model_index].parts
	for index in range(parts.size()):
		var p: Array = parts[index]
		var material := _part_material(index, Color(p[3]))
		_shape(model_root, sculpt_mesh, p[1], p[2], material)
		if p[0] == "Patas":
			var foot: Vector3 = p[1]
			for delta in [Vector3(-2*foot.x,0,0), Vector3(0,0,0.65), Vector3(-2*foot.x,0,0.65)]:
				_shape(model_root, sculpt_mesh, foot + delta, p[2], material)
		elif p[0] == "Orelhas":
			var ear: Vector3 = p[1]
			ear.x = -ear.x
			_shape(model_root, sculpt_mesh, ear, p[2], material)
	if title in ["Cachorrinho","Unicórnio","Dragão das Estrelas"]:
		var eye_y := 1.64 if title == "Cachorrinho" else 2.01
		var eyes := _solid(Color("#453848"))
		for x in [-0.24,0.24]:
			_shape(model_root, ball, Vector3(x,eye_y,-1.075), Vector3(0.13,0.15,0.10), eyes)
	preview.render_target_update_mode = SubViewport.UPDATE_ONCE
