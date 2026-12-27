extends Node3D

@export var object : PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if object:
		var instance = object.instantiate()
		add_child(instance)
