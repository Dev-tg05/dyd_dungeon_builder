extends CharacterBody2D

@onready var animations = $narel_sprites
const SPEED = 50.0

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
	# inputs de movimiento
	var directionX := Input.get_axis("a_left", "d_right")
	var directionY := Input.get_axis("w_up", "s_down")
	
	# mover al personaje
	velocity.x = directionX * SPEED
	velocity.y = directionY * SPEED
	
	# gestión de animaciones
	if velocity != Vector2(0,0):
		animations.play("walk")
	else:
		animations.play("idle")
	
	# gestión de rotación
	if directionX < 0:
		animations.flip_h = true
	if directionX > 0:
		animations.flip_h = false

	move_and_slide()
