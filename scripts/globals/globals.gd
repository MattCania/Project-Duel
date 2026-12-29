extends Node

var weapon_types = ["sword", "dagger", "saber", "katana", "axe", "hammer", "rapier", "bow", "crossbow", "thrown"]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func player_death():
	Engine.set_time_scale(0.1)
	await get_tree().create_timer(0.25).timeout
	Engine.set_time_scale(1.0)
	get_tree().reload_current_scene()

func pause():
	Engine.set_time_scale(0.0)

func unpause():
	Engine.set_time_scale(1.0)
	
