extends Node3D

@onready var player_rhand : Node3D = $RightHand
@onready var player_lhand : Node3D = $LeftHandMirror/LeftHand
@onready var player : CharacterBody3D = $"../../../../Player"

@export var handbob_frequency = 2.5
@export var handbob_amplitude = 0.035
@export var handbob_smoothing = 10.0

var handbob_time = 0.0
var rhands_position : Vector3
var lhands_position : Vector3

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	rhands_position = player_rhand.position
	lhands_position = player_lhand.position

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	_handle_hand_bobbing(delta)

func _handle_hand_bobbing(delta: float):
	var handbobbing_position = Vector3.ZERO

	handbob_time += delta * player.velocity.length() * float(player.is_on_floor())

	handbobbing_position.y = sin(handbob_time * handbob_frequency) * handbob_amplitude
	handbobbing_position.x = cos(handbob_time * handbob_frequency / 2) * handbob_amplitude

	player_rhand.position = player_rhand.position.lerp(rhands_position + handbobbing_position, 1.0 - exp(-handbob_smoothing * delta))
	player_lhand.position = player_lhand.position.lerp(lhands_position + handbobbing_position, 1.0 - exp(-handbob_smoothing * delta))
