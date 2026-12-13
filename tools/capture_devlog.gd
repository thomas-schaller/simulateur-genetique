extends SceneTree
## Capture les écrans réels du prototype pour une entrée du journal.
## Exécution graphique ; le répertoire de sortie est fourni explicitement.

var output_dir: String
var main: Control
var parent_ids: Array[int] = []


func _init() -> void:
	call_deferred("_run")


func frames(count: int = 3) -> void:
	for index in range(count):
		await process_frame


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("Les captures du journal nécessitent une session graphique.")
		quit(1)
		return
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	for argument: String in arguments:
		if argument.begins_with("--output-dir="):
			output_dir = ProjectSettings.globalize_path(argument.trim_prefix("--output-dir="))
	if output_dir.is_empty():
		printerr("Indiquer --output-dir=chemin après --.")
		quit(1)
		return
	var names: Array[String] = ["01-parametres", "02-population-selection", "03-reproduction-fiche", "04-vieillissement", "05-nouvelle-simulation"]
	for name: String in names:
		if FileAccess.file_exists(output_dir.path_join(name + ".png")):
			printerr("Capture existante, choisir un nouveau dossier : " + name)
			quit(1)
			return
	if DirAccess.make_dir_recursive_absolute(output_dir) != OK:
		printerr("Impossible de créer le répertoire de captures.")
		quit(1)
		return
	root.gui_embed_subwindows = true
	root.size = Vector2i(1280, 720)
	var scene: PackedScene = load("res://presentation/main.tscn")
	main = scene.instantiate()
	root.add_child(main)
	await frames()
	main.fields.seed.text = "123"
	await capture(names[0])
	main.start_simulation()
	await frames()
	main.population_view.begin_population(main.controller.state, 321)
	main.toggle_pause()
	# Immobiliser aussi le suivi automatique du survol pendant les prises de vue.
	main.population_view.set_process(false)
	main.set_process(false)
	await frames()
	for index in range(main.population_view.visuals.size() - 1, -1, -1):
		var visual = main.population_view.visuals[index]
		if main.population_view.hit_test(visual.position) == visual.id:
			main._select_individual(visual.id)
			parent_ids.append(visual.id)
			if parent_ids.size() == 4:
				break
	if parent_ids.size() != 4:
		printerr("Impossible de sélectionner quatre parents visibles.")
		quit(1)
		return
	main.info_card.hide()
	await capture(names[1])
	main.advance_turn()
	if main.controller.state.turn != 1 or main.controller.state.order.size() != 125:
		printerr("État inattendu après le premier tour.")
		quit(1)
		return
	main._show_individual(parent_ids[0])
	await frames()
	var parent_position: Vector2 = main.population_view._by_id[parent_ids[0]].position
	var desired: Vector2 = main.population_view.global_position + parent_position + Vector2(20, 20)
	main.info_card.position = Vector2(clampf(desired.x, 8, main.size.x - main.info_card.size.x - 8), clampf(desired.y, 8, main.size.y - main.info_card.size.y - 8))
	await capture(names[2])
	main.info_card.hide()
	for index in range(3):
		main.advance_turn()
	if main.controller.state.turn != 4 or main.controller.state.order.size() != 100 or main.controller.state.last_deaths != 100:
		printerr("État inattendu après le vieillissement.")
		quit(1)
		return
	main.info_card.hide()
	await capture(names[3])
	main.request_new_simulation()
	await capture(names[4])
	print("Journal : 5 captures créées ; tours 0, 1 et 4 vérifiés ; graines 123 / 321.")
	main.queue_free()
	await frames()
	quit()


func capture(name: String) -> void:
	await frames()
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	if image.save_png(output_dir.path_join(name + ".png")) != OK:
		printerr("Échec de capture : " + name)
		quit(1)
	else:
		print("Capture : " + name + ".png")
