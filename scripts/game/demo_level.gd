extends Node3D

const COAL_SCENE := preload("res://scenes/pickups/coal.tscn")
const ZOMBIE_SCENE := preload("res://scenes/enemies/zombie.tscn")

@export var coal_positions: Array[Vector3] = [
	Vector3(12, 0.5, 8),
	Vector3(-14, 0.5, 6),
	Vector3(10, 0.5, -12),
	Vector3(-8, 0.5, -14),
	Vector3(16, 0.5, -4),
]

@export var patrol_zombie_positions: Array[Vector3] = [
	Vector3(6, 0.5, 10),
	Vector3(-10, 0.5, -8),
]

@onready var wave_manager: Node = $WaveManager
@onready var player: CharacterBody3D = $Player
@onready var camera: Camera3D = $GameCamera
@onready var exploration_root: Node3D = $ExplorationRoot

var _exploration_spawned: bool = false


func _ready() -> void:
	GameManager.reset_run()
	player.set_camera(camera)
	GameManager.wave_ended.connect(_on_wave_ended)
	GameManager.player_died.connect(_on_player_died)
	wave_manager.start_wave()


func _on_wave_ended() -> void:
	if _exploration_spawned:
		return
	_exploration_spawned = true
	_spawn_exploration_content()


func _spawn_exploration_content() -> void:
	for pos in coal_positions:
		var coal := COAL_SCENE.instantiate()
		exploration_root.add_child(coal)
		coal.global_position = pos
	for pos in patrol_zombie_positions:
		var zombie := ZOMBIE_SCENE.instantiate()
		exploration_root.add_child(zombie)
		zombie.global_position = pos
		zombie.patrol = true


func _on_player_died() -> void:
	player.set_physics_process(false)
