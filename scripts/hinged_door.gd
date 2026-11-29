extends StaticBody3D

@export var display_name := "Front Door"
@export var open_degrees := -88.0
@export var animation_speed := 6.5

var is_open := false
var closed_rotation := 0.0
var target_rotation := 0.0

func _ready() -> void:
	add_to_group("interactables")
	closed_rotation = rotation.y
	target_rotation = closed_rotation

func interact() -> String:
	is_open = not is_open
	target_rotation = closed_rotation + deg_to_rad(open_degrees) if is_open else closed_rotation
	return "FRONT DOOR • OPENED" if is_open else "FRONT DOOR • CLOSED"

func _process(delta: float) -> void:
	rotation.y = lerp_angle(rotation.y, target_rotation, clampf(delta * animation_speed, 0.0, 1.0))
