extends Node3D

@onready var mesh : MeshInstance3D = $StaticBody3D/MeshInstance3D
@export var player : CharacterBody3D 

var health = 50
var move_speed = 2.0

var damageable = true
var material
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	material = mesh.get_active_material(0).duplicate()
	mesh.set_surface_override_material(0, material)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if health <= 0:
		queue_free()

func _physics_process(delta: float) -> void:
	global_position = global_position.move_toward(player.global_position, move_speed * delta)

func _damage(damage: float) -> void:
	if damageable:
		health -= damage
		material.albedo_color = Color.RED
		mesh.set_surface_override_material(0, material)
	print("Damaged! Health: ", health)
	damageable = false
	await get_tree().create_timer(1.0).timeout
	damageable = true
	mesh.set_surface_override_material(0, null)
