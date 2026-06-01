extends Area3D

@export var coal_amount: int = 1

@onready var mesh: MeshInstance3D = $MeshInstance3D
@onready var label: Label3D = $Label3D


func _ready() -> void:
	add_to_group("loot")
	label.text = "[F] 煤炭"


func collect() -> void:
	GameManager.add_coal(coal_amount)
	queue_free()
