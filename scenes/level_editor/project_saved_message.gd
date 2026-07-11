extends Control

func _on_tree_entered() -> void:
	$AnimationPlayer.play("message_vanishing_animation")
	await $AnimationPlayer.animation_finished
	self.queue_free()
