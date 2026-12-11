extends CharacterBody2D

@onready var PathFinder: NavigationAgent2D = %Pathfinder

var Speed: float = 50.0
var Direction: Vector2
var LastKnownPlayerPosition: Vector2

func _physics_process(_delta: float) -> void:
	if PathFinder.is_target_reached(): return
	var NextPosition: Vector2 = PathFinder.get_next_path_position()

	Direction = global_position.direction_to(NextPosition)
	velocity = Direction * Speed

	move_and_slide()
