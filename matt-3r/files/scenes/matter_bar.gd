extends Control

# Vars
@onready var shader := $ProgressBar.material as ShaderMaterial

@export var SHAKE_SPEED_LOWER := 0.1
@export var SHAKE_SPEED_UPPER := 1.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Link level to shaking
	if shader:
		shader.set_shader_parameter("speed", SHAKE_SPEED_LOWER+(1-float($ProgressBar.value)/float($ProgressBar.max_value))*(SHAKE_SPEED_UPPER-SHAKE_SPEED_LOWER))


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
