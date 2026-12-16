extends Node



@onready var spawner = get_tree().get_first_node_in_group("spawner")




const ENEMY_SCENES: Array[PackedScene] = [
	preload("res://Scenes/Enemy.tscn"),
	preload("res://Scenes/Fe enemy.tscn"),
]



var spawning := false
var generation: int = 0
@export var max_generation: int = 2

var player_deffault_health:int = 3
var health : int = 3
var timer : float = 0.0



func _ready() -> void:
	timer = 0
	GameState.start_spawn_loop()

func _physics_process(delta: float) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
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

func set_timer(delta: float) -> String:
	timer += delta
	var tenths := int(timer * 10) % 10
	return "%02d:%02d.%d" % [int(timer / 60), int(timer) % 60, tenths]

func start_spawn_loop(interval: float = 5.0, min_count: int = 1, max_count: int = 1, max_generation: int = 2) -> void:
	if spawning:
		return
	spawning = true
	while spawning:
		await get_tree().create_timer(interval).timeout
		if no_enemies():
			spawn_if_none()
		else:
			spawn_random_enemy(0, min_count, max_count, max_generation)

# true if no living node in group Enemys
func no_enemies() -> bool:
	for e in get_tree().get_nodes_in_group("Enemys"):
		if not e.is_queued_for_deletion():
			return false
	return true

# if no enemy, spawn one random scene from ENEMY_SCENES
func spawn_if_none() -> void:
	if not no_enemies():
		return
	var spawner = get_tree().get_first_node_in_group("spawner")
	if spawner == null:
		return
	spawner.fallback_scenes = ENEMY_SCENES.duplicate()
	spawner.spawn_random(1, 1, spawner.global_position, 1)
