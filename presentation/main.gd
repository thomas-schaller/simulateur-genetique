extends Control

const INK: Color = Color("E6EDF5")
const MUTED: Color = Color("97ACBF")
const ACCENT: Color = Color("80E5C0")
const BACKGROUND: Color = Color("0C121C")

var controller: SimulationController
var population_view: PopulationView
var fields: Dictionary[String, LineEdit] = {}
var field_errors: Dictionary[String, Label] = {}
var form_screen: Control
var simulation_screen: Control
var title_label: Label
var subtitle_label: Label
var counters: Label
var help_label: Label
var settings_label: Label
var next_button: Button
var pause_button: Button
var form_background: ColorPickerButton
var live_background: ColorPickerButton
var info_card: PanelContainer
var info_text: Label
var info_swatch: ColorRect
var abandon_dialog: ConfirmationDialog
var _hovered_id: int = -1
var _was_paused: bool = false
var _seed: int = 0


func _ready() -> void:
	get_window().min_size = Vector2i(960, 640)
	_build_theme()
	var background := ColorRect.new()
	background.color = BACKGROUND
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 22)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	margin.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var heading := VBoxContainer.new()
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(heading)
	title_label = _label("Évolution génétique", 28)
	heading.add_child(title_label)
	subtitle_label = _label("Observer les formes. Choisir les parents. Explorer l'hérédité.", 14, MUTED)
	heading.add_child(subtitle_label)
	var badge := _label("PROTOTYPE · 01", 13, ACCENT)
	header.add_child(badge)
	_build_form(column)
	_build_simulation(column)
	_build_dialog()
	simulation_screen.hide()
	set_process(true)


func _build_theme() -> void:
	var ui_theme := Theme.new()
	ui_theme.default_font_size = 16
	ui_theme.set_color("font_color", "Label", INK)
	ui_theme.set_color("font_color", "Button", INK)
	ui_theme.set_color("font_color", "LineEdit", INK)
	ui_theme.set_color("font_placeholder_color", "LineEdit", MUTED)
	ui_theme.set_stylebox("panel", "PanelContainer", _box(Color("172230"), Color("2B3B4D"), 16, 20))
	ui_theme.set_stylebox("normal", "LineEdit", _box(Color("101925"), Color("35485C"), 8, 8))
	ui_theme.set_stylebox("focus", "LineEdit", _box(Color("101925"), ACCENT, 8, 8))
	ui_theme.set_stylebox("normal", "Button", _box(Color("233447"), Color("3D5268"), 8, 12))
	ui_theme.set_stylebox("hover", "Button", _box(Color("30485C"), ACCENT, 8, 12))
	ui_theme.set_stylebox("pressed", "Button", _box(Color("1E5147"), ACCENT, 8, 12))
	ui_theme.set_stylebox("disabled", "Button", _box(Color("182330"), Color("293746"), 8, 12))
	ui_theme.set_color("font_disabled_color", "Button", Color("64798D"))
	ui_theme.set_stylebox("panel", "AcceptDialog", _box(Color("172230"), Color("3D5268"), 12, 20))
	theme = ui_theme


