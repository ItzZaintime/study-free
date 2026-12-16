extends Node


@onready var label_health: Label = $"../Player/CanvasLayer/Control/VBoxContainer/Health"
@onready var player : CharacterBody2D = $"../Player"
@onready var powder : CharacterBody2D = $"../Enemy"



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print(GameState.health)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	update_health_Label()
	pass

func update_health_Label():
	label_health.text = str(GameState.health)
	pass
