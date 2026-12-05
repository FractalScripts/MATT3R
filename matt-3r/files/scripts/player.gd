extends CharacterBody2D

#region Variables
# References (PascalCase)
@onready var Dasher := $SpriteStyle/Dasher
@onready var DashBar := $Bars/DashBar/ProgressBar
@onready var DashCooldown := $Bars/DashBar/Cooldown
@onready var Particles := $SpriteStyle/Particles

# Exports and Adjustables (ALL_CAPS)
@export var SHOW_PARTICLES := true
@export var LOOSE_MATTER := true

@export var SPEEDCAP := 100000
@export var MAXSPEED := 2500
@export var FRICTION := 15

@export var SENSITIVITY := 50

@export var HEALTH := 20
@export var MAX_HEALTH := 20
@export var DAMAGE := 1
@export var EXTRA_DAMAGE := 5

@export var MATTER: float = 20
@export var MAX_MATTER := 20
@export var MATTER_LOSS_SPEED := 1 # (Per Second)

@export var DASH_COOLDOWN := 1.5 # (Seconds)
@export var DASH_SPEED := 15000
@export var DASH_PULL_MAX := 8000
@export var DASH_VISUAL_PULL_MAX := 100
@export var DASH_VISUAL_PULL_MIN := 50

# System Vars (camelCase)
class class_movement:
	var mouse := true
	var vector: Vector2 = Vector2.ZERO
var movement :=class_movement.new()

class class_dash:
	var active := false
	var try := false
	var vector: Vector2 = Vector2.ZERO
var dash := class_dash.new()
#endregion


#region Functions
func updateHealth() -> void: # Shortcut to emit health signal with data
	Signals.health_broadcast.emit(HEALTH, MAX_HEALTH)

func updateMatter() -> void: # Shortcut to emit matter signal with data
	Signals.matter_broadcast.emit(MATTER, MAX_MATTER)
#endregion


#region Signal Events
func on_harmed(area: Node2D) -> void: # Harmed
	if area.get_collision_layer_value(9): # Regular Harm
		HEALTH -= DAMAGE
	elif area.get_collision_layer_value(11): # Extra Harm
		HEALTH -= EXTRA_DAMAGE
	Signals.on_harm.emit()
	updateHealth()
#endregion


#region System Events
func _input(event) -> void: # Inputs
	var inputMotion := event as InputEventMouseMotion # Captured mouse movement grabber
	if inputMotion:
		# inputMotion.relative outputs amount mouse moved since last frame
		if movement.mouse:
			movement.vector += inputMotion.relative * SENSITIVITY # Add mouse movement to movement vector
		elif dash.active:
			dash.vector += inputMotion.relative * SENSITIVITY # Add mouse movement to dash vector
			dash.vector = dash.vector.limit_length(DASH_PULL_MAX) # Limit dash vector
			Dasher.position = DASH_VISUAL_PULL_MIN*dash.vector.normalized() + (dash.vector/DASH_PULL_MAX) * (DASH_VISUAL_PULL_MAX-DASH_VISUAL_PULL_MIN) # Visual puller
	
	if event.is_action_pressed("ActionB"): # Dash
		dash.try = true # Attempting to dash
	
	elif event.is_action_released("ActionB"): # Resease dash
		movement.mouse = true # Back to movement
		dash.active = false # Deactivate dash
		dash.try = false # No longer attempting
		Dasher.visible = false # Hide dasher
		if DashCooldown.time_left == 0 and dash.vector != Vector2.ZERO: # If was dashing in a direction:
			DashCooldown.start((dash.vector.length()/DASH_PULL_MAX) * DASH_COOLDOWN) # Set cooldown based on pull percentage
			velocity += (dash.vector/DASH_PULL_MAX) * DASH_SPEED # Add velocity
		# Resets
		Dasher.position = Vector2.ZERO
		dash.vector = Vector2.ZERO
#endregion

#region Processes
func _ready() -> void:
	updateHealth()

func _process(delta: float) -> void: # Every frame (Fast as possible)
	# Dashing progress bar
	var dashCooldownTween := create_tween()
	dashCooldownTween.tween_property(DashBar, "value", (DashCooldown.time_left/DASH_COOLDOWN)*100, delta)

func _physics_process(delta: float) -> void: # Every physics frame
	#region Dashing code (Seperated for continuous attempting to dash)
	if dash.try and DashCooldown.time_left == 0: # If attempting to dash and not in cooldown:
		movement.mouse = false # Stop movement
		dash.active = true # Activate dash
		Dasher.visible = true # Show dasher
	#endregion

	#region Loose matter
	if LOOSE_MATTER:
		MATTER -= MATTER_LOSS_SPEED*delta
		updateMatter()
	#endregion

	#region Death check
	if HEALTH <= 0 and MATTER <= 0:
		Signals.death.emit("HM")
	elif HEALTH <= 0:
		Signals.death.emit("H")
	elif MATTER <= 0:
		Signals.death.emit("M")
	#endregion

	#region Movement
	if velocity.length() < MAXSPEED: # If within limit
		velocity += movement.vector # Add mouse movement
		velocity = velocity.limit_length(MAXSPEED) # Limit velocity
	velocity = velocity.limit_length(SPEEDCAP) # Hard limit
	
	move_and_slide()
	
	velocity *= exp(-FRICTION * delta) # Friction

	movement.vector = Vector2.ZERO # Reset movement after application to velocity
	#endregion

	#region Broadcast position
	Signals.player_position_broadcast.emit(global_position)
	#endregion
#endregion
