extends StaticBody3D


var is_closed = true
@export var open_rotation: float = 100
@export var closed_rotation: float = 20

const CLICK_MIN_DIST = 1.1
const ROT_DRAG_COEF = 0.3
const ACCELRATION = 2.5
const BOUNCE_COEF = 0.3

var target_rot = 0.0
var rot_vel = 0.0

@onready var door = $"."


func _ready() -> void:
	MouseClickHandler.register_callbacks(door, on_click)
	update_target_rot()

func update_target_rot():
	if is_closed:
		target_rot = closed_rotation
	else:
		target_rot = open_rotation

func on_click(_event: InputEventMouse, cam_pos: Vector3, click_pos: Vector3):
	var dist = cam_pos.distance_to(click_pos)
	if dist < CLICK_MIN_DIST:
		is_closed = !is_closed
		update_target_rot()

func _process(delta: float) -> void:
	rot_vel *= pow(ROT_DRAG_COEF, delta)
	var curr_rot = rad_to_deg(door.rotation.y)
	var starting_rot = curr_rot
	var remaining_rot = target_rot - curr_rot
	rot_vel += sign(remaining_rot) * ACCELRATION
	curr_rot += rot_vel * delta
	var clamped_rot = clamp(abs(curr_rot), abs(closed_rotation), abs(open_rotation))
	if abs(curr_rot) != clamped_rot:
		curr_rot = clamped_rot * sign(curr_rot)
		rot_vel *= -BOUNCE_COEF
	door.rotate_y(deg_to_rad(curr_rot - starting_rot))
