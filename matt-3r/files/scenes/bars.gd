extends Control

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Signals.health_broadcast.connect(health)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func health(health: int, max: int, tweenSpeed: float) -> void: # Update health value
	var healthTween := create_tween()
	healthTween.tween_property($HealthBar/ProgressBar, "value", float((float(health)/max)*100), tweenSpeed)
