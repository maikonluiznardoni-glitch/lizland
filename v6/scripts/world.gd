extends Node3D

const Player = preload("res://scripts/player.gd")
const Joystick = preload("res://scripts/joystick.gd")
const MinigameWindow = preload("res://scripts/minigame_window.gd")
const GAME_LOCATIONS := ["house", "studio", "pet", "shop"]
const SAVE_PATH = "user://lizland6.cfg"
var player: Player
var stats: Label
var hint: Label
var message: Label
var touch_buttons: Array[Button] = []
var sprint_button: Button
var sprint_finger := -1
var sprint_mouse := false
var objects: Array[Dictionary] = []
var gems: Array[Dictionary] = []
var collected: Dictionary = {}
var visited: Dictionary = {}
var stars := 0
var nearby: Dictionary = {}
var elapsed := 0.0
var notice_left := 0.0
var rng := RandomNumberGenerator.new()
var materials: Dictionary = {}
var destination_map: Array[Dictionary] = []
var destination_panel: PanelContainer
var root_ui: Control
var minigame: MinigameWindow
var stick: Joystick
var water: MeshInstance3D

func _ready() -> void:
	rng.seed = 60031
	_load_progress()
	_build_environment()
	_build_world()
	player = Player.new()
	add_child(player)
	player.interact_requested.connect(_interact)
	_build_hud()
	_update_stats()
	_notice("Bem-vinda ao Jardim das Estrelas! Explore e encontre 8 cristais.")

func _load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		collected = config.get_value("progress", "collected", {})
		visited = config.get_value("progress", "visited", {})
		stars = int(config.get_value("progress", "stars", 0))

func _save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "collected", collected)
	config.set_value("progress", "visited", visited)
	config.set_value("progress", "stars", stars)
	config.save(SAVE_PATH)

func _mat(color: Color, roughness := 0.85) -> StandardMaterial3D:
	var key := color.to_html() + str(roughness)
	if not materials.has(key):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = roughness
		materials[key] = material
	return materials[key] as StandardMaterial3D

func _mesh(shape: Mesh, pos: Vector3, color: Color, scale_value := Vector3.ONE, roughness := 0.85) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = shape
	node.material_override = _mat(color, roughness)
	add_child(node)
	node.position = pos
	node.scale = scale_value
	return node

func _box(pos: Vector3, size: Vector3, color: Color, collide := false) -> MeshInstance3D:
	var shape := BoxMesh.new()
	shape.size = size
	var mesh := _mesh(shape, pos, color)
	if collide:
		_collision(pos, size)
	return mesh

func _sphere(pos: Vector3, size: Vector3, color: Color, roughness := 0.85) -> MeshInstance3D:
	var shape := SphereMesh.new()
	shape.radius = 0.5
	shape.height = 1.0
	shape.radial_segments = 16
	shape.rings = 8
	return _mesh(shape, pos, color, size, roughness)

