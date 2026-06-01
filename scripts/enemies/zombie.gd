extends CharacterBody3D

@export var move_speed: float = 2.8
@export var damage: float = 12.0
@export var max_health: float = 40.0
@export var attack_cooldown: float = 1.0
@export var patrol: bool = false
@export var patrol_radius: float = 6.0

@onready var hit_area: Area3D = $HitArea

var health: float
var _attack_timer: float = 0.0
var _patrol_origin: Vector3
var _patrol_target: Vector3
var _patrol_wait: float = 0.0


func _ready() -> void:
	health = max_health
	add_to_group("enemies")
	_patrol_origin = global_position
	_pick_patrol_target()
	if not patrol:
		GameManager.register_zombie_spawned()


func _physics_process(delta: float) -> void:
	if GameManager.phase == GameManager.Phase.DEFEAT or GameManager.phase == GameManager.Phase.VICTORY:
		return
	_attack_timer = maxf(_attack_timer - delta, 0.0)
	_apply_gravity(delta)
	_chase_or_patrol(delta)
	move_and_slide()


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = 0.0


func _chase_or_patrol(delta: float) -> void:
	var target := _find_target()
	if target:
		var dir := (target.global_position - global_position)
		dir.y = 0.0
		if dir.length_squared() > 0.01:
			dir = dir.normalized()
			velocity.x = dir.x * move_speed
			velocity.z = dir.z * move_speed
			look_at(global_position + dir, Vector3.UP)
		return

	if patrol:
		_patrol(delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)


func _patrol(delta: float) -> void:
	if _patrol_wait > 0.0:
		_patrol_wait -= delta
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)
		return
	var to_target := _patrol_target - global_position
	to_target.y = 0.0
	if to_target.length() < 0.5:
		_patrol_wait = randf_range(1.0, 2.5)
		_pick_patrol_target()
		return
	to_target = to_target.normalized()
	velocity.x = to_target.x * move_speed * 0.6
	velocity.z = to_target.z * move_speed * 0.6
	look_at(global_position + to_target, Vector3.UP)


func _pick_patrol_target() -> void:
	var offset := Vector3(
		randf_range(-patrol_radius, patrol_radius),
		0.0,
		randf_range(-patrol_radius, patrol_radius)
	)
	_patrol_target = _patrol_origin + offset


func _find_target() -> Node3D:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if not player:
		return null
	var dist := global_position.distance_to(player.global_position)
	if patrol and GameManager.phase == GameManager.Phase.EXPLORATION:
		return player if dist < 10.0 else null
	return player


func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0.0:
		die()


func die() -> void:
	if not patrol:
		GameManager.register_zombie_killed()
	queue_free()


func _on_hit_area_body_entered(body: Node3D) -> void:
	if _attack_timer > 0.0:
		return
	if body.is_in_group("player"):
		body.take_hit(damage)
		_attack_timer = attack_cooldown
