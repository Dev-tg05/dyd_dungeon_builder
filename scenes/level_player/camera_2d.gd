extends Camera2D

var alexion
var narel

var zoommin = 0.75
var zoommax = 2

func _physics_process(delta: float) -> void:
	position = (alexion.position + narel.position) / 2
	
	var distance = abs(alexion.position.x - narel.position.x)
	
	var zoom_value = clamp(zoommax - distance / 300, zoommin, zoommax)
	zoom = Vector2(zoom_value, zoom_value)


func _on_level_player_scene_level_and_characters_ready() -> void:
	alexion = self.get_parent().get_node_or_null("alexion")
	narel = self.get_parent().get_node_or_null("narel")
