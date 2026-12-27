extends CharacterBody3D

@onready var neck_pivot : Node3D = $NeckPivot
@onready var player_camera : Camera3D = $NeckPivot/PlayerCamera
@onready var item_camera : Camera3D = $SubViewportContainer/SubViewport/ItemCamera
@onready var player_collision : CollisionShape3D = $PlayerCollision
@onready var player_rhand : Node3D = $NeckPivot/PlayerCamera/RightHand
@onready var player_lhand : Node3D = $NeckPivot/PlayerCamera/LeftHandMirror/LeftHand

# Raycasts
@onready var crouch_cast1 : RayCast3D = $Casts/CrouchCast1
@onready var crouch_cast2 : RayCast3D = $Casts/CrouchCast2
@onready var crouch_cast3 : RayCast3D = $Casts/CrouchCast3
@onready var crouch_cast4 : RayCast3D = $Casts/CrouchCast4
@onready var crouch_cast5 : RayCast3D = $Casts/CrouchCast5

# Mouse
@export var mouse_sens_multiplier = 5.0
@export var mouse_smoothness = 15.0
var mouse_sensitivity = mouse_sens_multiplier * 0.01
var mouse_input := Vector2.ZERO
var mouse_target := Vector2.ZERO

# Movement
@export var walk_speed = 5.0
var sprint_speed = walk_speed * 1.5
var crouch_speed = walk_speed * 0.5
var base_speed = 0.0

var is_sprinting = false

# Headbob
@export var headbob_frequency = 2.5
@export var headbob_amplitude = 0.025
var headbob_time = 0.0

@export var handbob_frequency = 2.5
@export var handbob_amplitude = 0.035
@export var handbob_smoothing = 10.0

var handbob_time = 0.0
var rhands_position : Vector3
var lhands_position : Vector3

# Jump
@export var jump_velocity = 4.5

# Crouch
var is_crouching = false
var is_valid_uncrouch = true
var player_height = 2.0
var crouch_height = 1.25

# Env
var lerp_speed = 10.0
var crouch_casts : Array[RayCast3D] = []
var camera_position : Vector3

# Equipments
@export var right_hand_slot : PackedScene
@export var left_hand_slot : PackedScene


func _ready() -> void:
	# Initialize Crouching Raycasts
	crouch_casts = [crouch_cast1, crouch_cast2, crouch_cast3, crouch_cast4, crouch_cast5]
	
	# Initialize Node Positions for bobbing
	camera_position = player_camera.position
	rhands_position = player_rhand.position
	lhands_position = player_lhand.position
	
	# Initialize Default Speed
	base_speed = walk_speed
	
	# Initialize Player Height
	player_collision.shape.height = player_height
	
	# Capture Mouse
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	# Initialize default hand objects
	if right_hand_slot:
		var ritem_instance = right_hand_slot.instantiate()
		player_rhand.add_child(ritem_instance)
	if left_hand_slot:
		var litem_instance = left_hand_slot.instantiate()
		player_lhand.add_child(litem_instance)
	$NeckPivot/PlayerCamera/LeftHandMirror.scale.x = -1
	
func _process(delta: float) -> void:
	_handle_mouse_camera_movement(delta)
	_sync_item_camera()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_handle_mouse_movement(event)
	_handle_player_inputs(event)

func _physics_process(delta: float) -> void:

	# Sprint
	if Input.is_action_pressed("key_lshift") and not is_crouching:
		is_sprinting = true
	if Input.is_action_just_released("key_lshift"):
		is_sprinting = false

	# Crouch
	if Input.is_action_pressed("key_lctrl"):
		is_sprinting = false
		is_crouching = true
	if Input.is_action_just_released("key_lctrl"):
		is_crouching = false

	
	for crouch_cast in crouch_casts:
		crouch_cast.force_raycast_update()
		if crouch_cast.is_colliding():
			var collider = crouch_cast.get_collider()
			if collider.is_in_group("object"):
				is_valid_uncrouch = false
				break
		else: 
			is_valid_uncrouch = true

	if is_crouching: 
		player_collision.shape.height = move_toward(player_collision.shape.height, crouch_height, lerp_speed * delta)
	elif not is_crouching:
		if is_valid_uncrouch:
			player_collision.shape.height = move_toward(player_collision.shape.height, player_height, lerp_speed * delta)
			base_speed = walk_speed

	_handle_player_movement(delta)

