extends Node2D

var layers = ["layer1_walls","layer2_items","layer3_overlays","layer4_floor","spawn_point"]

func _ready() -> void:
	$CanvasLayer/VBoxContainer/btn_play_map.pressed.connect(btn_play_map_pressed)
	$CanvasLayer/VBoxContainer/btn_create_map.pressed.connect(btn_create_map_pressed)
	$CanvasLayer/VBoxContainer/btn_quit.pressed.connect(btn_quit_pressed)

func btn_play_map_pressed():
	$CanvasLayer/fd_open_map.popup()
func _on_fd_open_map_file_selected(path: String) -> void:
	Global.selected_level_path = path
	
	## VERIFICACION DE FORMATO CORRECTO ===========================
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
	
	# revisar formato correcto del archivo
	if has_any_value(layers, map_data.keys()):
		get_tree().change_scene_to_file("res://scenes/level_player/level_player_scene.tscn")
	else:
		push_error("Formato incorrecto")
		
	## VERIFICACION DE FORMATO CORRECTO ===========================
	

func btn_create_map_pressed():
	get_tree().change_scene_to_file("res://scenes/level_editor/level_editor_scene.tscn")

func btn_quit_pressed():
	get_tree().quit()

func has_any_value(array, values):
	for value in values:
		if value in array:
			return true
	return false
