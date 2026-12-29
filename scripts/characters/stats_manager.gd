extends Node

@onready var health_bar: ProgressBar = $"../UI/Control/HealthBar"
@onready var mana_bar: ProgressBar = $"../UI/Control/ManaBar"
@onready var death_overlay : ColorRect = $"../UI/Control/DeathOverlay"

# Player Stats

var default_health_points = 100.0
var default_mana_points = 0.0

var health_points = 100.0
var mana_points = 0.0

var target_health_points = 0.0

var is_invincible = false
var is_dead = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	target_health_points = health_points
	
	health_bar.max_value = default_health_points
	mana_bar.max_value = default_mana_points
	health_bar.value = default_health_points
	mana_bar.value = default_mana_points
	
	death_overlay.color.a = 0.0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if is_dead:
		death_overlay.color.a = move_toward(death_overlay.color.a, 0.5, delta * 2.0)
	health_points = lerp(health_points, target_health_points, delta * 2.0)

func _take_damage(amount: float):
	if is_invincible:
		return
		
	target_health_points = target_health_points - amount
	_trigger_invincibility()
	
	if target_health_points <= 0:
		is_dead = true
		_trigger_death()

	health_bar.value = target_health_points
	_start_invincibility_timer()

func _trigger_invincibility():
	is_invincible = true

func _start_invincibility_timer():
	await get_tree().create_timer(1.0).timeout
	is_invincible = false

func _trigger_death():
	Globals.player_death()
