extends Node

# Signals

signal pause_screen
signal disable_pause_screen

signal on_harm

signal health_broadcast(health: int, max: int)
signal matter_broadcast(matter: float, max: int)
signal player_position_broadcast(pos: Vector2)

signal death(reason: String)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
