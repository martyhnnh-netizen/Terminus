extends CharacterBody2D




@onready var PathFinder: NavigationAgent2D = %Pathfinder
@onready var PlayerDetector: Area2D = %PlayerDetector

var Speed: float = 50.0

func _physics_process(delta: float) -> void:
	if PathFinder.is_target_reached(): return
	var NextPosition: Vector2 = PathFinder.get_next_path_position()

	var Direction: Vector2 = global_position.direction_to(NextPosition)
	velocity = Direction * Speed
	PlayerDetector.rotation = lerp_angle(PlayerDetector.rotation, velocity.angle() + PI/2 , 10 * delta)

	move_and_slide()
