extends Node2D

@export var spread: float = 100.0
# Used only if no enemy is in the "Enemys" group (so spawning never fails)
@export var fallback_scenes: Array[PackedScene] = []

# Spawns a random number of enemies between min_count and max_count.
# Each one is a separately picked random scene from enemies in the "Enemys" group.
func spawn_random(min_count: int = 1, max_count: int = 1, pos: Vector2 = global_position, generation: int = 0) -> void:
	var pool := _get_scene_pool()
	if pool.is_empty():
		push_warning("No enemies in group 'Enemys' and no fallback scenes")
		return
	var count := randi_range(min_count, max(min_count, max_count))
	for i in count:
		var offset := Vector2(randf_range(-spread, spread), 0)
		_spawn(pool.pick_random(), pos + offset, generation)

# Builds the list of scenes from the enemies that are alive right now
func _get_scene_pool() -> Array[PackedScene]:
	var pool: Array[PackedScene] = []
	var seen := {}
	for node in get_tree().get_nodes_in_group("Enemys"):
		var path: String = node.scene_file_path
		if path != "" and not seen.has(path):
			seen[path] = true
			pool.append(load(path))
	if pool.is_empty():
		pool.append_array(fallback_scenes)
	return pool

func _spawn(scene: PackedScene, pos: Vector2, generation: int) -> void:
	var instance = scene.instantiate()
	if "spawner" in instance:
		instance.spawner = self
	if "generation" in instance:
		instance.generation = generation
	_add_spawned.call_deferred(instance, pos)

func _add_spawned(instance: Node, pos: Vector2) -> void:
	get_tree().current_scene.add_child(instance)
	instance.global_position = pos
