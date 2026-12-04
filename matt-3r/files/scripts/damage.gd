extends TextureRect

@export var APPEAR_SPEED := 0.1 # (Seconds)
@export var DISAPPEAR_SPEED := 0.5 # (Seconds)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Signals.on_harm.connect(on_harm)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func on_harm() -> void:
	# Pulse when on damage
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, APPEAR_SPEED) # Modulation alpha animation
	tween.tween_property(self, "modulate:a", 0.0, DISAPPEAR_SPEED)
