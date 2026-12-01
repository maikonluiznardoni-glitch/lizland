extends CharacterBody3D
## Movimento por física, câmera orbital e primeira pessoa.
const WALK_SPEED: float = 4.8
const RUN_SPEED: float = 7.4
const ACCEL: float = 18.0
const JUMP_VELOCITY: float = 6.0
var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var camera_rig: Node3D
var pitch_pivot: Node3D
var arm: SpringArm3D
var camera: Camera3D
var visual: Node3D
var anim: AnimationPlayer
var legs: Array[Node3D] = []
var arms: Array[Node3D] = []
var joystick: Vector2 = Vector2.ZERO
var jump_requested := false
var sprint_touch := false
var first_person := false
var yaw := 0.0
var pitch := -0.20
var elapsed := 0.0
var respawn := Vector3(0, 0.15, 8)
var touch_camera_id := -1
var active_clip: StringName
signal interact_requested

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 0.35
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.30
	capsule.height = 1.65
	collision.shape = capsule
	collision.position.y = 0.825
	add_child(collision)
	visual = Node3D.new()
	add_child(visual)
	_load_character()
	camera_rig = Node3D.new()
	add_child(camera_rig)
	camera_rig.position.y = 1.52
	pitch_pivot = Node3D.new()
	camera_rig.add_child(pitch_pivot)
	pitch_pivot.rotation.x = pitch
	arm = SpringArm3D.new()
	arm.spring_length = 5.8
	arm.collision_mask = 1
	arm.margin = 0.18
	var sphere := SphereShape3D.new()
	sphere.radius = 0.18
	arm.shape = sphere
	pitch_pivot.add_child(arm)
	camera = Camera3D.new()
	camera.fov = 68
	camera.near = 0.08
	camera.far = 180
	arm.add_child(camera)
	camera.current = true
	position = respawn

func _load_character() -> void:
	# Modelo opcional obtido de um pacote CC0. Sem dependência externa em execução.
	var path := "res://assets/character/Mage.glb"
	if ResourceLoader.exists(path):
		var scene := load(path) as PackedScene
		if scene != null:
			var model := scene.instantiate() as Node3D
			if model != null:
				visual.add_child(model)
				for accessory_name in ["Spellbook", "Spellbook_open", "1H_Wand", "2H_Staff"]:
					var accessory := model.find_child(accessory_name, true, false) as Node3D
					if accessory != null:
						accessory.hide()
				var bounds := _bounds(model, model.global_transform.affine_inverse())
				if bounds.size.y > 0.01:
					var factor: float = 1.65 / bounds.size.y
					model.scale = Vector3.ONE * factor
					model.position = -Vector3(bounds.get_center().x, bounds.position.y, bounds.get_center().z) * factor
					anim = _find_animation(model)
					if anim != null:
						_play_clip(&"Idle")
					return
	# Avatar provisório: substituível sem mudar o controlador.
	_build_placeholder()

func _bounds(root: Node3D, inverse: Transform3D) -> AABB:
	if not root.visible:
		return AABB()
	var merged := AABB()
	var started := false
	if root is MeshInstance3D:
		var mesh_node := root as MeshInstance3D
		merged = (inverse * mesh_node.global_transform) * mesh_node.get_aabb()
		started = true
	for child in root.get_children():
		if child is Node3D:
			var b := _bounds(child as Node3D, inverse)
			if b.size.length_squared() > 0.0:
				if started:
					merged = merged.merge(b)
				else:
					merged = b
					started = true
	return merged

