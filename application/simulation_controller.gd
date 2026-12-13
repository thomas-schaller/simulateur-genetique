class_name SimulationController
extends RefCounted

var state: SimulationState = SimulationState.new()
var _config: SimulationConfig
var _rng: GeneticRandomSource
var _next_id: int = 0
var _busy: bool = false


func initialize(config: SimulationConfig, rng: GeneticRandomSource) -> String:
	var error: String = config.validation_error()
	if not error.is_empty():
		return error
	var next_state := SimulationState.new()
	for id in range(config.initial_count):
		next_state.individuals[id] = GeneticIndividual.new(id, GeneticOperators.random_genome(rng))
		next_state.order.append(id)
	_config = config.copy()
	_rng = rng
	_next_id = config.initial_count
	state = next_state
	return ""


func toggle_selection(id: int) -> void:
	if _busy or not state.individuals.has(id):
		return
	if state.selected.has(id):
		state.selected.erase(id)
	else:
		state.selected[id] = true


func can_advance() -> bool:
	return _config != null and not _busy and _parent_ids().size() >= 2


func _parent_ids() -> Array[int]:
	var ids: Array[int] = []
	for id: int in state.selected:
		if state.individuals.has(id):
			ids.append(id)
	ids.sort()
	return ids


func advance_turn() -> TurnResult:
	var result := TurnResult.new()
	if not can_advance():
		result.error = "Sélectionnez au moins deux parents vivants pour avancer."
		return result
	_busy = true
	var saved_rng: int = _rng.snapshot()
	var next := SimulationState.new()
	next.turn = state.turn + 1
	var ids: Array[int] = _parent_ids()
	var babies: Array[GeneticIndividual] = []
	for index in range(_config.births_per_turn):
		var pair: Vector2i = GeneticOperators.parent_indices(ids.size(), _rng)
		var a: GeneticIndividual = state.individuals[ids[pair.x]]
		var b: GeneticIndividual = state.individuals[ids[pair.y]]
		var genome := GeneticOperators.cross_at(a.genome, b.genome, _rng.integer(1, 8))
		genome = GeneticOperators.mutate(genome, _config.mutation_rate, _rng)
		if genome == null or not GenomeCodec.is_valid(genome.code):
			_rng.restore(saved_rng)
			_busy = false
			result.error = "Le tour a été annulé : génome invalide."
			return result
		var child := GeneticIndividual.new(_next_id + index, genome)
		child.birth_turn = next.turn
		child.parent_a = a.id
		child.parent_b = b.id
		child.generation = 1 + maxi(a.generation, b.generation)
		babies.append(child)
	for id: int in state.order:
		var parent: GeneticIndividual = state.individuals[id]
		if parent.age + 1 >= _config.lifespan:
			result.died.append(id)
			continue
		next.individuals[id] = parent.aged_copy()
		next.order.append(id)
		if state.selected.has(id):
			next.selected[id] = true
	for child: GeneticIndividual in babies:
		next.individuals[child.id] = child
		next.order.append(child.id)
		result.born.append(child.id)
	next.last_births = result.born.size()
	next.last_deaths = result.died.size()
	_next_id += babies.size()
	state = next
	_busy = false
	return result
