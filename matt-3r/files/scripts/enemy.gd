extends CharacterBody2D

# Vars
@export var LOOK_SPEED := 3

@export var SPEED := 400
@export var FRICTION := 15

var status := 0
	# 0: Not detected
	# 1: Targeting
	# 2: Comfortable
	# 3. Too close
var playerPos: Vector2
var dirToPlayer := 0.0
var rotDir := 0.0


func _ready() -> void:
	# Signal connects
	Signals.player_position_broadcast.connect(playerPosSet)


func _physics_process(delta: float) -> void:
	dirToPlayer = (playerPos - global_position).angle()

	# Tween rotate to player
	rotDir += angle_difference(rotDir - deg_to_rad(90), dirToPlayer)*LOOK_SPEED*delta

	#region Roation management
	$SpriteStyle/Body.rotation = rotDir
	$SpriteStyle/Shadow.rotation = rotDir
	#endregion

	if status == 1: # Targeting
		velocity += Vector2.from_angle(dirToPlayer)*SPEED
	elif status == 3:
		velocity -= Vector2.from_angle(dirToPlayer)*SPEED

	move_and_slide()
	print(status)

	velocity *= exp(-FRICTION * delta) # Friction


func playerPosSet(pos: Vector2) -> void:
	playerPos = pos


func on_harmed(area: Area2D) -> void:
	pass # Replace with function body.


func target_enter(body: Node2D) -> void:
	status = 1


func target_exit(body: Node2D) -> void:
	status = 0


func comfort_enter(body: Node2D) -> void:
	status = 2


func comfort_exit(body: Node2D) -> void:
	status = 1


func backaway_enter(body: Node2D) -> void:
	status = 3


func backaway_exit(body: Node2D) -> void:
	status = 2
