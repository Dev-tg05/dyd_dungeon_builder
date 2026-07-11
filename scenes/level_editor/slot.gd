extends Button

@onready var editor_gui = self.find_parent("editor_gui")

## Manejo de botones con tiles usados en cada tab

var origen_id: int
var atlas_coords: Vector2i

func _ready() -> void:
	self.pressed.connect(on_pressed)

func on_pressed():
	editor_gui.tile_origen_id = origen_id
	editor_gui.tile_atlas_coords = atlas_coords
	print("Tile presionado:")
	print(" - Origen ID: ", origen_id)
	print(" - Coordenadas del atlas: ", atlas_coords)
