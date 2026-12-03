extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0


func _physics_process(delta: float) -> void:

	

	move_and_slide()


func _on_harmed(area: Area2D) -> void:
	pass # Replace with function body.
