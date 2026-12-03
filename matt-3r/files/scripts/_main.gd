extends Node


#region Variables
@export var inGame := true
@export var paused := false
#endregion


#region Functions
func mouseCapture(value = true) -> void: # Mouse Capturing Management
	if value:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED # Capture mouse
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE # Release mouse


func isMouseCaptured() -> bool: # Shortcut for checking if mouse captured
	return Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
#endregion


#region Signal Events
func on_pause() -> void: # Pause screen
	get_tree().paused = true
	mouseCapture(false)
	inGame = false

func off_pause() -> void: # Exit pause screen
	get_tree().paused = false
	mouseCapture()
	inGame = true
#endregion


#region System Events
func _notification(what: int) -> void: # Window Unfocus Management
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		Signals.pause_screen.emit()

func _input(event) -> void: # Inputs
	# vv TEMPORARY PAUSE RESUME FUNCTION
	if (event.is_action_pressed("ActionA") or event.is_action_pressed("ActionB")) and get_tree().paused:
		Signals.disable_pause_screen.emit()
	
	if event.is_action_pressed("Back") and inGame: # Pause when button pressed
		Signals.pause_screen.emit()
#endregion

#region Processes
func _ready() -> void:
	#region Setup
	process_mode = Node.PROCESS_MODE_ALWAYS # Run even when paused
	#endregion
	
	#region Connect signals
	Signals.pause_screen.connect(on_pause)
	Signals.disable_pause_screen.connect(off_pause)
	#endregion
	
	#region Actions
	mouseCapture()
	#endregion


func _process(_delta: float) -> void:
	pass
#endregion
