extends Node2D  # or Node3D, whatever your object is

# Assign scenes in the Inspector (drag .tscn files into the array)
@export var scenes: Array[PackedScene] = [
	preload("res://Scenes/Enemy.tscn")
]
@export var spread: float = 100.0

# Spawn a specific scene by index
func spawn_scene(index: int, pos: Vector2 = global_position) -> Node:
	if index < 0 or index >= scenes.size():
		push_warning("Scene index out of range")
		return null
	return _spawn(scenes[index], pos)

# Spawn a random scene from the list
func spawn_random(count: int = 1, pos: Vector2 = global_position, generation: int = 0) -> void:
	for i in count:
		var offset := Vector2(randf_range(-spread, spread), 0)
		var inst = _spawn(scenes.pick_random(), pos + offset)
		if inst and "generation" in inst:
			inst.generation = generation

func _spawn(scene: PackedScene, pos: Vector2) -> Node:
	var instance = scene.instantiate()
	instance.global_position = pos
	if "spawner" in instance:
		instance.spawner = self  # set before add_child so it's ready in _ready()
	get_tree().current_scene.add_child.call_deferred(instance)
	return instance
