extends Node



var player_deffault_health:int = 3
var health:int = 3

func reset():
	health = player_deffault_health


func EDIT_HEALTH(D):
	health += D
