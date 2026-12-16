extends Node



@onready var spawner = get_tree().get_first_node_in_group("spawner")



var player_deffault_health:int = 3
var health : int = 3
var timer : float = 0

func _physics_process(delta: float) -> void:
	set_timer(delta)

func reset():
	health = player_deffault_health


func EDIT_HEALTH(D):
	health += D

func spawn_random_enemy(generation: int, min_count: int, max_count: int, max_generation: int) -> void:
	if generation >= max_generation:
		return
	var spawner = get_tree().get_first_node_in_group("spawner")
	if spawner:
		spawner.spawn_random(min_count, max_count, spawner.global_position, generation + 1)

func set_timer(D):
	timer += D
