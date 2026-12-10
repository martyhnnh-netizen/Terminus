@tool
extends Area2D
class_name LineOfSight

@export_category("Line of Sight Variables")
@export var Debug: bool
@export var ViewAngle: float
@export var ViewLength: float
@export var ViewDirection: Vector2 = Vector2.UP

var HalfAngleRadians: float

func _ready() -> void:
	HalfAngleRadians = deg_to_rad(ViewAngle/2)


func _draw_view_cone() -> void:
	var LeftDirection = ViewDirection.rotated(-HalfAngleRadians) * ViewLength
	var RightDirection = ViewDirection.rotated(HalfAngleRadians) * ViewLength
