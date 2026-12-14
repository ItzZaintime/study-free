extends Node



@onready var spawner = get_tree().get_first_node_in_group("spawner")



var player_deffault_health:int = 3
var health:int = 3

func reset():
	health = player_deffault_health


func EDIT_HEALTH(D):
	health += D
func spawn_random_enemy():
	if spawner:
		spawner.spawn_random()
