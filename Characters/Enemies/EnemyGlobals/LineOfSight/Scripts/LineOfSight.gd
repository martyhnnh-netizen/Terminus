extends Area2D
class_name LineOfSight

@onready var TargetConfirmer: RayCast2D = $TargetConfirmer

@export_category("Line of Sight Variables")
@export var ViewAngle: float
@export var ViewLength: float
@export var ViewDirection: Vector2 = Vector2.UP

var HalfAngleRadians: float
var Target: Node2D

func _ready() -> void:
	HalfAngleRadians = deg_to_rad(ViewAngle/2)
	Target = get_tree().get_first_node_in_group("Player")


func _physics_process(delta: float) -> void:
	if not _is_in_cone(): return
	TargetConfirmer.target_position = to_local(Target.global_position)


func _is_in_cone() -> bool:
	var TargetPosition: Vector2 = to_local(Target.global_position)
	var AngleToTarget: float = ViewDirection.angle_to(TargetPosition)
	print(abs(AngleToTarget) <= HalfAngleRadians, global_position.distance_to(Target.global_position) <= ViewLength)

	return abs(AngleToTarget) <= HalfAngleRadians and global_position.distance_to(Target.global_position) <= ViewLength


func _has_line_of_sight() -> bool:
	TargetConfirmer
