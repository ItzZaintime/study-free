extends CharacterBody2D

@onready var looking_area: Area2D = $"Looking Area"
@onready var attacking_area: Area2D = $"Attacking Area"
@onready var spawner = get_tree().get_first_node_in_group("spawner")




@export_category("Spawn")
var dead := false
var generation: int = 0
@export var max_generation: int = 2

@export_category("Movement")
@export var walk_speed:float = 30.0
@export var run_speed:float = 80.0
@export var stop_distance: float = 10.0
var speed:float = walk_speed
var direction: int = 1
var target: Node2D = null

@export_category("Damage and Health")
@export var health_deffault_amount = 2
@export var player_damage:int = -1
var health:int = health_deffault_amount


func _physics_process(delta: float) -> void:
	velocity += get_gravity() * delta
	print("Powder: ", health, " ", scale, velocity)
	TARGET_FINDING()
	MOVEMENT()
	DEATH_HANDELING()
	PLAYER_TRACKING()
	ANIMATIONS()
	FLIP()


func ANIMATIONS():
	if velocity.x == 0.0:
		$SHAPE.play("IDEL")
	if velocity.x > 0.0 or velocity.x < 0.0:
		$SHAPE.play("RUN and WALK")

func FLIP():
	if velocity.x < 0:
		scale.x = scale.y
	elif velocity.x > 0:
		scale.x = -1 * scale.y

func PLAYER_TRACKING():
	var player_found := false

	for body in looking_area.get_overlapping_bodies():
		if body == self:
			continue
		if body.is_in_group("Player"):
			target = body
			player_found = true
			break

	if not player_found:
		target = null

func TARGET_FINDING() -> void:
	if target != null:
		speed = run_speed
		var diff: float = target.global_position.x - global_position.x
		if absf(diff) > stop_distance:
			direction = int(sign(diff))
		else:
			speed = 0.0
	elif target == null:
		speed = walk_speed
		if is_on_wall():
			direction *= -1

func MOVEMENT() -> void:
	velocity.x = direction * speed
	move_and_slide()

func DAMAGE(PD):
	health += PD

func DEATH_HANDELING():
	if health <= 0:
		DEATH()

func DEATH():
	if dead:
		return
	dead = true
	GameState.spawn_random_enemy(generation, 1, 1, max_generation)

	queue_free()

func _on_attacking_area_body_entered(body: Node2D) -> void:
	var player = get_node("../Player")
	if body == player:
		player.DAMAGE(global_position)
		GameState.EDIT_HEALTH(player_damage)
