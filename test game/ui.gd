extends CanvasLayer


@onready var player_camera = $"../CharacterBody3D/Head/Camera3D"
@onready var settings_camera = $"../Settings Room/Camera3D"


func _ready() -> void:
	pass # Replace with function body.


func _process(_delta: float) -> void:
	
	if Input.is_action_just_pressed("Quit"):
		get_tree().quit()
	
	if Input.is_action_just_pressed("Esc"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			settings_camera.current = true
			player_camera.current = false
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			player_camera.current = true
			settings_camera.current = false
