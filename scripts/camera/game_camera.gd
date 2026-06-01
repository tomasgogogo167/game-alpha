extends Camera3D

@export var target_path: NodePath
@export var offset: Vector3 = Vector3(0, 14, 12)
@export var follow_speed: float = 8.0
@export var rotate_speed: float = 1.2

var _target: Node3D
var _orbit_angle: float = 0.0


func _ready() -> void:
	if target_path:
		_target = get_node(target_path)


func _process(delta: float) -> void:
	if Input.is_action_pressed("camera_rotate_left"):
		_orbit_angle += rotate_speed * delta
	if Input.is_action_pressed("camera_rotate_right"):
		_orbit_angle -= rotate_speed * delta
	if not _target:
		return
	var rotated_offset := offset.rotated(Vector3.UP, _orbit_angle)
	var desired := _target.global_position + rotated_offset
	global_position = global_position.lerp(desired, follow_speed * delta)
	look_at(_target.global_position, Vector3.UP)