func _box(fill: Color, border: Color, radius: int, padding: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(1)
	box.set_corner_radius_all(radius)
	for side in ["left", "right", "top", "bottom"]:
		box.set("content_margin_" + side, padding)
	return box


func _label(text: String, font_size: int = 16, color: Color = INK) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _note(text: String) -> Label:
	var label := _label(text, 14, MUTED)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 42
	button.pressed.connect(action)
	return button


func _build_form(parent: Control) -> void:
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(scroll)
	form_screen = scroll
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 540
	center.add_child(panel)
	var form := VBoxContainer.new()
	form.add_theme_constant_override("separation", 6)
	panel.add_child(form)
	form.add_child(_label("Une population, des possibles", 23))
	form.add_child(_note("Les caractères sont tirés au hasard. Les tours avancent uniquement à votre demande."))
	_add_field(form, "initial", "Individus au départ · 2 à 1 000", "100")
	_add_field(form, "births", "Descendants par tour · 2 à 1 000", "25")
	_add_field(form, "life", "Durée de vie · 1 à 20 tours", "4")
	_add_field(form, "mutation", "Mutation · 0 à 100 %", "10")
	_add_field(form, "seed", "Graine facultative · vide pour un départ aléatoire", "")
	fields.seed.placeholder_text = "Entier signé (18 chiffres maximum)"
	var color_row := HBoxContainer.new()
	form.add_child(color_row)
	var color_title := _label("Couleur du fond", 14, MUTED)
	color_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	color_row.add_child(color_title)
	form_background = ColorPickerButton.new()
	form_background.color = Color("151922")
	form_background.edit_alpha = false
	form_background.custom_minimum_size = Vector2(90, 34)
	color_row.add_child(form_background)
	var start := _button("Démarrer la simulation  →", start_simulation)
	start.add_theme_color_override("font_color", ACCENT)
	form.add_child(start)


func _add_field(form: VBoxContainer, key: String, caption: String, initial: String) -> void:
	form.add_child(_label(caption, 14, MUTED))
	var field := LineEdit.new()
	field.text = initial
	field.custom_minimum_size.y = 36
	field.max_length = 20
	form.add_child(field)
	fields[key] = field
	var error := _label("", 13, Color("FFAA9C"))
	error.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	error.hide()
	form.add_child(error)
	field_errors[key] = error


func _build_simulation(parent: Control) -> void:
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 18)
	parent.add_child(row)
	simulation_screen = row
	population_view = PopulationView.new()
	population_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	population_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	population_view.custom_minimum_size = Vector2(240, 240)
	row.add_child(population_view)
	population_view.individual_clicked.connect(_select_individual)
	population_view.individual_hovered.connect(_show_individual)
	var side_column := VBoxContainer.new()
	side_column.custom_minimum_size.x = 300
	side_column.add_theme_constant_override("separation", 12)
	row.add_child(side_column)
	side_column.add_child(_label("VOTRE POPULATION", 13, ACCENT))
	counters = _label("", 21)
	counters.add_theme_constant_override("line_spacing", 8)
	side_column.add_child(counters)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	side_column.add_child(scroll)
	var sidebar := VBoxContainer.new()
	sidebar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sidebar.add_theme_constant_override("separation", 12)
	scroll.add_child(sidebar)
	settings_label = _note("")
	sidebar.add_child(settings_label)
	next_button = _button("Tour suivant  →", advance_turn)
	next_button.add_theme_color_override("font_color", ACCENT)
	sidebar.add_child(next_button)
	help_label = _note("Cliquez sur au moins deux individus pour sélectionner les parents.")
	sidebar.add_child(help_label)
	pause_button = _button("Pause", toggle_pause)
	sidebar.add_child(pause_button)
	var color_row := HBoxContainer.new()
	sidebar.add_child(color_row)
	var color_title := _label("Fond", 14, MUTED)
	color_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	color_row.add_child(color_title)
	live_background = ColorPickerButton.new()
	live_background.edit_alpha = false
	live_background.custom_minimum_size = Vector2(90, 34)
	live_background.color_changed.connect(func(color: Color) -> void:
		population_view.set_background(color)
		form_background.color = color)
	color_row.add_child(live_background)
	sidebar.add_child(_button("Nouvelle simulation…", request_new_simulation))
	sidebar.add_child(_note("Un clic sélectionne, un second retire. Survolez un individu pour lire ses caractères."))
	info_card = PanelContainer.new()
	info_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_card.custom_minimum_size.x = 270
	add_child(info_card)
	var info := VBoxContainer.new()
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_card.add_child(info)
	info.add_child(_label("INDIVIDU SURVOLÉ", 13, ACCENT))
	info_text = _label("", 14)
	info_text.add_theme_constant_override("line_spacing", 6)
	info.add_child(info_text)
	info_swatch = ColorRect.new()
	info_swatch.custom_minimum_size.y = 24
	info_swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_child(info_swatch)
	info_card.hide()


func _build_dialog() -> void:
	abandon_dialog = ConfirmationDialog.new()
	abandon_dialog.title = "Abandonner la simulation ?"
	abandon_dialog.dialog_text = "La simulation en cours sera perdue.\nVous pourrez ajuster ses paramètres avant de recommencer."
	abandon_dialog.ok_button_text = "Nouvelle simulation"
	abandon_dialog.cancel_button_text = "Annuler"
	abandon_dialog.confirmed.connect(_confirm_new_simulation)
	abandon_dialog.canceled.connect(_cancel_new_simulation)
	add_child(abandon_dialog)


func _field_error(key: String, message: String) -> void:
	field_errors[key].text = message
	field_errors[key].show()


