extends SubViewport

@export var Player: CharacterBody2D
@export var ParentOccluders: Node2D

@onready var shadow_light: PointLight2D = %ShadowLight
@onready var white_background: ColorRect = $WhiteBackground

func _ready() -> void:
	process_priority = 100
#region Match the main windo size initally and whenever the window resizes
	var main_vp: Window = get_tree().root
	size = main_vp.get_visible_rect().size
	main_vp.size_changed.connect(func(): size = main_vp.get_visible_rect().size)
#endregion

#region
	if ParentOccluders:
		var clone: Node2D = ParentOccluders.duplicate()
		clone.set_script(null)
		add_child(clone)
#endregion


func _process(_delta: float) -> void:
	if not Player: return
#region Keep the Subviewport's camera and light locked to the player
	canvas_transform = get_tree().root.get_canvas_transform()
	shadow_light.global_position = Player.global_position
	white_background.global_position = Player.global_position + Vector2(-1000, -1000)
#endregion
