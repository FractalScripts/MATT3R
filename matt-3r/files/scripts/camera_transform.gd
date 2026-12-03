extends Node2D

# Vars
@onready var Camera := $Camera

@export var SHAKE_MIN := 50
@export var SHAKE_MAX := 70
@export var SHAKE_SPEED := 0.1
@export var SHAKE_TIME := 0.1 # (Seconds)
@export var SHAKE_FOLLOW_SPEED := 40

@onready var originalCameraSpeed: float = Camera.position_smoothing_speed

var shake := false
var c := 0.0
var spedUp := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Signals.on_harm.connect(on_harm)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if shake and c <= SHAKE_TIME: # If shake and within time
		var speedTween := create_tween() # Tweening follow speed
		speedTween.tween_property(Camera, "position_smoothing_speed", SHAKE_FOLLOW_SPEED, SHAKE_SPEED)
		var tween := create_tween() # Tweening position
		tween.tween_property(self, "position", Vector2.from_angle(deg_to_rad(randi_range(0, 360)))*randf_range(SHAKE_MIN, SHAKE_MAX), SHAKE_SPEED)
		c += delta # Counter
	else:
		shake = false
		c = 0
		Camera.position_smoothing_speed = originalCameraSpeed
		position = Vector2.ZERO


func on_harm() -> void:
	shake = true