func _find_animation(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var a := _find_animation(child)
		if a != null:
			return a
	return null

func _play_clip(clip: StringName, loop := true) -> void:
	if active_clip == clip or not anim.has_animation(clip):
		return
	var animation := anim.get_animation(clip)
	animation.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	active_clip = clip
	anim.play(clip, 0.15)

func _sphere(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 16
	mesh.rings = 8
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	instance.material_override = material
	parent.add_child(instance)
	instance.position = pos
	instance.scale = size
	return instance

func _build_placeholder() -> void:
	var skin := Color("#efbb96")
	var hair := Color("#754b3d")
	var shirt := Color("#df85ad")
	var trousers := Color("#7773b4")
	for sign_value in [-1.0, 1.0]:
		var leg := Node3D.new()
		visual.add_child(leg)
		leg.position = Vector3(sign_value * 0.16, 0.59, 0)
		_sphere(leg, Vector3(0, -0.24, 0), Vector3(0.28, 0.55, 0.28), trousers)
		_sphere(leg, Vector3(0, -0.48, 0.07), Vector3(0.32, 0.21, 0.40), Color("#fff1e8"))
		legs.append(leg)
		var limb := Node3D.new()
		visual.add_child(limb)
		limb.position = Vector3(sign_value * 0.37, 1.05, 0)
		_sphere(limb, Vector3(0, -0.14, 0), Vector3(0.23, 0.34, 0.25), shirt)
		_sphere(limb, Vector3(0, -0.32, 0), Vector3(0.20, 0.22, 0.20), skin)
		arms.append(limb)
	_sphere(visual, Vector3(0, 0.88, 0), Vector3(0.66, 0.62, 0.39), shirt)
	_sphere(visual, Vector3(0, 1.39, 0), Vector3(0.69, 0.68, 0.65), skin)
	_sphere(visual, Vector3(0, 1.61, -0.04), Vector3(0.77, 0.40, 0.70), hair)
	_sphere(visual, Vector3(0, 1.41, -0.20), Vector3(0.73, 0.69, 0.38), hair)
	for sign_value in [-1.0, 1.0]:
		_sphere(visual, Vector3(sign_value * 0.15, 1.41, 0.304), Vector3(0.13, 0.17, 0.045), Color("#fff9f0"))
		_sphere(visual, Vector3(sign_value * 0.15, 1.41, 0.329), Vector3(0.075, 0.115, 0.025), Color("#51404e"))
	_sphere(visual, Vector3(0, 1.23, 0.29), Vector3(0.16, 0.06, 0.04), Color("#be727b"))

func request_jump() -> void:
	jump_requested = true

func toggle_camera() -> void:
	first_person = not first_person
	visual.visible = not first_person
	arm.spring_length = 0.05 if first_person else 5.8
	camera.fov = 75 if first_person else 68

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_SPACE:
			request_jump()
		elif event.physical_keycode == KEY_C:
			toggle_camera()
		elif event.physical_keycode == KEY_E:
			interact_requested.emit()
	if event is InputEventMouseMotion and (Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE)):
		yaw -= event.relative.x * 0.0045
		pitch = clampf(pitch - event.relative.y * 0.0045, -0.95, 0.60)
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.40 and touch_camera_id == -1:
			touch_camera_id = event.index
		elif (not event.pressed or event.canceled) and event.index == touch_camera_id:
			touch_camera_id = -1
	if event is InputEventScreenDrag and event.index == touch_camera_id:
		yaw -= event.relative.x * 0.006
		pitch = clampf(pitch - event.relative.y * 0.006, -0.95, 0.60)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		touch_camera_id = -1

func _physics_process(delta: float) -> void:
	elapsed += delta
	var direction_input := joystick
	direction_input.x += float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT))
	direction_input.y += float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))
	direction_input = direction_input.limit_length(1.0)
	if Input.is_physical_key_pressed(KEY_Q):
		yaw += 1.6 * delta
	if Input.is_physical_key_pressed(KEY_R):
		yaw -= 1.6 * delta
	camera_rig.rotation.y = lerp_angle(camera_rig.rotation.y, yaw, 1.0 - exp(-delta * 18.0))
	pitch_pivot.rotation.x = lerpf(pitch_pivot.rotation.x, pitch, 1.0 - exp(-delta * 18.0))
	var direction := Basis(Vector3.UP, yaw) * Vector3(direction_input.x, 0, direction_input.y)
	var running: bool = Input.is_physical_key_pressed(KEY_SHIFT) or sprint_touch
	var speed := RUN_SPEED if running else WALK_SPEED
	velocity.x = move_toward(velocity.x, direction.x * speed, ACCEL * delta)
	velocity.z = move_toward(velocity.z, direction.z * speed, ACCEL * delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif jump_requested:
		velocity.y = JUMP_VELOCITY
	jump_requested = false
	move_and_slide()
	var moving := Vector2(velocity.x, velocity.z).length() > 0.25
	if moving:
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(velocity.x, velocity.z), 1.0 - exp(-delta * 12.0))
	if anim != null:
		if not is_on_floor():
			_play_clip(&"Jump_Idle", false)
		elif moving:
			_play_clip(&"Running_A" if running else &"Walking_A")
		else:
			_play_clip(&"Idle")
	else:
		for i in range(legs.size()):
			var swing := sin(elapsed * (13.0 if running else 9.0) + float(i) * PI) * (0.55 if moving else 0.0)
			legs[i].rotation.x = swing
			arms[i].rotation.x = -swing * 0.70
	if position.y < -12.0:
		position = respawn
		velocity = Vector3.ZERO
