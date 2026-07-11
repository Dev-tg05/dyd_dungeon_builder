extends PanelContainer

func _ready() -> void:
	pass # Replace with function body.

func _input(event: InputEvent) -> void:
	# menu de pausa
	if Input.is_action_just_pressed("ui_cancel"):
		if self.visible == false:
		# abrir menu de pausa
			pause_menu(true)
		else:
		# cerrar menu de pausa
			pause_menu(false)

func pause_menu(state: bool):
	self.visible = state
	get_tree().paused = state

func _process(delta: float) -> void:
	pass
