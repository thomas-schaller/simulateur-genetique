extends SceneTree

var checks: int = 0
var failures: Array[String] = []

class ControlledSource extends GeneticRandomSource:
	var values: Array[int] = []
	var cursor: int = 0
	var chance: float = 0.0

	func _init(sequence: Array[int], probability_value: float = 0.0) -> void:
		values = sequence
		chance = probability_value

	func integer(from: int, to: int) -> int:
		var value: int = values[cursor % values.size()]
		cursor += 1
		assert(value >= from and value <= to)
		return value

	func probability() -> float:
		return chance

	func snapshot() -> int:
		return cursor

	func restore(value: int) -> void:
		cursor = value


func _init() -> void:
	call_deferred("_run")


func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)
		printerr("ÉCHEC : " + message)


func _run() -> void:
	_test_codec()
	_test_crossovers()
	_test_mutations()
	_test_parent_draws()
	_test_config()
	_test_lifecycle()
	_test_reproducibility_and_rollback()
	_test_max_population()
	await _test_view()
	print("%d vérifications, %d échec(s)." % [checks, failures.size()])
	quit(0 if failures.is_empty() else 1)


func _test_codec() -> void:
	for size_value in range(256):
		for shape in range(4):
			var code: String = GenomeCodec.encode(size_value, shape, 15)
			var decoded: Dictionary = GenomeCodec.decode(code)
			check(GenomeCodec.is_valid(code), "Encodage valide")
			check(decoded.size_value == size_value and decoded.shape == shape and decoded.rgb == 15, "Aller-retour des caractères")
			check(code.substr(3) == "00000F", "Zéros initiaux RGB conservés")
	for code in ["", "00000000", "0000000000", "00F000000", "001GGGGGG", "00-000000"]:
		check(not GenomeCodec.is_valid(code), "Rejet génome invalide : " + code)
	check(GenomeCodec.decode("000000000").dimension == 20.0, "Taille minimale visible")
	check(GenomeCodec.decode("FF3FFFFFF").dimension == 120.0, "Taille maximale")
	check(GeneticGenome.new("3c118837e").code == "3C118837E", "Normalisation majuscules")
	check(GenomeCodec.encode(-1, 0, 0).is_empty(), "Rejet taille hors plage")
	check(GenomeCodec.encode(0, 4, 0).is_empty(), "Rejet forme hors plage")


func _test_crossovers() -> void:
	var a := GeneticGenome.new("3C118837E")
	var b := GeneticGenome.new("502E07040")
	for cut in range(1, 9):
		var child := GeneticOperators.cross_at(a, b, cut)
		check(child.code == a.code.substr(0, cut) + b.code.substr(cut), "Coupe exacte %d" % cut)
		check(GenomeCodec.is_valid(child.code), "Validité après coupe")
		check(child != a and child != b, "Génome descendant indépendant")
	check(GeneticOperators.cross_at(a, b, 5).code == "3C1187040", "Exemple documenté")
	check(GeneticOperators.cross_at(a, b, 0) == null, "Coupe 0 refusée")
	check(GeneticOperators.cross_at(a, b, 9) == null, "Coupe 9 refusée")
	check(a.code == "3C118837E" and b.code == "502E07040", "Parents inchangés")


func _test_mutations() -> void:
	for count in [4, 256]:
		for current in range(count):
			var reached: Dictionary[int, bool] = {}
			for draw in range(count - 1):
				var value: int = GeneticOperators.different_value(current, count, ControlledSource.new([draw]))
				reached[value] = true
				check(value != current and value >= 0 and value < count, "Mutation exclut la valeur actuelle")
			check(reached.size() == count - 1, "Toutes les autres valeurs sont équiprobables")
	var original := GeneticGenome.new("3C118837E")
	for character in range(3):
		var mutated := GeneticOperators.mutate(original, 1.0, ControlledSource.new([character, 0]))
		var before: Dictionary = GenomeCodec.decode(original.code)
		var after: Dictionary = GenomeCodec.decode(mutated.code)
		var keys: Array[String] = ["size_value", "shape", "rgb"]
		for index in range(3):
			check((before[keys[index]] != after[keys[index]]) == (index == character), "Un seul caractère change")
	check(GeneticOperators.mutate(original, 0.0, ControlledSource.new([0])).code == original.code, "Taux nul")
	check(GeneticOperators.mutate(original, 0.1, ControlledSource.new([0], 0.1)).code == original.code, "Seuil exclusif")
	check(GeneticOperators.mutate(original, 0.1, ControlledSource.new([0, 0], 0.099)).code != original.code, "Sous le seuil")
	check(GeneticOperators.mutate(original, NAN, ControlledSource.new([0])) == null, "Taux non fini refusé")
	check(original.code == "3C118837E", "Mutation ne change pas la source")
	for current in [0, 1, 0xFFFFFE, 0xFFFFFF]:
		var value: int = GeneticOperators.different_value(current, 0x1000000, ControlledSource.new([0]))
		check(value != current and value >= 0 and value <= 0xFFFFFF, "Couleurs extrêmes")


