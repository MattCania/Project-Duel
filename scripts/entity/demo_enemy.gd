extends Node3D

@onready var mesh : MeshInstance3D = $StaticBody3D/MeshInstance3D
@export var player : CharacterBody3D 

var health = 50.0
var move_speed = 0.0

var damageable = true
var material

var player_bodies : Array[Node3D]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	material = mesh.get_active_material(0).duplicate()
	material.albedo_color = Color.CYAN
	mesh.set_surface_override_material(0, material)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if health <= 0:
		queue_free()

	for character in player_bodies:
		character.take_hit(10.0)

func _physics_process(delta: float) -> void:
	global_position = global_position.move_toward(player.global_position, move_speed * delta)

func _damage(damage: float) -> void:
	if not damageable:
		return

	damageable = false
	health -= damage

	material.albedo_color = Color.RED

	await get_tree().create_timer(1.0).timeout

	damageable = true
	material.albedo_color = Color.CYAN


func _on_damage_area_body_entered(body: Node3D) -> void:
	if body.is_in_group("character") or body.is_in_group("entity"):
		player_bodies.append(body)


func _on_damage_area_body_exited(body: Node3D) -> void:
	if body.is_in_group("character") or body.is_in_group("entity"):
		player_bodies.erase(body)
