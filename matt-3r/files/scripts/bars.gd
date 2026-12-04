extends Control

# Vars
@export var TWEEN_SPEED := 0.1 # (Seconds)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Signals.health_broadcast.connect(health)
	Signals.matter_broadcast.connect(matter)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func health(health: int, max: int) -> void: # Update health value
	var healthTween := create_tween()
	healthTween.tween_property($HealthBar/ProgressBar, "value", float((float(health)/max)*$HealthBar/ProgressBar.max_value), TWEEN_SPEED)

func matter(matter: float, max: int) -> void: # Update matter value
	var matterTween := create_tween()
	matterTween.tween_property($MatterBar/ProgressBar, "value", float((float(matter)/max)*$MatterBar/ProgressBar.max_value), TWEEN_SPEED)
