extends Node

const ZOMBIE_SCENE := preload("res://scenes/enemies/zombie.tscn")

@export var zombies_per_wave: int = 6
@export var spawn_delay: float = 0.8

@onready var spawn_points: Node3D = $"../SpawnPoints"

var _spawning: bool = false


func start_wave() -> void:
	if _spawning:
		return
	_spawning = true
	GameManager.start_wave(1)
	await _spawn_wave()
	_spawning = false


func _spawn_wave() -> void:
	var markers := spawn_points.get_children()
	if markers.is_empty():
		push_warning("No spawn points configured")
		return
	for i in zombies_per_wave:
		var marker: Node3D = markers[i % markers.size()]
		var zombie := ZOMBIE_SCENE.instantiate()
		zombie.global_position = marker.global_position
		get_tree().current_scene.add_child(zombie)
		await get_tree().create_timer(spawn_delay).timeout
