extends CanvasLayer

var project_saved_message = preload("res://scenes/level_editor/project_saved_message.tscn")

## Nombre de capas para verificar formato correcto
var layers = ["layer1_walls","layer2_items","layer3_overlays","layer4_floor","spawn_point"]

## Variables del editor de nivel
var tile_origen_id: int
var tile_atlas_coords: Vector2i

enum Layers { FLOOR, OVERLAYS, ITEMS, WALLS }
var selected_layer = Layers.FLOOR


## Manejo del menú de pausa

var current_project_saved_path : String

func _ready() -> void:
	$pause_btn.pressed.connect(pause_btn_pressed)
	$pause/VBoxContainer/btn_back.pressed.connect(btn_resume_pressed)
	$pause/VBoxContainer/btn_save.pressed.connect(btn_save_pressed)
	$pause/VBoxContainer/btn_save_as.pressed.connect(btn_save_as_pressed)
	$pause/VBoxContainer/btn_import.pressed.connect(btn_import_pressed)
	$pause/VBoxContainer/btn_back_to_menu.pressed.connect(btn_back_to_menu_pressed)

# short cuts
func _input(event: InputEvent) -> void:
	# menu de pausa
	if Input.is_action_just_pressed("ui_cancel"):
		if $pause.visible == false:
		# abrir menu de pausa
			pause_menu(true)
		else:
		# cerrar menu de pausa
			pause_menu(false)
	# guardar
	if Input.is_action_just_pressed("save_project"):
		btn_save_pressed()
	# guardar como
	if Input.is_action_just_pressed("save_project_as"):
		btn_save_as_pressed()

# manejo de menu de pausa
func pause_btn_pressed():
	# abrir menu de pausa
	pause_menu(true)
func btn_resume_pressed():
	# cerrar menu de pausa
	pause_menu(false)

func btn_save_pressed():
	# guardar tilemap abierto
	if current_project_saved_path == "":
		# si no se ha guardado ningún proyecto abrirá la ventana para elejir directorio
		$pause/fd_export.popup()
	else:
		# si ya se ha guardado algún proyecto solo se guardará usando la misma ruta
		save_project(current_project_saved_path)

func btn_save_as_pressed():
	# mostrar ventana para guardar archivo
	$pause/fd_export.popup()
func _on_fd_export_file_selected(path: String) -> void:
	save_project(path)

func btn_import_pressed():
	# mostrar ventana para escoger archivo
	$pause/fd_import.popup()
func _on_fd_import_file_selected(path: String) -> void:
	import_project(path)

func btn_back_to_menu_pressed():
	# regresar al menu de inicio
	get_tree().change_scene_to_file("res://scenes/main_menu/main_menu_scene.tscn")


func save_project(path: String) -> void:
	var level = self.get_parent().get_node("level")

	var layers = {
		"layer4_floor": level.get_node_or_null("layer4_floor"),
		"layer3_overlays": level.get_node_or_null("layer3_overlays"),
		"layer2_items": level.get_node_or_null("layer2_items"),
		"layer1_walls": level.get_node_or_null("layer1_walls")
	}

	var map_data = {}

	# Añadir coordenadas del punto de spawneo (una sola vez)
	var spawn_point = get_parent().find_child("spawn_point")
	if spawn_point:
		map_data["spawn_point"] = {
			"x": spawn_point.position.x,
			"y": spawn_point.position.y
		}
	
	for layer_name in layers.keys():
		var layer = layers[layer_name]
		if layer == null:
			push_error("Capa no encontrada: %s" % layer_name)
			continue

		var used_cells : Array = layer.get_used_cells(0)
		if used_cells.size() == 0:
			continue

		# definir coordenadas para caja delimitadora
		var min_x = INF
		var min_y = INF
		var max_x = -INF
		var max_y = -INF

		for cell in used_cells:
			min_x = min(min_x, cell.x)
			min_y = min(min_y, cell.y)
			max_x = max(max_x, cell.x)
			max_y = max(max_y, cell.y)

		var min_tile = Vector2(min_x, min_y)
		var max_tile = Vector2(max_x, max_y)
		var tile_list = []

		# bucle de escaneo del mapa
		for x in range(min_tile.x, max_tile.x + 1):
			for y in range(min_tile.y, max_tile.y + 1):
				var pos = Vector2(x, y)
				var source_id = layer.get_cell_source_id(0, pos)
				if source_id != -1:
					tile_list.append({
						"pos": [x, y],
						"source_id": source_id,
						"atlas_coords": [layer.get_cell_atlas_coords(0, pos).x,layer.get_cell_atlas_coords(0, pos).y]
					})

		map_data[layer_name] = tile_list

	# Convertir a JSON
	var json_string = JSON.stringify(map_data, "\t") # "\t" para formato legible

	# Correción de extensión
	if path.ends_with(".json"):
		pass
	else:
		path += ".json"
		
	# Actualizar ruta del proyecto guardado actual
	current_project_saved_path = path
		
	# Guardar a archivo
	var file = FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_string(json_string)
		file.close()
		print("Mapa guardado en: ", path)
		
		# Mostrar mensaje de confirmación
		project_save_message_show()
	else:
		push_error("No se pudo abrir el archivo para escritura.")

func import_project(path: String) -> void:
	# verificar existencia del archivo
	if not FileAccess.file_exists(path):
		push_error("Archivo no encontrado: " + path)
		return

	# leer archivo
	var file = FileAccess.open(path, FileAccess.READ)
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
	
	# revisar formato correcto del archivo
	if has_any_value(layers, map_data.keys()):
		pass
	else:
		push_error("Formato incorrecto")
		return
	
	# obtener nodo del nivel
	var level = self.get_parent().get_node("level")
	
	# limpiar capas
	for t_layer in level.get_children():
		if t_layer is TileMap:
			t_layer.clear()
	
	# ubicar spawn point
	var spawn_point = get_parent().find_child("spawn_point")
	spawn_point.position = Vector2(map_data["spawn_point"]["x"], map_data["spawn_point"]["y"])
	
	# dibujar contenido del proyecto en cada capa
	for layer_name in map_data.keys():
		# evita que lea el "spawn_point"
		if !layer_name.begins_with("layer"):
			continue
			
		var layer = level.get_node_or_null(layer_name)
		if layer == null:
			push_warning("Capa no encontrada en la escena: %s" % layer_name)
			continue

		for tile_data in map_data[layer_name]:
			var pos = Vector2(tile_data["pos"][0], tile_data["pos"][1])
			var source_id = tile_data["source_id"]
			var atlas_coords = Vector2i(tile_data["atlas_coords"][0], tile_data["atlas_coords"][1])

			layer.set_cell(0, pos, source_id, atlas_coords)

	current_project_saved_path = path
	$pause.visible = false


func project_save_message_show():
	var msg = project_saved_message.instantiate()
	msg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(msg)

func pause_menu(state: bool):
	$pause.visible = state

func has_any_value(array, values):
	for value in values:
		if value in array:
			return true
	return false
