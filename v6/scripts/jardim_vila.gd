extends VBoxContainer
## O Jardim adapta o pet virtual; a banca adapta as listas em ordem do mercadinho.
signal completed

const CARE_NAMES := ["Comida", "Diversão", "Limpeza"]
const CARE_ACTIONS := ["Alimentar", "Brincar", "Dar banho"]
const CARE_REPLIES := ["Bolota abanou o rabo!", "Bolota trouxe a bolinha de volta!", "Bolota ficou cheirosinho!"]
const FLOWERS := ["Margarida", "Girassol", "Tulipa", "Rosa", "Violeta", "Hortênsia"]
const PETALS := [Color("#fff2dc"), Color("#ffc742"), Color("#ffad99"), Color("#ff91ab"), Color("#b49cf0"), Color("#94c9ec")]
const PETAL_COUNTS := [9, 12, 3, 5, 6, 4]
const BOUQUETS := 2
const STEMS := 3

class Illustration extends Control:
	var garden := false
	var happy := false
	var bouquet: Array[int] = []

	func _draw() -> void:
		var center := size * 0.5
		if garden:
			# Retrato de Bolota, com orelhas caídas e uma expressão feliz ao terminar.
			draw_circle(center + Vector2(0, 1), 45, Color("#cce2c4"), true, -1, true)
			var left := center + Vector2(-23, -8)
			var right := center + Vector2(23, -8)
			draw_line(left, left + Vector2(-4, 15), Color("#865843"), 18, true)
			draw_line(right, right + Vector2(4, 15), Color("#865843"), 18, true)
			draw_circle(center, 27, Color("#e0ac7c"), true, -1, true)
			for side in [-1, 1]:
				var eye := center + Vector2(side * 10, -4)
				if happy:
					draw_arc(eye, 3, PI, TAU, 10, Color("#432d35"), 2.5, true)
				else:
					draw_circle(eye, 3, Color("#432d35"), true, -1, true)
			draw_circle(center + Vector2(0, 10), 11, Color("#f8dcb0"), true, -1, true)
			draw_circle(center + Vector2(0, 6), 4.5, Color("#432d35"), true, -1, true)
			if happy:
				draw_circle(center + Vector2(0, 15), 4, Color("#d57e84"), true, -1, true)
			return
		# As flores escolhidas formam um buquê; os anéis vazios mostram o que falta.
		for i in range(STEMS):
			var head := center + Vector2((i - 1) * 40, -13 if i == 1 else -4)
			if i >= bouquet.size():
				draw_arc(head, 17, 0, TAU, 36, Color("#bbb3c7"), 2, true)
				continue
			var flower := bouquet[i]
			draw_line(center + Vector2(0, 34), head, Color("#86bd92"), 4, true)
			var count: int = PETAL_COUNTS[flower]
			for p in range(count):
				var offset := Vector2.UP.rotated(TAU * float(p) / count) * 9
				draw_circle(head + offset, 7.5, PETALS[flower], true, -1, true)
			draw_circle(head, 5, Color("#a96634"), true, -1, true)

var finished := false
var game_id := ""
var instructions: Label
var feedback: Label
var illustration: Illustration
var values: Array[int] = []
var meters: Array[ProgressBar] = []
var buttons: Array[Button] = []
var order: Array[int] = []
var delivered := 0

func start_game(id: String) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	finished = false
	game_id = id
	meters.clear()
	buttons.clear()
	order.clear()
	delivered = 0
	add_theme_constant_override("separation", 8)
	instructions = _label(self, 19)
	illustration = Illustration.new()
	illustration.custom_minimum_size.y = 94
	illustration.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(illustration)
	if id == "pet":
		_build_garden()
	elif id == "shop":
		_build_stall()
	feedback = _label(self, 17)

func _label(parent: Control, font_size: int) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label

func _button(parent: Control, title: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = title
	button.add_theme_font_size_override("font_size", 17)
	button.custom_minimum_size = Vector2(0, 49)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(action)
	parent.add_child(button)
	buttons.append(button)
	return button

func _build_garden() -> void:
	illustration.garden = true
	instructions.text = "Cuide de Bolota até encher as três barrinhas."
	values.assign([50, 75, 50])
	for i in range(CARE_NAMES.size()):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		add_child(row)
		var name_label := _label(row, 16)
		name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		name_label.custom_minimum_size.x = 68
		name_label.text = CARE_NAMES[i]
		var meter := ProgressBar.new()
		meter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		meter.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		meter.custom_minimum_size = Vector2(60, 25)
		meter.value = values[i]
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color("#65916b")
		fill.set_corner_radius_all(5)
		meter.add_theme_stylebox_override("fill", fill)
		row.add_child(meter)
		meters.append(meter)
		var action := _button(row, CARE_ACTIONS[i], _care.bind(i))
		action.size_flags_horizontal = Control.SIZE_SHRINK_END
		action.custom_minimum_size.x = 106

func _care(index: int) -> void:
	if finished or game_id != "pet" or values[index] >= 100:
		return
	values[index] = mini(100, values[index] + 25)
	meters[index].value = values[index]
	buttons[index].disabled = values[index] == 100
	feedback.text = CARE_REPLIES[index]
	if values.min() == 100:
		illustration.happy = true
		illustration.queue_redraw()
		_finish("Bolota está alimentado, limpo e feliz!")

func _build_stall() -> void:
	var shelves := GridContainer.new()
	shelves.columns = 2
	shelves.add_theme_constant_override("h_separation", 8)
	shelves.add_theme_constant_override("v_separation", 6)
	add_child(shelves)
	for i in range(FLOWERS.size()):
		_button(shelves, FLOWERS[i], _pick_flower.bind(i))
	_new_order()

func _new_order() -> void:
	var stock: Array[int] = [0, 1, 2, 3, 4, 5]
	stock.shuffle()
	order = stock.slice(0, STEMS)
	illustration.bouquet.clear()
	illustration.queue_redraw()
	var names := PackedStringArray()
	for flower in order:
		names.append(FLOWERS[flower])
	instructions.text = "Buquê %d de %d — toque nas flores nesta ordem:\n%s" % [delivered + 1, BOUQUETS, "  →  ".join(names)]

func _pick_flower(index: int) -> void:
	if finished or game_id != "shop":
		return
	var slot := illustration.bouquet.size()
	if index != order[slot]:
		feedback.text = "Procure a próxima flor: %s." % FLOWERS[order[slot]]
		return
	illustration.bouquet.append(index)
	illustration.queue_redraw()
	if illustration.bouquet.size() < STEMS:
		feedback.text = "Agora escolha %s." % FLOWERS[order[slot + 1]]
		return
	delivered += 1
	if delivered == BOUQUETS:
		_finish("Os dois buquês chegaram às floristas!")
	else:
		_new_order()
		feedback.text = "Primeiro buquê entregue! Veja o próximo pedido."

func _finish(message: String) -> void:
	finished = true
	feedback.text = message
	for button in buttons:
		button.disabled = true
	completed.emit()
