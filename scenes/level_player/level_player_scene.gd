extends Node2D

var narel_preload = preload("res://scenes/level_player/narel.tscn")
var alexion_preload = preload("res://scenes/level_player/alexion.tscn")
signal level_and_characters_ready

func _ready() -> void:
	import_map()
	$CanvasLayer/pause/VBoxContainer/btn_back.pressed.connect(btn_resume_pressed)
	$CanvasLayer/pause/VBoxContainer/btn_back_to_menu.pressed.connect(btn_back_to_menu_pressed)

func import_map():
	# verificar existencia del archivo
	if not FileAccess.file_exists(Global.selected_level_path):
		push_error("Archivo no encontrado: " + Global.selected_level_path)
		return

	# leer archivo
	var file = FileAccess.open(Global.selected_level_path, FileAccess.READ)
	if file == null:
		push_error("No se pudo abrir el archivo.")
		return

	var json_string = file.get_as_text()
	file.close()

	# parsear contenido del archivo
	var result = JSON.parse_string(json_string)
	if result == null:
		push_error("Error al parsear el archivo JSON.")
		return

	var map_data = result
	
	# limpiar capas
	for t_layer in $level.get_children():
		if t_layer is TileMap:
			t_layer.clear()
	
	# ubicar spawn point
	var spawn_point = Vector2(map_data["spawn_point"]["x"], map_data["spawn_point"]["y"])
	
	# dibujar contenido del proyecto en cada capa
	for layer_name in map_data.keys():
		# evita que lea el "spawn_point"
		if !layer_name.begins_with("layer"):
			continue
			
		var layer = $level.get_node_or_null(layer_name)
		if layer == null:
			push_warning("Capa no encontrada en la escena: %s" % layer_name)
			continue

		for tile_data in map_data[layer_name]:
			var pos = Vector2(tile_data["pos"][0], tile_data["pos"][1])
			var source_id = tile_data["source_id"]
			var atlas_coords = Vector2i(tile_data["atlas_coords"][0], tile_data["atlas_coords"][1])

			layer.set_cell(0, pos, source_id, atlas_coords)
	
	# spawnear personajes
	var alexion = alexion_preload.instantiate()
	alexion.position = spawn_point
	var narel = narel_preload.instantiate()
	narel.position = spawn_point
	
	$level.add_child(alexion)
	$level.add_child(narel)
	
	# emitir señal de mapa y personajes cargados
	level_and_characters_ready.emit()

func pause_menu(state: bool):
	$CanvasLayer/pause.visible = state
	get_tree().paused = state

func btn_resume_pressed():
	# cerrar menu de pausa
	pause_menu(false)

func btn_back_to_menu_pressed():
	# regresar al menu de inicio
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu/main_menu_scene.tscn")
