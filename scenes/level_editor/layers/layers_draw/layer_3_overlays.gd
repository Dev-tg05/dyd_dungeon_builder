extends TileMap

@onready var editor_gui = $"../../editor_gui"

## Manejo del dibujo en capa "overlays"

var tile_origen_id: int
var tile_atlas_coords: Vector2i

func _input(event: InputEvent) -> void:
	tile_origen_id = editor_gui.tile_origen_id
	tile_atlas_coords = editor_gui.tile_atlas_coords
	
	if get_viewport().gui_get_hovered_control() != null:
		return
	
	if self.get_parent().get_node_or_null("spawn_point").click:
		return
	
	if editor_gui.selected_layer == 1:
		if (Input.is_action_pressed("mb_left")):
			var tile : Vector2 = local_to_map(get_global_mouse_position())
			set_cell(0, tile, tile_origen_id, tile_atlas_coords, 0)
		if (Input.is_action_pressed("mb_right")):
			var tile : Vector2 = local_to_map(get_global_mouse_position())
			set_cell(0, tile, -1, tile_atlas_coords, 0)

func _process(delta: float) -> void:
	if editor_gui.selected_layer == 1:
		self.modulate.a = 1
	else:
		self.modulate.a = 0.5
