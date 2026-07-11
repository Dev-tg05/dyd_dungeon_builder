extends Sprite2D

var click = false

func _process(delta: float) -> void:
	if click:
		self.position = get_global_mouse_position()

func _on_control_gui_input(event: InputEvent) -> void:
	if Input.is_action_pressed("mb_left"):
		click = true
		control_size_big(true)
	if Input.is_action_just_released("mb_left") or !Input.is_action_pressed("mb_left"):
		click = false
		control_size_big(false)
		
func control_size_big(big: bool):
	if big:
		$Control.size = Vector2(640,640)
		$Control.position = Vector2(-320,-320)
	else:
		$Control.size = Vector2(16,16)
		$Control.position = Vector2(-8,-8)