func _handle_mouse_movement(event: InputEvent):
	mouse_target.x -= event.relative.x * mouse_sensitivity
	mouse_target.y -= event.relative.y * mouse_sensitivity

func _handle_mouse_camera_movement(delta: float):
	mouse_input = mouse_input.lerp(mouse_target, 1.0 - exp(-mouse_smoothness * delta))

	mouse_input.y = clamp(mouse_input.y, deg_to_rad(-45), deg_to_rad(60))
	
	neck_pivot.rotation.y = mouse_input.x

	player_camera.rotation.x = clamp(mouse_input.y, deg_to_rad(-45),deg_to_rad(60))

	mouse_target = mouse_input

func _sync_item_camera():
	# ItemCamera is inside a SubViewport, so it doesn't inherit the player's transform
	item_camera.global_transform = player_camera.global_transform
	
func _handle_player_movement(delta: float):
	
	if is_sprinting:
		base_speed = sprint_speed
	if is_crouching:
		base_speed = crouch_speed
	if not is_sprinting and not is_crouching: 
		base_speed = walk_speed
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("key_space") and is_on_floor():
		velocity.y = jump_velocity

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("key_a", "key_d", "key_w", "key_s")
	var direction := (neck_pivot.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:	
		_handle_bobbing(delta)
		_handle_hand_bobbing(delta)
		velocity.x = direction.x * base_speed
		velocity.z = direction.z * base_speed
	else:
		velocity.x = move_toward(velocity.x, 0, base_speed)
		velocity.z = move_toward(velocity.z, 0, base_speed)

	move_and_slide()
	
func _handle_player_inputs(event: InputEvent):
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if Input.is_action_just_pressed("key_escape"):
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		if Input.is_action_just_pressed("key_lmouse"):
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if Input.is_action_just_pressed("key_lmouse"):
		_handle_left_click()
	if Input.is_action_pressed("key_rmouse"):
		_handle_right_click()
	
func _handle_bobbing(delta: float):
	var headbob_position = Vector3.ZERO
	headbob_time += delta * velocity.length() * float(is_on_floor())
	headbob_position.y = sin(headbob_time * headbob_frequency) * headbob_amplitude
	headbob_position.x = cos(headbob_time * headbob_frequency / 2) * headbob_amplitude
	
	player_camera.transform.origin = headbob_position + camera_position

func _handle_hand_bobbing(delta: float):
	var handbobbing_position = Vector3.ZERO

	handbob_time += delta * velocity.length() * float(is_on_floor())

	handbobbing_position.y = sin(handbob_time * handbob_frequency) * handbob_amplitude
	handbobbing_position.x = cos(handbob_time * handbob_frequency / 2) * handbob_amplitude

	player_rhand.position = player_rhand.position.lerp(rhands_position + handbobbing_position, 1.0 - exp(-handbob_smoothing * delta))
	player_lhand.position = player_lhand.position.lerp(lhands_position + handbobbing_position, 1.0 - exp(-handbob_smoothing * delta))

func _handle_left_click():
	if player_rhand.get_child_count() > 0:
		var right_hand_tool = player_rhand.get_child(0)
		if right_hand_tool.has_method("_rmouse_use"):
			right_hand_tool._rmouse_use()
	
func _handle_right_click():
	if player_lhand.get_child_count() > 0:
		var left_hand_tool = player_lhand.get_child(0)
		if left_hand_tool.has_method("_lmouse_use"):
			left_hand_tool._lmouse_use()
