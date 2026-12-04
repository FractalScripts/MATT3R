extends Control

# Vars
@onready var shader := $ProgressBar.material as ShaderMaterial
@onready var originalAmplitude: float = shader.get_shader_parameter("amplitude")

@export var SHAKE_SPEED_LOWER := 0.1
@export var SHAKE_SPEED_UPPER := 1.0
@export var TWEEN_SPEED := 0.5

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	# Link level to shaking
	if shader:
		var tween := create_tween()
		tween.tween_property($ProgressBar, "material:shader_parameter/speed", snapped(SHAKE_SPEED_LOWER+(1-float($ProgressBar.value)/float($ProgressBar.max_value))*(SHAKE_SPEED_UPPER-SHAKE_SPEED_LOWER), 0.1), TWEEN_SPEED)
