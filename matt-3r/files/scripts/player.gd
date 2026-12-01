extends CharacterBody2D

# Constants and Other stuff (PascalCase)
@export var Dasher: Node2D
@export var DashBar: TextureProgressBar
@export var Particles: GPUParticles2D


# Adjustables (ALL_CAPS)
@export var SHOW_PARTICLES := true

@export var SPEEDCAP = 100000
@export var MAXSPEED := 2500
@export var FRICTION := 15

@export var SENSITIVITY := 50

@export var DASH_COOLDOWN := 1.5 # (Seconds)
@export var DASH_SPEED := 15000
@export var DASH_PULL_MAX := 8000
@export var DASH_VISUAL_PULL_MAX := 100
@export var DASH_VISUAL_PULL_MIN := 50

# System Vars (camelCase)
var showParticlesPrev := SHOW_PARTICLES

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
			movementVector += inputMotion.relative * SENSITIVITY
			lastMovementVector = movementVector
		elif inDash:
			dashVector += inputMotion.relative * SENSITIVITY
			dashVector = dashVector.limit_length(DASH_PULL_MAX)
			Dasher.position = DASH_VISUAL_PULL_MIN*dashVector.normalized() + (dashVector/DASH_PULL_MAX) * (DASH_VISUAL_PULL_MAX-DASH_VISUAL_PULL_MIN) # Visual puller
	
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
			dashCooldownCounter = (dashVector.length()/DASH_PULL_MAX) * DASH_COOLDOWN # Set cooldown based on pull percentage
			velocity += (dashVector/DASH_PULL_MAX) * DASH_SPEED # Add velocity
		# Resets
		Dasher.position = Vector2.ZERO
		dashVector = Vector2.ZERO

func _ready() -> void: # On load
	mouseCapture()

func _process(delta: float) -> void: # Every frame (Fast as possible)

	# Dashing progress bar
	var dashCooldownTween := create_tween()
	dashCooldownTween.tween_property(DashBar, "value", ((dashCooldownCounter/DASH_COOLDOWN)*100), delta)

	# Dynamic Settings
	if SHOW_PARTICLES != showParticlesPrev: # Show Particles
		Particles.emitting = SHOW_PARTICLES
		showParticlesPrev = SHOW_PARTICLES

func _physics_process(delta: float) -> void: # Every physics frame

	# Dashing code (Seperated for repeatability)
	if tryDash and dashCooldownCounter == 0:
		mouseMove = false
		inDash = true
		Dasher.visible = true

	# Movement code
	if velocity.length() < MAXSPEED:
		velocity += movementVector # Add mouse movement
		velocity = velocity.limit_length(MAXSPEED)
	velocity = velocity.limit_length(SPEEDCAP) # Hard limit
	
	move_and_slide()
	
	velocity *= exp(-FRICTION * delta) # Friction

	movementVector = Vector2.ZERO # Reset movement after application to velocity

	if dashCooldownCounter <= 0: # Countdown Cooldown
		dashCooldownCounter = 0
	else:
		dashCooldownCounter -= delta
