extends CharacterBody2D

# Vars
const scene_BOLT := preload("res://files/scenes/bolt.tscn")

@export var LOOK_SPEED := 3

@export var SPEED := 800
@export var ACCELERATION := 4000
@export var FRICTION := 5

@export var START_HEALTH := 20

@export var SHOOT_DELAY := 1
@export var MOVING_SHOOT_DELAY := 2
@export var BOLT_VELOCITY := 4000
@export var BOLT_IN_FRONT := 50

var status := 0
	# 0: Not detected
	# 1: Targeting
	# 2: Comfortable
	# 3. Too close

var playerPos: Vector2
var dirToPlayer := 0.0
var rotDir := 0.0

var health := START_HEALTH


func _ready() -> void:
	# Signal connects
	Signals.player_position_broadcast.connect(playerPosSet)


func _physics_process(delta: float) -> void:

	dirToPlayer = (playerPos - global_position).angle()
	# Tween rotate to player
	rotDir += angle_difference(rotDir, dirToPlayer) * LOOK_SPEED * delta
	rotDir = angle_difference(0, rotDir) # Wraparound

	#region Roation management
	$SpriteStyle/Body.rotation = rotDir + deg_to_rad(90)
	$SpriteStyle/Shadow.rotation = rotDir + deg_to_rad(90)
	#endregion

	#region Movement code
	if status == 1: # Follow player
		velocity = velocity.move_toward(Vector2.from_angle(dirToPlayer) * SPEED, ACCELERATION * delta)
	elif status == 3: # Back up
		velocity = velocity.move_toward(-Vector2.from_angle(dirToPlayer) * SPEED, ACCELERATION * delta)
	#endregion


	#region Shooting
	if status == 2: # Normal shooting speed
		$ShootingDelay.wait_time = SHOOT_DELAY
	elif status != 0: # Slower shooting while moving
		$ShootingDelay.wait_time = MOVING_SHOOT_DELAY
	#endregion

	move_and_slide()

	velocity *= exp(-FRICTION * delta) # Friction


func on_shooting_delay_timeout() -> void: # Shooting
	if status != 0: # Shooting
		var bolt := scene_BOLT.instantiate()
		# Set position direction and velocity
		bolt.position = global_position + Vector2.from_angle(rotDir) * BOLT_IN_FRONT
		bolt.get_node("RotationAnchor").rotation = rotDir
		add_sibling(bolt)
		bolt.linear_velocity = Vector2.from_angle(rotDir) * BOLT_VELOCITY


func playerPosSet(pos: Vector2) -> void:
	playerPos = pos


func on_harmed(_area: Area2D) -> void:
	pass # Replace with function body.


func target_enter(_body: Node2D) -> void:
	status = 1


func target_exit(_body: Node2D) -> void:
	status = 0


func comfort_enter(_body: Node2D) -> void:
	status = 2


func comfort_exit(_body: Node2D) -> void:
	status = 1


func backaway_enter(_body: Node2D) -> void:
	status = 3


func backaway_exit(_body: Node2D) -> void:
	status = 2
