extends Node3D

@onready var damage_collision : CollisionShape3D = $straight_sword/BladeCollision/DamageCollision
@onready var parry_collision : CollisionShape3D = $straight_sword/BladeAreaCollision/ParryCollision
@onready var animation_player : AnimationPlayer = $AnimationPlayer

@export var damage_amt = 10.0

var is_blocking = false
var is_blocking_attack = false
var is_attacking = false

var attack_animations = ["sword_attack_1", "sword_attack_2", "sword_attack_3", "sword_attack_4"]
var current_attack_anim

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func primary_pressed():
	if not is_blocking and not is_attacking:
		is_attacking = true
		_attack()

func primary_released():
	pass

func secondary_pressed():
	pass

func secondary_released():
	if is_blocking:
		animation_player.play("sword_unblock")
	
func _attack():
	current_attack_anim = attack_animations[randi_range(0, attack_animations.size() - 1)]
	if animation_player.current_animation == current_attack_anim:
		return

	animation_player.play(current_attack_anim)
	damage_collision.disabled = false

func _parry():
	parry_collision.disabled = false
	await get_tree().create_timer(0.1).timeout
	parry_collision.disabled = true

# On Finish
func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == current_attack_anim:
		damage_collision.disabled = true
		is_attacking = false
		current_attack_anim = null
# Damage
func _on_blade_collision_body_entered(body: Node3D) -> void:
	if body.is_in_group("entity") or body.is_in_group("enemy"):
		if body.get_parent().has_method("_damage"):
			body.get_parent()._damage(damage_amt)

func _on_blade_collision_area_entered(area: Area3D) -> void:
	if area.is_in_group("entity") or area.is_in_group("enemy"):
		if area.get_parent().has_method("_damage"):
			area.get_parent()._damage(damage_amt)
