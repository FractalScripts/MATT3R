extends TextureRect

@export var MIN_AMOUNT := 0.7
@export var MAX_AMOUNT := 1
@export var TWEEN_SPEED := 0.2

@export var MatterBar := ProgressBar

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# Link visibility to MatterBar
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", clamp(((clamp((1-MatterBar.value/MatterBar.max_value), MIN_AMOUNT, MAX_AMOUNT))-MIN_AMOUNT)*(1/(MAX_AMOUNT-MIN_AMOUNT)), 0.0, 1.0), TWEEN_SPEED)
