extends Area3D

@export var speed: float = 28.0
@export var damage: float = 25.0
@export var lifetime: float = 2.0

var _time_left: float


func _ready() -> void:
	_time_left = lifetime
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)


func _physics_process(delta: float) -> void:
	position += -global_transform.basis.z * speed * delta
	_time_left -= delta
	if _time_left <= 0.0:
		queue_free()


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("enemies"):
		body.take_damage(damage)
		queue_free()
	elif body is StaticBody3D:
		queue_free()


func _on_area_entered(area: Area3D) -> void:
	var parent := area.get_parent()
	if parent and parent.is_in_group("enemies"):
		parent.take_damage(damage)
		queue_free()