func _cylinder(pos: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.top_radius = radius
	shape.bottom_radius = radius
	shape.height = height
	shape.radial_segments = 24
	return _mesh(shape, pos, color)

func _collision(pos: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	add_child(body)
	body.position = pos
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("#599ad4")
	sky_material.sky_horizon_color = Color("#d0edf6")
	sky_material.ground_bottom_color = Color("#a6c690")
	sky_material.ground_horizon_color = Color("#d1e3c0")
	sky.sky_material = sky_material
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#dfe9ff")
	env.ambient_light_energy = 0.42
	env.fog_enabled = true
	env.fog_light_color = Color("#d8e8ee")
	env.fog_density = 0.007
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color("#fff0d2")
	sun.light_energy = 0.52
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 55
	add_child(sun)
	sun.rotation_degrees = Vector3(-48, -37, 0)

func _gather_bounds(node: Node3D, inv: Transform3D) -> AABB:
	var result := AABB()
	var valid := false
	if node is MeshInstance3D:
		var instance := node as MeshInstance3D
		result = (inv * instance.global_transform) * instance.get_aabb()
		valid = true
	for child in node.get_children():
		if child is Node3D:
			var b := _gather_bounds(child as Node3D, inv)
			if b.size.length_squared() > 0:
				result = result.merge(b) if valid else b
				valid = true
	return result

func _model(file_name: String, pos: Vector3, height: float, angle := 0.0) -> Node3D:
	var path := "res://assets/" + file_name + ".glb"
	if not ResourceLoader.exists(path):
		return null
	var packed := load(path) as PackedScene
	if packed == null:
		return null
	var model := packed.instantiate() as Node3D
	if model == null:
		return null
	var wrapper := Node3D.new()
	add_child(wrapper)
	wrapper.add_child(model)
	var bounds := _gather_bounds(model, model.global_transform.affine_inverse())
	if bounds.size.y > 0.001:
		var ratio := height / bounds.size.y
		model.scale = Vector3.ONE * ratio
		model.position = -Vector3(bounds.get_center().x, bounds.position.y, bounds.get_center().z) * ratio
	wrapper.position = pos
	wrapper.rotation.y = angle
	return wrapper

func _path(a: Vector3, b: Vector3, width: float = 2.6) -> void:
	var vec := b - a
	var middle := (a + b) / 2.0
	middle.y = 0.025
	var mesh := _box(middle, Vector3(width, 0.06, vec.length()), Color("#ceaa78"))
	mesh.rotation.y = atan2(vec.x, vec.z)

func _place(id: String, title: String, pos: Vector3, description: String, type: String) -> void:
	var marker := Label3D.new()
	marker.text = title
	marker.font_size = 48
	marker.pixel_size = 0.006
	marker.outline_size = 10
	marker.modulate = Color("#fff8e9")
	marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	marker.no_depth_test = false
	add_child(marker)
	marker.position = pos + Vector3(0, 2.8, 0)
	objects.append({"id": id, "name": title, "pos": pos, "description": description, "type": type})
	destination_map.append({"pos": pos, "name": title})

func _flower(pos: Vector3, color: Color) -> void:
	_cylinder(pos + Vector3(0, .19, 0), .025, .38, Color("#649b56"))
	_sphere(pos + Vector3(0, .43, 0), Vector3(.26, .13, .26), color)

func _build_world() -> void:
	_box(Vector3(0, -.42, 0), Vector3(96, .8, 96), Color("#79a65d"), true)
	# Caminhos conectam a praça, as casas, o portal e o jardim.
	_path(Vector3(-16,0,0), Vector3(16,0,0))
	_path(Vector3(0,0,-25), Vector3(0,0,-1.3))
	_path(Vector3(0,0,1.3), Vector3(0,0,24))
	for x in [-15.0, 15.0]:
		_path(Vector3(x,0,1.3), Vector3(x,0,5))
	for x in [-16.0, 16.0]:
		_path(Vector3(x,0,-15), Vector3(x,0,-1.3))
	_cylinder(Vector3(0,.23,0), 2.7, .46, Color("#e9d9c9"))
	water = _cylinder(Vector3(0,.48,0), 2.25, .08, Color("#75c4de"))
	water.material_override = _mat(Color("#75c4de"), .2)
	_cylinder(Vector3(0,.84,0), .45, .8, Color("#ede4d6"))
	_cylinder(Vector3(0,1.29,0), .88, .18, Color("#eadbce"))
	_sphere(Vector3(0,1.53,0), Vector3(.3,.55,.3), Color("#b8e9ef"), .18)
	_collision(Vector3(0,.5,0), Vector3(5.4,1.0,5.4))
	var locations := [
		["house", "Minha casa", Vector3(-15,0,5), "Decore sua casa."],
		["studio", "Ateliê criativo", Vector3(15,0,5), "Escolha uma escultura e pinte no ateliê."],
		["castle", "Torre das estrelas", Vector3(0,0,-25), "A torre guarda a surpresa final. Reúna os oito cristais."],
		["pet", "Jardim dos amigos", Vector3(-16,0,-15), "Explore o bosque e procure cristais escondidos."],
		["shop", "Vila das flores", Vector3(16,0,-15), "Visite a vila, aprecie as flores e descubra seus arredores."],
		["park", "Trilha de saltos", Vector3(0,0,24), "Pule de plataforma em plataforma para alcançar o cristal no alto."]
	]
	for loc in locations:
		var pos: Vector3 = loc[2]
		var id: String = loc[0]
		if id == "castle":
			_model("building_tower", pos, 8.0)
			_collision(pos + Vector3(0, 2.5, 0), Vector3(3.8,5,3.8))
			_place(id, loc[1], pos + Vector3(0,0,3.4), loc[3], "landmark")
		elif id == "park":
			_place(id, loc[1], pos + Vector3(0,0,-2), loc[3], "landmark")
		else:
			_model("building_house", pos, 4.4, PI if pos.z < 0 else 0.0)
			_collision(pos + Vector3(0,1.7,0), Vector3(4.8,3.4,4.0))
			_place(id, loc[1], pos + Vector3(0,0,3.0 if pos.z < 0 else -3.0), loc[3], "landmark")
	# Modelos de ambiente Kenney, distribuídos fora dos caminhos e dos prédios.
	for i in range(44):
		var angle := float(i) * 2.39996
		var radius := 23.0 + float(i % 5) * 4.2
		var pos := Vector3(cos(angle)*radius,0,sin(angle)*radius)
		if absf(pos.x) < 3.5 or absf(pos.z) < 3.5:
			continue
		var clear := true
		for loc in locations:
			if pos.distance_to(loc[2]) < 7.0:
				clear = false
		if clear:
			_model("tree_pine" if i % 3 == 0 else "tree_oak", pos, rng.randf_range(3.0,5.8), angle)
			_collision(pos + Vector3(0,1,0), Vector3(.75,2,.75))
			if i % 4 == 0:
				_model("rock_large", pos + Vector3(1.7,0,.8), .8, angle)
	for i in range(58):
		var pos := Vector3(rng.randf_range(-26,26),0,rng.randf_range(-23,23))
		if absf(pos.x) > 3.0 and absf(pos.z) > 3.0:
			_flower(pos, [Color("#f29cbe"), Color("#f4d36f"), Color("#c5a4ed"), Color("#fff5dd")][i % 4])
	# As plataformas sobem em zigue-zague, com espaço para uma tentativa sem corrida.
	for i in range(5):
		var x := -1.5 if i % 2 == 0 else 1.5
		var top := 0.65 + float(i) * 0.54
		var pos := Vector3(x, top - .25, 25.0 + float(i) * 2.7)
		var color: Color = [Color("#dd9bbb"), Color("#9dbde4"), Color("#c4a5df")][i % 3]
		_box(pos, Vector3(2.8, .5, 2.4), color, true)
		_box(pos + Vector3(0, .12, 0), Vector3(2.81, .12, 2.41), color.lightened(.25))
		_box(Vector3(pos.x, (top - .5) / 2.0, pos.z), Vector3(.62, top - .5, .62), color.darkened(.22))
	var gem_positions := [Vector3(-6,.75,7),Vector3(6,.75,-7),Vector3(-11,.75,13),Vector3(11,.75,13),Vector3(-10,.75,-11),Vector3(10,.75,-11),Vector3(5,.75,-23),Vector3(-1.5,3.56,35.8)]
	for i in range(gem_positions.size()):
		var mesh := PrismMesh.new()
		mesh.size = Vector3(.48,.72,.48)
		var gem := _mesh(mesh, gem_positions[i], Color("#ffcf63"), Vector3.ONE, .25)
		gem.visible = not collected.has(str(i))
		gems.append({"id": str(i), "mesh": gem, "base": gem_positions[i]})

func _panel_style(bg: Color, radius: int = 16) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.set_corner_radius_all(radius)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style

func _label(text_value: String, font: int = 19) -> Label:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", font)
	label.add_theme_color_override("font_color", Color("#fffaf3"))
	label.add_theme_color_override("font_shadow_color", Color("#23344f"))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label

func _button(text_value: String) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(116,52)
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_stylebox_override("normal", _panel_style(Color("#574b87")))
	button.add_theme_stylebox_override("hover", _panel_style(Color("#725daa")))
	button.add_theme_stylebox_override("pressed", _panel_style(Color("#987ac2")))
	button.focus_mode = Control.FOCUS_NONE
	touch_buttons.append(button)
	return button

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	root_ui = Control.new()
	layer.add_child(root_ui)
	root_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top := HBoxContainer.new()
	root_ui.add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 16
	top.offset_top = 12
	top.offset_right = -16
	top.add_theme_constant_override("separation", 10)
	stats = _label("", 23)
	top.add_child(stats)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(spacer)
	var map_button := _button("Destinos")
	top.add_child(map_button)
	map_button.pressed.connect(_toggle_destinations)
	var home_button := _button("Praça")
	top.add_child(home_button)
	home_button.pressed.connect(func(): player.position = player.respawn; player.velocity = Vector3.ZERO)
	message = _label("", 21)
	root_ui.add_child(message)
	message.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	message.offset_left = 185
	message.offset_right = -185
	message.offset_top = 75
	message.offset_bottom = 127
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint = _label("", 19)
	root_ui.add_child(hint)
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_left = 200
	hint.offset_right = -175
	hint.offset_top = -105
	hint.offset_bottom = -56
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stick = Joystick.new()
	root_ui.add_child(stick)
	stick.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	stick.offset_left = 28
	stick.offset_top = -177
	stick.offset_right = 176
	stick.offset_bottom = -29
	stick.moved.connect(func(value: Vector2): player.joystick = value)
	var actions := VBoxContainer.new()
	root_ui.add_child(actions)
	actions.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	actions.offset_left = -146
	actions.offset_right = -20
	actions.offset_top = -252
	actions.offset_bottom = -20
	var camera_button := _button("Câmera")
	actions.add_child(camera_button)
	camera_button.pressed.connect(player.toggle_camera)
	var jump := _button("Pular")
	actions.add_child(jump)
	jump.pressed.connect(player.request_jump)
	var action := _button("Interagir")
	actions.add_child(action)
	action.pressed.connect(_interact)
	sprint_button = _button("Correr")
	actions.add_child(sprint_button)
	sprint_button.button_down.connect(func():
		sprint_mouse = true
		_update_sprint()
	)
	sprint_button.button_up.connect(func():
		sprint_mouse = false
		_update_sprint()
	)
	destination_panel = PanelContainer.new()
	root_ui.add_child(destination_panel)
	destination_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	destination_panel.offset_left = -270
	destination_panel.offset_right = -12
	destination_panel.offset_top = -240
	destination_panel.offset_bottom = 240
	destination_panel.add_theme_stylebox_override("panel", _panel_style(Color("#352a58")))
	var destinations := VBoxContainer.new()
	destination_panel.add_child(destinations)
	destinations.add_child(_label("Lugares do vale",20))
	for dest in destination_map:
		var button := _button(dest["name"])
		destinations.add_child(button)
		var pos: Vector3 = dest["pos"]
		button.pressed.connect(func(): player.position = pos + Vector3(0,.12,0); player.velocity = Vector3.ZERO; destination_panel.hide())
	var close := _button("Fechar")
	destinations.add_child(close)
	close.pressed.connect(destination_panel.hide)
	destination_panel.hide()

func _input(event: InputEvent) -> void:
	if minigame != null or not event is InputEventScreenTouch:
		return
	if not event.pressed or event.canceled:
		if event.index == sprint_finger:
			sprint_finger = -1
			_update_sprint()
			get_viewport().set_input_as_handled()
		return
	# O menu de destinos aparece sobre os controles.
	for i in range(touch_buttons.size() - 1, -1, -1):
		var button := touch_buttons[i]
		if not button.is_visible_in_tree() or not button.get_global_rect().has_point(event.position):
			continue
		get_viewport().set_input_as_handled()
		if button == sprint_button:
			if sprint_finger == -1:
				sprint_finger = event.index
				_update_sprint()
		else:
			button.pressed.emit()
		return

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and sprint_button != null:
		sprint_finger = -1
		sprint_mouse = false
		_update_sprint()

func _update_sprint() -> void:
	player.sprint_touch = sprint_mouse or sprint_finger != -1
	sprint_button.text = "Correndo" if player.sprint_touch else "Correr"

func _toggle_destinations() -> void:
	destination_panel.visible = not destination_panel.visible

func _notice(text_value: String) -> void:
	message.text = text_value
	notice_left = 3.5

func _update_stats() -> void:
	stats.text = "LIZLAND 6   |   Estrelas %d   |   Cristais %d/8" % [stars,collected.size()]

func _interact() -> void:
	if minigame != null:
		return
	if nearby.is_empty():
		_notice("Aproxime-se de um lugar para interagir.")
		return
	var id: String = nearby["id"]
	if id == "castle" and collected.size() == 8:
		if not visited.has("treasure"):
			visited["treasure"] = true
			stars += 20
			_save_progress()
			_update_stats()
		_notice("Parabéns! Você encontrou o tesouro das estrelas!")
		return
	if not visited.has(id):
		visited[id] = true
		stars += 2
		_save_progress()
		_update_stats()
	if id in GAME_LOCATIONS:
		_open_minigame(id, nearby["name"])
	else:
		_notice(nearby["description"])

func _open_minigame(id: String, title: String) -> void:
	destination_panel.hide()
	stick._release()
	player.touch_camera_id = -1
	player.jump_requested = false
	sprint_mouse = false
	sprint_finger = -1
	_update_sprint()
	player.velocity = Vector3.ZERO
	player.set_physics_process(false)
	player.set_process_unhandled_input(false)
	root_ui.hide()
	minigame = MinigameWindow.new()
	root_ui.get_parent().add_child(minigame)
	minigame.closed.connect(_close_minigame)
	minigame.won.connect(_award_minigame.bind(id))
	minigame.open_game(id, title, visited.has("game_" + id))

func _award_minigame(id: String) -> void:
	var key := "game_" + id
	if visited.has(key):
		return
	visited[key] = true
	stars += 5
	_save_progress()
	_update_stats()

func _close_minigame() -> void:
	minigame.hide()
	minigame.set_process_input(false)
	minigame.queue_free()
	minigame = null
	root_ui.show()
	player.set_process_unhandled_input(true)
	player.set_physics_process(true)

func _process(delta: float) -> void:
	if player == null or minigame != null:
		return
	elapsed += delta
	if notice_left > 0:
		notice_left -= delta
		if notice_left <= 0:
			message.text = ""
	nearby = {}
	var best := 2.6
	for obj in objects:
		var p: Vector3 = obj["pos"]
		var distance := player.position.distance_to(p)
		if distance < best:
			best = distance
			nearby = obj
	hint.text = "Explore! Use o controle, WASD ou as setas." if nearby.is_empty() else "Interagir: " + str(nearby["name"])
	for gem in gems:
		if collected.has(gem["id"]):
			continue
		var mesh: MeshInstance3D = gem["mesh"]
		var base: Vector3 = gem["base"]
		mesh.position.y = base.y + sin(elapsed * 2.4 + float(base.x)) * .13
		mesh.rotation.y += delta * 1.6
		if player.position.distance_to(mesh.position) < 1.25:
			collected[gem["id"]] = true
			mesh.hide()
			stars += 3
			_save_progress()
			_update_stats()
			_notice("Cristal encontrado! %d de 8" % collected.size())
