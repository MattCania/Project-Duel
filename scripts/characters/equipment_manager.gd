extends Node

@onready var player_rhand: Node3D = $"../PlayerCamera/HandPivot/RightHand"
@onready var player_lhand: Node3D = $"../PlayerCamera/HandPivot/LeftHandMirror/LeftHand"

var rhands_position : Vector3
var lhands_position : Vector3

# Equipments
@export var right_hand_slot : PackedScene
@export var left_hand_slot : PackedScene

var right_hand_item : Node3D
var left_hand_item : Node3D

var is_lequipped = false
var is_requipped = false

func _ready() -> void:
	rhands_position = player_rhand.position
	lhands_position = player_lhand.position
	# Initialize default hand objects
	if right_hand_slot:
		right_hand_item = right_hand_slot.instantiate()
		player_rhand.add_child(right_hand_item)
	if left_hand_slot:
		left_hand_item = left_hand_slot.instantiate()
		player_lhand.add_child(left_hand_item)
	
func _primary_pressed():
	if right_hand_item:
		right_hand_item.primary_pressed()
	elif left_hand_item:
		left_hand_item.primary_pressed()
	
func _primary_released():
	if right_hand_item:
		right_hand_item.primary_released()
	elif left_hand_item:
		left_hand_item.primary_released()

func _secondary_pressed():
	if right_hand_item:
		right_hand_item.secondary_pressed()
	elif left_hand_item:
		left_hand_item.secondary_pressed()

func _secondary_released():
	if right_hand_item:
		right_hand_item.secondary_released()
	elif left_hand_item:
		left_hand_item.secondary_released()

func _try_block():
	if right_hand_item:
		if right_hand_item.is_blocking:
			right_hand_item._block_attack()
			return true
	if left_hand_item:
		if left_hand_item.is_blocking:
			left_hand_item._block_attack()
			return true
	return false