func start_simulation() -> void:
	for error: Label in field_errors.values():
		error.hide()
	var valid: bool = true
	var ranges: Dictionary = {"initial": Vector2i(2, 1000), "births": Vector2i(2, 1000), "life": Vector2i(1, 20), "mutation": Vector2i(0, 100)}
	for key: String in ranges:
		var text: String = fields[key].text.strip_edges()
		var bounds: Vector2i = ranges[key]
		if not text.is_valid_int() or text.to_int() < bounds.x or text.to_int() > bounds.y:
			_field_error(key, "Saisissez un entier entre %d et %d." % [bounds.x, bounds.y])
			valid = false
	var seed_text: String = fields.seed.text.strip_edges()
	if not seed_text.is_empty() and (not seed_text.is_valid_int() or seed_text.trim_prefix("-").trim_prefix("+").length() > 18):
		_field_error("seed", "Saisissez un entier de 18 chiffres maximum, ou laissez vide.")
		valid = false
	if not valid:
		return
	var config := SimulationConfig.new()
	config.initial_count = fields.initial.text.to_int()
	config.births_per_turn = fields.births.text.to_int()
	config.lifespan = fields.life.text.to_int()
	config.mutation_rate = fields.mutation.text.to_float() / 100.0
	if seed_text.is_empty():
		var automatic := RandomNumberGenerator.new()
		automatic.randomize()
		_seed = automatic.seed
	else:
		_seed = seed_text.to_int()
	controller = SimulationController.new()
	var error: String = controller.initialize(config, SeededRandomSource.new(_seed))
	if not error.is_empty():
		_field_error("initial", error)
		return
	form_screen.hide()
	simulation_screen.show()
	population_view.set_background(form_background.color)
	live_background.color = form_background.color
	population_view.begin_population(controller.state)
	pause_button.text = "Pause"
	subtitle_label.text = "Sélectionnez un groupe de parents, puis faites avancer un tour."
	settings_label.text = "Vie : %d tours · Mutation : %d %%\nGraine : %d" % [config.lifespan, roundi(config.mutation_rate * 100), _seed]
	_refresh()


func _select_individual(id: int) -> void:
	controller.toggle_selection(id)
	population_view.sync_selection(controller.state.selected)
	_refresh()


func advance_turn() -> void:
	if controller == null:
		return
	var result: TurnResult = controller.advance_turn()
	if not result.succeeded():
		help_label.text = result.error
		return
	population_view.sync_population(controller.state)
	_refresh()
	_show_individual(_hovered_id)


func _refresh() -> void:
	var state: SimulationState = controller.state
	counters.text = "Tour %d\n%d individus vivants\n%d parents sélectionnés\n\n+%d naissances   −%d décès" % [state.turn, state.order.size(), state.selected.size(), state.last_births, state.last_deaths]
	next_button.disabled = not controller.can_advance()
	help_label.text = "Sélectionnez au moins deux parents pour avancer." if next_button.disabled else "Chaque descendant aura deux parents tirés au hasard dans votre sélection."


func toggle_pause() -> void:
	population_view.set_paused(not population_view.paused)
	pause_button.text = "Reprendre" if population_view.paused else "Pause"


func _show_individual(id: int) -> void:
	_hovered_id = id
	if controller == null or not controller.state.individuals.has(id):
		info_card.hide()
		return
	var individual: GeneticIndividual = controller.state.individuals[id]
	var values: Dictionary = GenomeCodec.decode(individual.genome.code)
	info_text.text = "Individu #%d\nTaille : %.2f (code %s)\nForme : %s\nCouleur : #%s\nÂge : %d tour(s)\nGénome : %s" % [id, values.dimension, individual.genome.code.substr(0, 2), GenomeCodec.SHAPE_NAMES[values.shape], individual.genome.code.substr(3), individual.age, individual.genome.code]
	info_swatch.color = Color.from_string("#" + individual.genome.code.substr(3), Color.WHITE)
	info_card.show()
	_position_info_card()


func _process(_delta: float) -> void:
	if info_card != null and info_card.visible:
		_position_info_card()


func _position_info_card() -> void:
	var desired: Vector2 = get_local_mouse_position() + Vector2(20, 20)
	info_card.position = Vector2(clampf(desired.x, 8, maxf(8, size.x - info_card.size.x - 8)), clampf(desired.y, 8, maxf(8, size.y - info_card.size.y - 8)))


func request_new_simulation() -> void:
	_was_paused = population_view.paused
	population_view.set_paused(true)
	abandon_dialog.popup_centered()


func _cancel_new_simulation() -> void:
	population_view.set_paused(_was_paused)


func _confirm_new_simulation() -> void:
	population_view.set_process(false)
	simulation_screen.hide()
	form_screen.show()
	info_card.hide()
	_hovered_id = -1
	controller = null
	subtitle_label.text = "Ajustez les paramètres et explorez une nouvelle population."