func _test_parent_draws() -> void:
	for count in range(2, 10):
		var pairs: Dictionary[Vector2i, bool] = {}
		for first in range(count):
			for second in range(count - 1):
				var pair: Vector2i = GeneticOperators.parent_indices(count, ControlledSource.new([first, second]))
				check(pair.x != pair.y and pair.x < count and pair.y < count, "Deux parents distincts")
				pairs[pair] = true
		check(pairs.size() == count * (count - 1), "Tous les couples ordonnés accessibles une fois")


func _test_config() -> void:
	var config := SimulationConfig.new()
	check(config.validation_error().is_empty(), "Configuration par défaut")
	for value in [2, 1000]:
		config.initial_count = value
		config.births_per_turn = value
		check(config.validation_error().is_empty(), "Effectifs aux bornes")
	config.initial_count = 1
	check(not config.validation_error().is_empty(), "Effectif minimum")
	config.initial_count = 1001
	check(not config.validation_error().is_empty(), "Effectif maximum")
	config.initial_count = 100
	for value in [1, 20]:
		config.lifespan = value
		check(config.validation_error().is_empty(), "Durée de vie aux bornes")
	for value in [0, 21]:
		config.lifespan = value
		check(not config.validation_error().is_empty(), "Durée hors plage")
	config.lifespan = 4
	for value in [-0.01, 1.01, NAN, INF]:
		config.mutation_rate = value
		check(not config.validation_error().is_empty(), "Taux invalide")


func _new_simulation(config: SimulationConfig = null, seed_value: int = 123) -> SimulationController:
	var controller := SimulationController.new()
	check(controller.initialize(config if config != null else SimulationConfig.new(), SeededRandomSource.new(seed_value)).is_empty(), "Initialisation simulation")
	return controller


func _select_everyone(controller: SimulationController) -> void:
	for id: int in controller.state.order:
		if not controller.state.selected.has(id):
			controller.toggle_selection(id)


func _test_lifecycle() -> void:
	var config := SimulationConfig.new()
	var controller := _new_simulation(config)
	config.births_per_turn = 999
	check(controller.state.order.size() == 100, "100 individus initiaux")
	var original: SimulationState = controller.state
	check(not controller.advance_turn().succeeded(), "Tour sans parents refusé")
	check(controller.state == original and controller.state.turn == 0, "Refus sans changement")
	controller.toggle_selection(0)
	check(not controller.advance_turn().succeeded(), "Un seul parent refusé")
	controller.toggle_selection(1)
	var old_parent: GeneticIndividual = controller.state.individuals[0]
	var old_code: String = old_parent.genome.code
	for turn in range(1, 7):
		_select_everyone(controller)
		var result := controller.advance_turn()
		check(result.succeeded(), "Tour valide")
		var expected: int = (100 if turn < 4 else 0) + 25 * mini(turn, 4)
		check(controller.state.order.size() == expected, "Effectif par cohortes au tour %d" % turn)
		check(controller.state.turn == turn and controller.state.last_births == 25, "Compteurs du tour")
		for id: int in result.born:
			var baby: GeneticIndividual = controller.state.individuals[id]
			check(baby.age == 0 and baby.birth_turn == turn, "Naissance âge zéro")
			check(baby.parent_a != baby.parent_b, "Parents distincts")
			check(not controller.state.selected.has(id), "Nouveau-nés non sélectionnés")
		for id: int in result.died:
			check(not controller.state.individuals.has(id) and not controller.state.selected.has(id), "Morts retirés")
	check(old_parent.age == 0 and old_parent.genome.code == old_code, "Instantané précédent et génome préservés")
	var short := SimulationConfig.new()
	short.initial_count = 2
	short.births_per_turn = 2
	short.lifespan = 1
	var last := _new_simulation(short)
	_select_everyone(last)
	var result := last.advance_turn()
	check(result.died == [0, 1] and result.born.size() == 2, "Dernière reproduction avant mort à un tour")
	check(last.state.selected.is_empty() and not last.can_advance(), "Sélection vide après décès des parents")
	_select_everyone(last)
	check(last.advance_turn().succeeded(), "Descendants reproductibles au tour suivant")


