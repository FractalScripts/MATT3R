extends RigidBody2D

# Vars
@export var MAX_BOUNCES := 500

var collisionCounter := 0
var inCollision := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	# Set sprite rotation to the velocity direction
	if linear_velocity != Vector2.ZERO:
		$RotationAnchor.rotation = linear_velocity.angle()

	# Kill bolt after amount of bounces
	if get_contact_count() != 0 and not inCollision:
		inCollision = true
		collisionCounter += 1
	else:
		inCollision = false
	
	if collisionCounter > MAX_BOUNCES:
		queue_free()

func on_hurt(_area: Area2D) -> void: # Kill bolt on hit
	queue_free()


func _on_timeout() -> void: # Kill bolt on timeout
	queue_free()
