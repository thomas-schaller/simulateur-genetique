class_name PopulationView
extends Control

signal individual_clicked(id: int)
signal individual_hovered(id: int)

const SPEED: float = 40.0

class VisualIndividual extends RefCounted:
	var id: int
	var position: Vector2
	var velocity: Vector2
	var dimension: float
	var shape: int
	var color: Color
	var polygon: PackedVector2Array

var paused: bool = false
var background: Color = Color("151922")
var visuals: Array[VisualIndividual] = []
var _by_id: Dictionary[int, VisualIndividual] = {}
var _selected: Dictionary[int, bool] = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _hovered: int = -1
var _mouse_inside: bool = false
var _previous_size: Vector2 = Vector2.ZERO
var _mesh: MultiMesh
var _mesh_node: MultiMeshInstance2D
var _instance_buffer: PackedFloat32Array = PackedFloat32Array()
var _written_instances: int = 0


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_rng.randomize()
	_mesh = MultiMesh.new()
	_mesh.transform_format = MultiMesh.TRANSFORM_2D
	_mesh.use_colors = true
	_mesh.use_custom_data = true
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	_mesh.mesh = quad
	_mesh_node = MultiMeshInstance2D.new()
	_mesh_node.multimesh = _mesh
	var shader_material := ShaderMaterial.new()
	shader_material.shader = preload("res://presentation/population.gdshader")
	_mesh_node.material = shader_material
	add_child(_mesh_node)
	mouse_entered.connect(func() -> void: _mouse_inside = true)
	mouse_exited.connect(func() -> void:
		_mouse_inside = false
		set_hover(-1))
	resized.connect(_resize_population)
	set_process(false)


func begin_population(state: SimulationState, visual_seed: int = 0) -> void:
	visuals.clear()
	_by_id.clear()
	_hovered = -1
	if visual_seed == 0:
		_rng.randomize()
	else:
		_rng.seed = visual_seed
	paused = false
	_previous_size = size
	sync_population(state)
	set_process(true)


func sync_population(state: SimulationState) -> void:
	var updated: Array[VisualIndividual] = []
	var current: Dictionary[int, VisualIndividual] = {}
	for id: int in state.order:
		var visual: VisualIndividual
		if _by_id.has(id):
			visual = _by_id[id]
		else:
			visual = _create_visual(state.individuals[id])
		updated.append(visual)
		current[id] = visual
	visuals = updated
	_by_id = current
	_selected = state.selected.duplicate()
	_mesh.instance_count = visuals.size() * 4
	_instance_buffer.resize(_mesh.instance_count * 16)
	_update_instances()
	update_hover()
	queue_redraw()


func sync_selection(selected: Dictionary[int, bool]) -> void:
	_selected = selected.duplicate()
	_update_instances()
	queue_redraw()


func set_background(value: Color) -> void:
	background = Color(value, 1.0)
	queue_redraw()


func set_paused(value: bool) -> void:
	paused = value
	update_hover()


func _create_visual(individual: GeneticIndividual) -> VisualIndividual:
	var result := VisualIndividual.new()
	var decoded: Dictionary = GenomeCodec.decode(individual.genome.code)
	result.id = individual.id
	result.dimension = decoded.dimension
	result.shape = decoded.shape
	result.color = Color.from_string("#" + individual.genome.code.substr(3), Color.WHITE)
	result.position = Vector2(_rng.randf() * size.x, _rng.randf() * size.y)
	result.velocity = Vector2.from_angle(_rng.randf() * TAU) * SPEED
	var half: float = result.dimension / 2.0
	match result.shape:
		1:
			result.polygon = PackedVector2Array([Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half)])
		2:
			var height: float = result.dimension * sqrt(3.0) / 2.0
			result.polygon = PackedVector2Array([Vector2(0, -height / 2), Vector2(half, height / 2), Vector2(-half, height / 2)])
		3:
			result.polygon = PackedVector2Array([Vector2(0, -half), Vector2(half, 0), Vector2(0, half), Vector2(-half, 0)])
	return result


