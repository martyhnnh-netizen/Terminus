extends CharacterBody2D

@export var Speed: float = 50

@onready var pathfinder: NavigationAgent2D = %Pathfinder

var Tolerance: float = 1.0

var player: CharacterBody2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")
	pathfinder.target_position = player.global_position


var StuckCount: int = 0
func _physics_process(_delta: float) -> void:
	if pathfinder.is_target_reached(): return
	var NextPos: Vector2 = pathfinder.get_next_path_position()
	velocity = global_position.direction_to(NextPos) * Speed

	if velocity == Vector2.ZERO: StuckCount += 1
	elif velocity != Vector2.ZERO and StuckCount > 0: StuckCount -= 1
	if StuckCount >= 10: pathfinder.target_position = global_position + Vector2(randf_range(-10, 10), randf_range(-10, 10)); print("Unstucking")

	move_and_slide()

func _on_path_calculate_cooldown_timeout() -> void:
	if global_position.distance_to(player.global_position) <= pathfinder.target_desired_distance: return
	pathfinder.target_position = player.global_position
