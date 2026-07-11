extends Node2D

## Manejo de cámara en el editor

var last_mouse_position = Vector2.ZERO
var is_scrolling = false

func _process(delta: float) -> void:
	# Mover cámara con botón scroll del mouse
	if Input.is_action_just_pressed("mb_scroll"):
		is_scrolling = true
		last_mouse_position = get_viewport().get_mouse_position()

	if Input.is_action_pressed("mb_scroll") and is_scrolling:
		var current_mouse_position = get_viewport().get_mouse_position()
		$Camera2D.position += last_mouse_position - current_mouse_position
		last_mouse_position = current_mouse_position

	if Input.is_action_just_released("mb_scroll"):
		is_scrolling = false

func _input(event: InputEvent) -> void:
	if get_viewport().gui_get_hovered_control() != null:
		return
		
	# Zoom in y zoom out
	if (Input.is_action_pressed("ms_up")) and $Camera2D.zoom < Vector2(5,5):
		$Camera2D.zoom = $Camera2D.zoom + Vector2(0.5,0.5)
	if (Input.is_action_pressed("ms_down")):
		$Camera2D.zoom = $Camera2D.zoom - Vector2(0.5,0.5)
