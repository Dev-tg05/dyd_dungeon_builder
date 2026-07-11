extends TabBar

@onready var editor_gui = self.find_parent("editor_gui")

## Manejo del tab container "walls"

var slot_scene = preload("res://scenes/level_editor/slot.tscn")
var floor_tileset: TileSet = preload("res://scenes/level_editor/tile_sets/walls.tres")
var selected_tile_origin_id: int
var selected_tile_atlas_coords: Vector2i

func _ready() -> void:
	for i in floor_tileset.get_source_count():
		var source_id = floor_tileset.get_source_id(i)
		var source = floor_tileset.get_source(source_id)
		
		if source is TileSetAtlasSource:
			var atlas := source as TileSetAtlasSource
			var atlas_texture := atlas.texture
			
			if atlas_texture == null:
				continue
			
			for x in range(0, 10):
				for y in range(0, 10):
					var coord := Vector2i(x, y)
					if not atlas.has_tile(coord):
						continue
						
					var region := atlas.get_tile_texture_region(coord)
					var image := atlas_texture.get_image()
					var tile_image := image.get_region(region)
					var tile_texture := ImageTexture.create_from_image(tile_image)
					
					var slot = slot_scene.instantiate()
					if slot.has_node("Sprite2D"):
						slot.get_node("Sprite2D").texture = tile_texture
						slot.origen_id = source_id
						slot.atlas_coords = coord
					$ScrollContainer/GridContainer.add_child(slot)

func _process(delta: float) -> void:
	if self.visible:
		editor_gui.selected_layer = 3
