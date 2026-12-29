extends CharacterBody3D

@onready var neck_pivot : Node3D = $NeckPivot
@onready var player_camera : Camera3D = $NeckPivot/PlayerCamera
@onready var item_camera : Camera3D = $SubViewportContainer/SubViewport/ItemCamera
@onready var player_collision : CollisionShape3D = $PlayerCollision
@onready var equipment_manager: Node = $NeckPivot/EquipmentManager
@onready var stats_manager: Node = $StatsManager
@onready var left_hand_mirror: Node3D = $NeckPivot/PlayerCamera/HandPivot/LeftHandMirror
@onready var sub_viewport_container : SubViewportContainer = $SubViewportContainer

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
var sprint_speed = walk_speed * 2.0
var crouch_speed = walk_speed * 0.5
var base_speed = 0.0

var is_sprinting = false

# Headbob
@export var headbob_frequency = 2.5
@export var headbob_amplitude = 0.025
var headbob_time = 0.0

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

func _ready() -> void:
	# Initialize Crouching Raycasts
	crouch_casts = [crouch_cast1, crouch_cast2, crouch_cast3, crouch_cast4, crouch_cast5]
	
	# Initialize Node Positions for bobbing
	camera_position = player_camera.position
	
	# Initialize Default Speed
	base_speed = walk_speed
	
	# Initialize Player Height
	player_collision.shape.height = player_height
	
	# Capture Mouse
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	left_hand_mirror.scale.x = -1
	
func _process(delta: float) -> void:
	if stats_manager.is_dead:
		return
	_handle_mouse_camera_movement(delta)
	_sync_item_camera()

func _input(event: InputEvent) -> void:
	if stats_manager.is_dead:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_handle_mouse_movement(event)
	if event.is_action_pressed("key_lmouse") and not event.is_echo():
		equipment_manager._primary_pressed()

	if event.is_action_released("key_lmouse"):
		equipment_manager._primary_released()

	if event.is_action_pressed("key_rmouse") and not event.is_echo():
		equipment_manager._secondary_pressed()

	if event.is_action_released("key_rmouse"):
		equipment_manager._secondary_released()


func _unhandled_input(event: InputEvent) -> void:
	_handle_player_inputs(event)

func _physics_process(delta: float) -> void:
	if stats_manager.is_dead:
		return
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
		velocity.x = direction.x * base_speed
		velocity.z = direction.z * base_speed
	else:
		velocity.x = move_toward(velocity.x, 0, base_speed)
		velocity.z = move_toward(velocity.z, 0, base_speed)

	move_and_slide()
	
func _handle_bobbing(delta: float):
	var headbob_position = Vector3.ZERO
	headbob_time += delta * velocity.length() * float(is_on_floor())
	headbob_position.y = sin(headbob_time * headbob_frequency) * headbob_amplitude
	headbob_position.x = cos(headbob_time * headbob_frequency / 2) * headbob_amplitude
	
	player_camera.transform.origin = headbob_position + camera_position

func _handle_player_inputs(event: InputEvent):
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if Input.is_action_just_pressed("key_escape"):
			Globals.pause()
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		if Input.is_action_just_pressed("key_lmouse"):
			Globals.unpause()
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			
	if Input.is_action_just_pressed("ui_end"):
		_toggle_subviewport_camera()

func take_hit(damage: float):
	if stats_manager.is_invincible:
		return
	if equipment_manager._try_block():
		print("Blocked")
		return
	
	stats_manager._take_damage(damage)

# Debug
func _toggle_subviewport_camera():
	sub_viewport_container.visible = !sub_viewport_container.visible
