extends Node3D

var callbacks: Dictionary[Node3D, Callable] = {}

@onready var camera = get_node("/root/MainScene/CharacterBody3D/Head/Camera3D")

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var from = camera.global_position
		var to = from + -camera.global_transform.basis.z * 100.0
		var query = PhysicsRayQueryParameters3D.create(from, to)
		var result = get_world_3d().direct_space_state.intersect_ray(query)
		if result and callbacks.has(result.collider):
			callbacks[result.collider].call(event, from, result.position)

func register_callbacks(body, callback):
	callbacks[body] = callback
