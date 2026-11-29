extends CharacterBody2D

# Constants and Other stuff
@export var Dasher: Node2D
@export var DashBar: TextureProgressBar

const SPEEDCAP = 100000

# Adjustables
@export var maxspeed := 2500
@export var friction := 15

@export var sensitivity := 50

@export var dashCooldown := 1.5 # (Seconds)
@export var dashSpeed := 15000
@export var dashPullMax := 8000
@export var dashPullVisualMax := 100
@export var dashPullVisualMin := 50

# System Vars
var mouseMove := true
var movementVector: Vector2 = Vector2.ZERO
var lastMovementVector: Vector2 = Vector2.ZERO
var inDash := false
var tryDash := false
var dashCooldownCounter: float = 0
var dashVector: Vector2 = Vector2.ZERO

func mouseCapture(value = true) -> void: # Mouse Capturing Management
	if value:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func isMouseCaptured() -> bool: # Shortcut for checking if the mouse is captured
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		return true
	else:
		return false

func escScreen() -> void:
	mouseCapture(false)
	# call pause menu

func _notification(what: int) -> void: # Window Unfocus Management
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		escScreen()

func _input(event) -> void: # Inputs
	if (event.is_action_pressed("ActionA") or event.is_action_pressed("ActionB")) and not isMouseCaptured():
		mouseCapture()
	
	var inputMotion := event as InputEventMouseMotion
	if inputMotion and isMouseCaptured(): # Captured mouse movement grabber
		# inputMotion.relative outputs amount mouse moved since last frame | .limit_length limits a Vector2 in a circular fashion
		if mouseMove:
			movementVector += inputMotion.relative * sensitivity
			lastMovementVector = movementVector
		elif inDash:
			dashVector += inputMotion.relative * sensitivity
			dashVector = dashVector.limit_length(dashPullMax)
			Dasher.position = dashPullVisualMin*dashVector.normalized() + (dashVector/dashPullMax) * (dashPullVisualMax-dashPullVisualMin) # Visual puller
	
	if event.is_action_pressed("Back"):
		escScreen()
	
	if event.is_action_pressed("ActionB"): # Dash
		tryDash = true
	elif event.is_action_released("ActionB"):
		mouseMove = true
		inDash = false
		tryDash = false
		Dasher.visible = false
		if dashCooldownCounter == 0 and dashVector != Vector2.ZERO:
			dashCooldownCounter = (dashVector.length()/dashPullMax) * dashCooldown # Set cooldown based on pull percentage
			velocity += (dashVector/dashPullMax) * dashSpeed # Add velocity
		# Resets
		Dasher.position = Vector2.ZERO
		dashVector = Vector2.ZERO

func _ready() -> void:
	mouseCapture()

func _physics_process(delta: float) -> void:

	# Dashing code (Seperated for repeatability)
	if tryDash and dashCooldownCounter == 0:
		mouseMove = false
		inDash = true
		Dasher.visible = true

	if velocity.length() < maxspeed:
		velocity += movementVector # Add mouse movement
		velocity = velocity.limit_length(maxspeed)
	velocity = velocity.limit_length(SPEEDCAP) # Hard limit
	
	move_and_slide()
	
	velocity *= exp(-friction * delta) # Friction

	movementVector = Vector2.ZERO

	if dashCooldownCounter <= 0: # Countdown Cooldown
		dashCooldownCounter = 0
	else:
		dashCooldownCounter -= delta

	var dashCooldownTween := create_tween()
	dashCooldownTween.tween_property(DashBar, "value", ((dashCooldownCounter/dashCooldown)*100), delta)
