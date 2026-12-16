extends CharacterBody2D



@onready var attack_area: Area2D = $"Attacking Area"



@export_category("General")
@export var default_x_scale : float = 1.0
@export var default_y_scale : float = 1.0
@export var invert_x_scale : float = -1.0
@export var invert_y_scale : float = -1.0
var looking_right : bool = true
var on_floor:bool = false

@export_category("Health and Death")
@export var health_deffault_amount:int = 3
@export var damage:int = 1
var health:int = health_deffault_amount

@export_category("Attack")
@export var enemy_damage:int = -1
var is_attacking:bool = false

@export_category("Movement")
@export var walk_speed : float = 100.0
@export var run_speed : float = 200.0
@export_range(0,1) var deceleration : float = 0.1
@export_range(0,1) var acceleration : float = 0.1
var is_walking:bool = false

@export_category("Jump")
@export var jump_force : float = -400.0
@export_range(0,1) var decelerate_on_jump_release : float = 0.5
@export var jump_deffault_amount : int = 1
@export var wall_jump_push : float = 300.0
@export var wall_jump_lock_time : float = 0.15
var jumps_left : int = jump_deffault_amount
var wall_jump_timer : float = 0.0

@export_category("Dash")
@export var dash_speed : float = 1000.0
@export var dash_max_destance : float = 70.0
@export var dash_curve :Curve
@export var dash_cooldown : float = 0.00001
@export var dash_deffault_amount : int = 1
var is_dashing : bool = false
var dash_start_position = 0
var dash_direction = 0
var dash_timer = 0
var dashs_left : int = dash_deffault_amount

@export_category("Wall Sliding")
@export var gravity = 50.0
@export var wall_slide_speed = 1.0

@export_category("Knockback")
@export var knockback_force : float = 400.0
@export var knockback_up : float = -250.0
@export var knockback_time : float = 0.2
var knockback_timer : float = 0.0



func _ready() -> void:
	GameState.health = GameState.player_deffault_health

func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("Left", "Right")

	RELOADER()
	GRAVITY(delta)

	if knockback_timer > 0.0:
		knockback_timer -= delta
		# no MOVEMENT, no DASH, no FLIP. Player fly free.
	else:
		if not is_attacking:
			MOVEMENT(delta, direction)
			DASH(delta, direction)

		FLIP()

	DEATH_HANDELING()
	ENEMY_TRAKING()
	ANIMATIONS()

	move_and_slide()



func ANIMATIONS():
	if velocity.x == 0 and not is_attacking and not is_dashing:
		$"Player Shape".play("IDEL")
	if velocity.x > 0 or velocity.x < 0 and not is_attacking and not is_walking and not is_dashing:
		if not is_attacking:
			$"Player Shape".play("RUN")

	if not is_attacking:
		$"Sword".visible = false
	else:
		$"Sword".visible = true

	if Input.is_action_just_pressed("Attack"):
		pass

	if is_dashing:
		$"Player Shape".play("DASH")


	if is_on_wall() and not is_on_floor() and velocity.y > 0:
		$"Player Shape".play("WallSlide")

	if GameState.health == 1:
		$CanvasLayer/Control/Health.play("1hp")
	elif GameState.health == 2:
		$CanvasLayer/Control/Health.play("2hp")
	elif GameState.health == 3:
		$CanvasLayer/Control/Health.play("3hp")

func FLIP_HANDELING():
	if velocity.x > 0:
		looking_right = true
	elif velocity.x < 0:
		looking_right = false

func FLIP():
	if velocity.x > 0.0:
		scale.x = scale.y * 1
	elif velocity.x < 0.0:
		scale.x = scale.y * -1

func RELOADER():
	if is_on_floor() or is_on_wall():
		jumps_left = jump_deffault_amount
		dashs_left = dash_deffault_amount

func GRAVITY(D):
	if not is_on_floor():
		velocity += get_gravity() * D
	if is_on_wall() and not is_on_floor() and velocity.y > 0:
		velocity.y = gravity * wall_slide_speed

func MOVEMENT(D, D2):
	# Movement
	if Input.is_action_just_pressed("Jump") and jumps_left > 0 and (is_on_floor() or (is_on_floor() and is_on_wall() or is_on_wall())):
		jumps_left -= 1
		velocity.y = jump_force
		if is_on_wall() and not is_on_floor():
			velocity.x = get_wall_normal().x * wall_jump_push
			wall_jump_timer = wall_jump_lock_time
	
	if Input.is_action_just_released("Jump") and velocity.y < 0:
		velocity.y *= decelerate_on_jump_release


	var speed
	if not is_walking:
		speed = run_speed
	elif is_walking:
		speed = walk_speed

# Get the input direction and handle the movement/deceleration.
	
	if wall_jump_timer > 0:
		wall_jump_timer -= D
		velocity.x = move_toward(velocity.x, 0, speed * deceleration)
	if D2:
		velocity.x = move_toward(velocity.x, D2 * speed, speed * acceleration)
	else:
		velocity.x = move_toward(velocity.x, 0, speed * deceleration)

	if velocity.x > 0 and not Input.is_action_just_pressed("Left") and Input.is_action_just_pressed("Right"):
		velocity.x = -1.0
	if velocity.x < 0 and not Input.is_action_just_pressed("Right") and Input.is_action_just_pressed("Left"):
		velocity.x = 1.0

func DASH(D, D2):
	#reducing the dash timer
	if dash_timer > 0:
		dash_timer -= D

	#dash activation
	if Input.is_action_just_pressed("Dash") and D2 and not is_dashing and dashs_left > 0:
		is_dashing = true
		dashs_left -= 1
		dash_start_position = position.x
		dash_direction = D2
		dash_timer = dash_cooldown

	#performe actual dash
	if is_dashing:
		var current_distance = abs(position.x - dash_start_position)
		if current_distance >= dash_max_destance or is_on_wall():
			is_dashing = false
		else:
			velocity.x = dash_direction * dash_speed * dash_curve.sample(current_distance / dash_max_destance)
			velocity.y = 0

func DAMAGE(from_pos: Vector2 = Vector2.ZERO):
	health -= damage
	# enemy on right -> push left. enemy on left -> push right
	var dir : float = sign(global_position.x - from_pos.x)
	if dir == 0:
		dir = 1.0
	velocity = Vector2(dir * knockback_force, knockback_up)
	knockback_timer = knockback_time
	is_dashing = false

func DEATH_HANDELING():
	if health <= 0:
		DEATH()

func DEATH():
	GameState.timer = 0.0
	is_attacking = true
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

func ENEMY_TRAKING():
	if Input.is_action_just_pressed("Attack") and not is_dashing and not is_attacking:
		$Sword.play("SWORD HIT")
		is_attacking = true
		velocity.x = 0.0
		await get_tree().create_timer(0.2).timeout
		is_attacking = false
		for body in $"Attack Area".get_overlapping_bodies():
			if body.is_in_group("Enemys"):
				body.DAMAGE(enemy_damage)