func _test_reproducibility_and_rollback() -> void:
	var a := _new_simulation()
	var b := _new_simulation()
	for turn in range(6):
		_select_everyone(a)
		for index in range(b.state.order.size() - 1, -1, -1):
			var id: int = b.state.order[index]
			if not b.state.selected.has(id):
				b.toggle_selection(id)
		check(a.advance_turn().succeeded() and b.advance_turn().succeeded(), "Tours rejoués")
		for id: int in a.state.order:
			check(a.state.individuals[id].genome.code == b.state.individuals[id].genome.code, "Rejeu indépendant de l'ordre des clics")
	var config := SimulationConfig.new()
	config.initial_count = 2
	var controller := _new_simulation(config)
	var baseline := _new_simulation(config)
	_select_everyone(controller)
	_select_everyone(baseline)
	var saved: SimulationState = controller.state
	var code: String = saved.individuals[0].genome.code
	saved.individuals[0].genome._code = "INVALID"
	check(not controller.advance_turn().succeeded(), "Tour invalide annulé")
	check(controller.state == saved and controller.state.turn == 0 and saved.individuals[0].age == 0, "Annulation atomique")
	saved.individuals[0].genome._code = code
	controller.advance_turn()
	baseline.advance_turn()
	for id: int in controller.state.order:
		check(controller.state.individuals[id].genome.code == baseline.state.individuals[id].genome.code, "Aléatoire et identifiants restaurés")


func _test_max_population() -> void:
	var config := SimulationConfig.new()
	config.initial_count = 1000
	config.births_per_turn = 1000
	config.lifespan = 20
	var controller := _new_simulation(config)
	var started: int = Time.get_ticks_usec()
	var max_turn_ms: float = 0.0
	for turn in range(1, 23):
		# Deux parents suffisent ; leurs remplaçants sont choisis parmi les vivants.
		if not controller.can_advance():
			controller.toggle_selection(controller.state.order[0])
			controller.toggle_selection(controller.state.order[1])
		var before: int = Time.get_ticks_usec()
		check(controller.advance_turn().succeeded(), "Tour à charge maximale")
		max_turn_ms = maxf(max_turn_ms, (Time.get_ticks_usec() - before) / 1000.0)
		check(controller.state.order.size() == (1000 if turn < 20 else 0) + 1000 * mini(turn, 20), "Effectif maximal sans plafond à 1 000")
	print("Charge : 20 000 vivants ; 22 tours en %.1f ms ; tour maximal %.1f ms." % [(Time.get_ticks_usec() - started) / 1000.0, max_turn_ms])


func _test_view() -> void:
	var view := PopulationView.new()
	view.size = Vector2(600, 400)
	root.add_child(view)
	await process_frame
	var config := SimulationConfig.new()
	config.initial_count = 2
	var controller := _new_simulation(config)
	controller.state.individuals[0].genome = GeneticGenome.new("FF1FF0000")
	controller.state.individuals[1].genome = GeneticGenome.new("FF100FF00")
	view.begin_population(controller.state, 123)
	view.set_paused(true)
	view.visuals[0].position = Vector2(200, 200)
	view.visuals[1].position = Vector2(200, 200)
	check(view.hit_test(Vector2(200, 200)) == 1, "Clic sur le dernier dessiné")
	view.visuals[1].position = Vector2(2, 2)
	check(view.hit_test(Vector2(599, 399)) == 1, "Clic sur portion opposée au coin")
	var position: Vector2 = view.visuals[1].position
	view._process(1.0)
	check(view.visuals[1].position == position, "Pause immobilise")
	view.set_paused(false)
	view._process(1.0)
	check(view.visuals[1].position != position and is_equal_approx(view.visuals[1].velocity.length(), 40.0), "Reprise à vitesse fixe")
	view.set_paused(true)
	_select_everyone(controller)
	controller.advance_turn()
	view.sync_population(controller.state)
	var baby_position: Vector2 = view.visuals[-1].position
	view._process(1.0)
	check(view.visuals[-1].position == baby_position, "Naissance immobile pendant pause")
	var codes: Array[String] = []
	for id: int in controller.state.order:
		codes.append(controller.state.individuals[id].genome.code)
	view.set_background(Color.WHITE)
	for index in range(codes.size()):
		check(controller.state.individuals[controller.state.order[index]].genome.code == codes[index], "Fond indépendant du génome")
	view.queue_free()
	await process_frame
