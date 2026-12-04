extends Control

# Vars
@export var HARM_EXPAND := 1.1
@export var EXPAND_SPEED := 0.1  # (Seconds)

@onready var originalScale: Vector2 = $ProgressBar.offset_transform_scale
@onready var shader := $ProgressBar.material as ShaderMaterial

@export var SHAKE_SPEED_LOWER := 0.1
@export var SHAKE_SPEED_UPPER := 1.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Signals.on_harm.connect(on_harm)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	# Link level to shaking
		# Note: Health bar does not have tweening due to the harm expantion hiding the transition
	if shader:
		shader.set_shader_parameter("speed", SHAKE_SPEED_LOWER+(1-float($ProgressBar.value)/float($ProgressBar.max_value))*(SHAKE_SPEED_UPPER-SHAKE_SPEED_LOWER))


func on_harm() -> void:
	# Expanding on harm
	var tween := create_tween()
	tween.tween_property($ProgressBar, "offset_transform_scale", originalScale*HARM_EXPAND, EXPAND_SPEED) # Scale animation
	tween.tween_property($ProgressBar, "offset_transform_scale", originalScale, EXPAND_SPEED)
