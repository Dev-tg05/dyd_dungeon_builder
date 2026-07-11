extends CharacterBody2D

@onready var animations = $alexion_sprites

var orientation : String = "right"

const SPEED = 50.0

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
	# inputs de movimiento
	var directionX := Input.get_axis("4_left", "6_right")
	var directionY := Input.get_axis("8_up", "5_down")
	
	# mover al personaje
	velocity.x = directionX * SPEED
	velocity.y = directionY * SPEED
	
	# gestión de animaciones
	if velocity != Vector2(0,0):
		animations.play("walk_" + orientation)
	else:
		animations.play("idle_" + orientation)
	
	# gestión de rotación
	if directionX < 0:
		orientation = "left"
	if directionX > 0:
		orientation = "right"

	move_and_slide()
