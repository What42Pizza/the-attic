extends CharacterBody3D



const STARTING_ACCELERATION = 8.0
const CONTINUED_ACCELERATION = 2.0
const STARTING_DECELERATION_COEF = 0.0
const CONTINUED_DECELERATION_COEF = 0.015
const STRAFE_MULT = 0.7
const BACKWARDS_MULT = 0.7

const DRAG_COEF = 0.7
const JUMP_VELOCITY = 4.0
const CAMERA_SENSITIVITY = 0.005
const BOBBING_SPEED = 2.5
const BOBBING_SCALE = 0.05



@onready var graviy = get_gravity()
@onready var head = $Head
@onready var camera = $Head/Camera3D

var bobbing_time = 0.0



func _ready():
	# should be handled somewhere else
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		head.rotate_y(-event.relative.x * CAMERA_SENSITIVITY)
		camera.rotate_x(-event.relative.y * CAMERA_SENSITIVITY)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)



func _physics_process(delta: float) -> void:
	
	# close game, should be handled somewhere else
	if Input.is_action_just_pressed("Quick Quit"):
		get_tree().quit()
	
	if is_on_floor():
		bobbing_time += delta * (velocity.length() + 0.1) * BOBBING_SPEED
		camera.transform.origin = Vector3(cos(bobbing_time / 2) * BOBBING_SCALE / 2, sin(bobbing_time) * BOBBING_SCALE, 0.0)
	else:
		# Add the gravity.
		velocity += graviy * delta
	
	# Handle jump.
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var movement_vec2 := Input.get_vector("Move Left", "Move Right", "Move Forward", "Move Backward")
	if movement_vec2.y > 0.0:
		movement_vec2.y *= BACKWARDS_MULT
	movement_vec2.x *= STRAFE_MULT
	var movement_vec: Vector3 = (head.transform.basis * Vector3(movement_vec2.x, 0, movement_vec2.y))
	if is_on_floor():
		var is_acceleration = movement_vec.length_squared() > 0.001
		var starting_speed_percent = pow(2.0, -velocity.length() * 4.0)
		if !is_acceleration:
			var deceleration_coef = lerp(CONTINUED_DECELERATION_COEF, STARTING_DECELERATION_COEF, starting_speed_percent * starting_speed_percent)
			var deceleration = pow(deceleration_coef, delta)
			velocity.x *= deceleration
			velocity.z *= deceleration
		else:
			var acceleration = lerp(CONTINUED_ACCELERATION, STARTING_ACCELERATION, starting_speed_percent)
			velocity.x += movement_vec.x * acceleration * delta
			velocity.z += movement_vec.z * acceleration * delta
	velocity *= pow(DRAG_COEF, delta)
	
	move_and_slide()