func _process(delta: float) -> void:
	if not paused and size.x > 0 and size.y > 0:
		for visual: VisualIndividual in visuals:
			visual.position += visual.velocity * delta
			visual.position.x = fposmod(visual.position.x, size.x)
			visual.position.y = fposmod(visual.position.y, size.y)
		_update_instances()
	if _mouse_inside:
		update_hover()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), background)


func _update_instances() -> void:
	if _mesh == null or visuals.is_empty():
		return
	_written_instances = 0
	for visual: VisualIndividual in visuals:
		_write_instance(visual, visual.position)
		var half: float = visual.dimension / 2.0 + 4.0
		var dx: float = 0.0
		var dy: float = 0.0
		if visual.position.x < half:
			dx = size.x
		elif visual.position.x > size.x - half:
			dx = -size.x
		if visual.position.y < half:
			dy = size.y
		elif visual.position.y > size.y - half:
			dy = -size.y
		if dx != 0:
			_write_instance(visual, visual.position + Vector2(dx, 0))
		if dy != 0:
			_write_instance(visual, visual.position + Vector2(0, dy))
		if dx != 0 and dy != 0:
			_write_instance(visual, visual.position + Vector2(dx, dy))
	_mesh.buffer = _instance_buffer
	_mesh.visible_instance_count = _written_instances


func _write_instance(visual: VisualIndividual, at: Vector2) -> void:
	# Transform2D (8 flottants), couleur (4), puis données du shader (4).
	var offset: int = _written_instances * 16
	var scale_value: float = visual.dimension + 8.0
	_instance_buffer[offset] = scale_value
	_instance_buffer[offset + 1] = 0.0
	_instance_buffer[offset + 2] = 0.0
	_instance_buffer[offset + 3] = at.x
	_instance_buffer[offset + 4] = 0.0
	_instance_buffer[offset + 5] = scale_value
	_instance_buffer[offset + 6] = 0.0
	_instance_buffer[offset + 7] = at.y
	_instance_buffer[offset + 8] = visual.color.r
	_instance_buffer[offset + 9] = visual.color.g
	_instance_buffer[offset + 10] = visual.color.b
	_instance_buffer[offset + 11] = 1.0
	_instance_buffer[offset + 12] = float(visual.shape)
	_instance_buffer[offset + 13] = 1.0 if _selected.has(visual.id) else 0.0
	_instance_buffer[offset + 14] = visual.dimension
	_instance_buffer[offset + 15] = 0.0
	_written_instances += 1


func hit_test(point: Vector2) -> int:
	if not Rect2(Vector2.ZERO, size).has_point(point):
		return -1
	for index in range(visuals.size() - 1, -1, -1):
		var visual: VisualIndividual = visuals[index]
		var relative: Vector2 = point - visual.position
		# Distance périodique : les morceaux dessinés au bord opposé sont cliquables.
		if size.x > 0:
			relative.x -= round(relative.x / size.x) * size.x
		if size.y > 0:
			relative.y -= round(relative.y / size.y) * size.y
		var half: float = visual.dimension / 2.0
		if absf(relative.x) > half or absf(relative.y) > half:
			continue
		if visual.shape == 0:
			if relative.length_squared() <= half * half:
				return visual.id
		elif Geometry2D.is_point_in_polygon(relative, visual.polygon):
			return visual.id
	return -1


func update_hover() -> void:
	set_hover(hit_test(get_local_mouse_position()) if _mouse_inside else -1)


func set_hover(id: int) -> void:
	if id != _hovered:
		_hovered = id
		individual_hovered.emit(id)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var id: int = hit_test(event.position)
		if id >= 0:
			individual_clicked.emit(id)
		accept_event()


func _resize_population() -> void:
	if _previous_size.x > 0 and _previous_size.y > 0 and size.x > 0 and size.y > 0:
		for visual: VisualIndividual in visuals:
			visual.position *= size / _previous_size
	_previous_size = size
	_update_instances()
	queue_redraw()
