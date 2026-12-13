extends SceneTree

var checks: int = 0
var failures: int = 0


func _init() -> void:
	call_deferred("_run")


func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("ÉCHEC UI : " + message)


func frames(count: int = 3) -> void:
	for index in range(count):
		await process_frame


func capture(name: String) -> void:
	if "--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var error: Error = root.get_texture().get_image().save_png("/tmp/genetic-" + name + ".png")
		check(error == OK, "Capture " + name)


func _run() -> void:
	var scene: PackedScene = load("res://presentation/main.tscn")
	var main: Control = scene.instantiate()
	root.add_child(main)
	await frames()
	check(main.form_screen.visible and not main.simulation_screen.visible, "Formulaire initial")
	check(main.fields.initial.text == "100" and main.fields.births.text == "25" and main.fields.life.text == "4" and main.fields.mutation.text == "10", "Valeurs par défaut")
	await capture("form")
	main.fields.initial.text = "1"
	main.start_simulation()
	check(main.controller == null and main.field_errors.initial.visible, "Valeur invalide refusée")
	main.fields.initial.text = "2.5"
	main.start_simulation()
	check(main.controller == null, "Valeur décimale refusée")
	main.fields.initial.text = "100"
	main.fields.seed.text = "123"
	main.start_simulation()
	await frames()
	check(main.simulation_screen.visible and not main.form_screen.visible, "Simulation affichée")
	check(main.controller.state.order.size() == 100 and not main.population_view.paused, "Départ en mouvement")
	check(main.next_button.disabled, "Tour bloqué sans sélection")
	main._select_individual(0)
	main._select_individual(1)
	check(not main.next_button.disabled, "Deux parents autorisent le tour")
	main._select_individual(1)
	check(main.next_button.disabled, "Second clic retire la sélection")
	main._select_individual(1)
	main.toggle_pause()
	check(main.population_view.paused and main.pause_button.text == "Reprendre", "Pause")
	main._show_individual(0)
	check(main.info_card.visible and "Génome" in main.info_text.text and "Âge : 0" in main.info_text.text, "Fiche complète")
	var positions: Dictionary[int, Vector2] = {}
	for visual in main.population_view.visuals:
		positions[visual.id] = visual.position
	main.advance_turn()
	await frames()
	check(main.controller.state.turn == 1 and main.controller.state.order.size() == 125, "Tour et bilan")
	check(main.population_view.paused and main.population_view.visuals[0].position == positions[0], "Tour ne relance pas le déplacement")
	check(main.controller.state.individuals[100].age == 0 and not main.controller.state.selected.has(100), "Naissance sans sélection")
	check(main.controller.state.selected.size() == 2, "Sélection des survivants conservée")
	main.live_background.color_changed.emit(Color("304050"))
	check(main.population_view.background == Color("304050") and main.form_background.color == Color("304050"), "Fond modifiable en pause")
	main._show_individual(0)
	check("Âge : 1" in main.info_text.text, "Fiche actualisée après le tour")
	await capture("simulation")
	main.request_new_simulation()
	main.abandon_dialog.hide()
	main._cancel_new_simulation()
	check(main.controller.state.turn == 1 and main.controller.state.selected.size() == 2 and main.population_view.paused, "Annulation conserve pause, tour et sélection")
	main.request_new_simulation()
	main.abandon_dialog.hide()
	main._confirm_new_simulation()
	check(main.form_screen.visible and main.fields.initial.text == "100" and main.fields.seed.text == "123", "Formulaire prérempli")
	main.start_simulation()
	await frames()
	check(main.controller.state.turn == 0 and main.controller.state.last_births == 0 and main.controller.state.selected.is_empty() and not main.population_view.paused, "Nouvelle simulation réinitialisée")
	check(main.form_background.color == Color("304050"), "Fond courant repris")
	if DisplayServer.get_name() != "headless":
		var measured_start: int = Time.get_ticks_usec()
		await frames(30)
		print("Rendu par défaut : 100 individus, %.1f ms/image sur 30 images." % [(Time.get_ticks_usec() - measured_start) / 30000.0])
	if "--benchmark" in OS.get_cmdline_user_args():
		await _benchmark(main)
	# Vérifier la disposition au minimum autorisé.
	root.size = Vector2i(960, 640)
	await frames()
	await capture("minimum")
	await _test_gpu_shapes(main)
	main.queue_free()
	await frames()
	print("Interface : %d vérifications, %d échec(s)." % [checks, failures])
	quit(0 if failures == 0 else 1)


func _test_gpu_shapes(main: Control) -> void:
	if DisplayServer.get_name() == "headless":
		return
	main.hide()
	main.population_view.set_paused(true)
	var view := PopulationView.new()
	view.position = Vector2(20, 20)
	view.size = Vector2(600, 400)
	root.add_child(view)
	await frames()
	var config := SimulationConfig.new()
	config.initial_count = 2
	var simulation := SimulationController.new()
	simulation.initialize(config, SeededRandomSource.new(7))
	simulation.state.individuals[0].genome = GeneticGenome.new("FF1FF0000")
	simulation.state.individuals[1].genome = GeneticGenome.new("FF200FF00")
	view.begin_population(simulation.state, 123)
	view.set_paused(true)
	view.visuals[0].position = Vector2(200, 200)
	view.visuals[1].position = Vector2(200, 200)
	view._update_instances()
	await frames()
	await RenderingServer.frame_post_draw
	var pixels: Image = root.get_texture().get_image()
	if "--capture" in OS.get_cmdline_user_args():
		pixels.save_png("/tmp/genetic-shape-check.png")
	var to_pixels: Transform2D = root.get_stretch_transform() * view.get_global_transform_with_canvas()
	var triangle_point := Vector2i(to_pixels * Vector2(200, 160))
	var square_point := Vector2i(to_pixels * Vector2(150, 150))
	var triangle_color: Color = pixels.get_pixelv(triangle_point)
	var square_color: Color = pixels.get_pixelv(square_point)
	check(triangle_color.g > 0.9 and triangle_color.r < 0.1, "Triangle GPU pointe vers le haut et passe au-dessus du carré")
	check(view.hit_test(Vector2(200, 160)) == 1, "Clic correspond au triangle visible")
	check(square_color.r > 0.9 and square_color.g < 0.1, "Carré visible hors du triangle")
	check(view.hit_test(Vector2(150, 150)) == 0, "Clic hors triangle vise le carré")
	view.queue_free()
	await frames()
	main.show()


func _benchmark(main: Control) -> void:
	var config := SimulationConfig.new()
	config.initial_count = 1000
	config.births_per_turn = 1000
	config.lifespan = 20
	main.controller.initialize(config, SeededRandomSource.new(123))
	for turn in range(20):
		if not main.controller.can_advance():
			main.controller.toggle_selection(main.controller.state.order[0])
			main.controller.toggle_selection(main.controller.state.order[1])
		check(main.controller.advance_turn().succeeded(), "Tour du benchmark")
	check(main.controller.state.order.size() == 20000, "20 000 vivants avant la mesure de rendu")
	main.population_view.begin_population(main.controller.state, 123)
	main._refresh()
	await frames(5)
	var started: int = Time.get_ticks_usec()
	await frames(30)
	var elapsed_ms: float = (Time.get_ticks_usec() - started) / 1000.0
	print("Rendu %s : %d individus, moyenne %.1f ms/image sur 30 images." % [DisplayServer.get_name(), main.controller.state.order.size(), elapsed_ms / 30.0])
