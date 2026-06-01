extends CharacterBody3D

const BULLET_SCENE := preload("res://scenes/weapons/bullet.tscn")

@export var move_speed: float = 5.0
@export var dodge_speed: float = 12.0
@export var dodge_duration: float = 0.35
@export var dodge_cooldown: float = 1.0
@export var fire_cooldown: float = 0.25
@export var interact_range: float = 2.5

@onready var aim_pivot: Node3D = $AimPivot
@onready var muzzle: Marker3D = $AimPivot/Muzzle
@onready var interact_area: Area3D = $InteractArea

var _dodge_time_left: float = 0.0
var _dodge_cooldown_left: float = 0.0
var _dodge_direction: Vector3 = Vector3.ZERO
var _fire_cooldown_left: float = 0.0
var _camera: Camera3D
var _is_invincible: bool = false


func _ready() -> void:
	add_to_group("player")


func set_camera(camera: Camera3D) -> void:
	_camera = camera


func _physics_process(delta: float) -> void:
	_update_timers(delta)
	_apply_gravity(delta)
	_handle_movement(delta)
	_update_aim()
	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("dodge") and _can_dodge():
		_start_dodge()
	if event.is_action_pressed("interact"):
		_try_interact()
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_try_shoot()


func _update_timers(delta: float) -> void:
	if _dodge_cooldown_left > 0.0:
		_dodge_cooldown_left -= delta
	if _dodge_time_left > 0.0:
		_dodge_time_left -= delta
		if _dodge_time_left <= 0.0:
			_is_invincible = false
	if _fire_cooldown_left > 0.0:
		_fire_cooldown_left -= delta


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = 0.0


func _handle_movement(delta: float) -> void:
	if _dodge_time_left > 0.0:
		velocity.x = _dodge_direction.x * dodge_speed
		velocity.z = _dodge_direction.z * dodge_speed
		return

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3.ZERO
	if _camera:
		var cam_basis := _camera.global_transform.basis
		var forward := Vector3(cam_basis.z.x, 0.0, cam_basis.z.z).normalized()
		var right := Vector3(cam_basis.x.x, 0.0, cam_basis.x.z).normalized()
		direction = (forward * input_dir.y + right * input_dir.x).normalized()
	else:
		direction = Vector3(input_dir.x, 0.0, input_dir.y)

	if direction != Vector3.ZERO:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 8.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 8.0 * delta)


func _update_aim() -> void:
	if not _camera:
		return
	var mouse_pos := get_viewport().get_mouse_position()
	var from := _camera.project_ray_origin(mouse_pos)
	var to := from + _camera.project_ray_normal(mouse_pos) * 100.0
	var plane := Plane(Vector3.UP, global_position.y)
	var ray_dir := to - from
	var hit_variant: Variant = plane.intersects_ray(from, ray_dir)
	if hit_variant is Vector3:
		var hit: Vector3 = hit_variant
		var look_dir: Vector3 = hit - global_position
		look_dir.y = 0.0
		if look_dir.length_squared() > 0.01:
			aim_pivot.look_at(global_position + look_dir.normalized(), Vector3.UP)


func _can_dodge() -> bool:
	return _dodge_cooldown_left <= 0.0 and _dodge_time_left <= 0.0


func _start_dodge() -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if input_dir == Vector2.ZERO:
		_dodge_direction = -aim_pivot.global_transform.basis.z
	else:
		if _camera:
			var cam_basis := _camera.global_transform.basis
			var forward := Vector3(cam_basis.z.x, 0.0, cam_basis.z.z).normalized()
			var right := Vector3(cam_basis.x.x, 0.0, cam_basis.x.z).normalized()
			_dodge_direction = (forward * input_dir.y + right * input_dir.x).normalized()
		else:
			_dodge_direction = Vector3(input_dir.x, 0.0, input_dir.y).normalized()
	_dodge_direction.y = 0.0
	_dodge_time_left = dodge_duration
	_dodge_cooldown_left = dodge_cooldown
	_is_invincible = true


func _try_shoot() -> void:
	if _fire_cooldown_left > 0.0:
		return
	if GameManager.phase == GameManager.Phase.DEFEAT or GameManager.phase == GameManager.Phase.VICTORY:
		return
	_fire_cooldown_left = fire_cooldown
	var bullet := BULLET_SCENE.instantiate()
	get_tree().current_scene.add_child(bullet)
	bullet.global_transform = muzzle.global_transform


func _try_interact() -> void:
	if GameManager.phase != GameManager.Phase.EXPLORATION:
		return
	for body in interact_area.get_overlapping_bodies():
		if body.is_in_group("loot"):
			body.collect()
			return
	for area in interact_area.get_overlapping_areas():
		if area.is_in_group("loot"):
			area.collect()
			return


func take_hit(damage: float) -> void:
	if _is_invincible:
		return
	GameManager.take_damage(damage)
