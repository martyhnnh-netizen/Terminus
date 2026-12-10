extends ColorRect

@export var player: CharacterBody2D

@export var shadow_viewport: SubViewport

@export_group("Battery Settings")
@export var max_battery: float = 100.0
@export var drain_per_second: float = 2.5
@export var recharge_per_second: float = 0.0 # Set > 0 if battery regenerates when off
@export var switch_speed: float = 12.0       # How fast the beam turns on/off


var is_on: bool = true:
	set(value):
		is_on = value
		light_beam_collision.set_deferred("disabled", !is_on)
var current_battery: float
var current_power: float = 1.0

@onready var mat: ShaderMaterial = material
@onready var light_beam: Area2D = %LightBeam
@onready var light_beam_collision: CollisionPolygon2D = %LightBeamCollision

var CurrentDirection: Vector2

func _ready() -> void:
	await get_tree().process_frame
	shadow_viewport = owner.shadow_viewport
	if shadow_viewport:
		mat.set_shader_parameter("shadow_mask_tex", shadow_viewport.get_texture())
		mat.set_shader_parameter("use_wall_occlusion", true)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	current_battery = max_battery

#region Wait for the rendering serve to process before beginning
	if shadow_viewport:
		await RenderingServer.frame_post_draw
		var tex: Texture = shadow_viewport.get_texture()
		if mat:
			mat.set_shader_parameter("light_pos", Vector2(0.5, 0.5))
			mat.set_shader_parameter("shadow_mask_tex", tex)
			mat.set_shader_parameter("use_wall_occlusion", true)
#region


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ToggleFlashlight"):
		_toggle_flashlight()


func _process(delta: float) -> void:
	if not player or not mat: #We don't want to advance if something isn't ready
		return

#region 1. Aim toward mouse cursor
	var screen_center: Vector2 = get_viewport().get_visible_rect().size * 0.5
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var dir: Vector2 = screen_center.direction_to(mouse_pos)
	CurrentDirection = CurrentDirection.move_toward(dir, delta * 10.0)
	mat.set_shader_parameter("flashlight_dir", CurrentDirection)
	light_beam.rotation = lerp_angle(light_beam.rotation, CurrentDirection.angle() + PI/2, delta * 25.0)
#endregion


#region 2. Drain or recharge battery
	if is_on and current_battery > 0.0:
		current_battery = maxf(0.0, current_battery - drain_per_second * delta)
		if current_battery <= 0.0:
			is_on = false
	elif not is_on and recharge_per_second > 0.0:
		current_battery = minf(max_battery, current_battery + recharge_per_second * delta)
#endregion


#region 3. Smoothly fade beam on/off & update shader battery ratio
	var target_power: float = 1.0 if (is_on and current_battery > 0.0) else 0.0
	current_power = move_toward(current_power, target_power, switch_speed * delta)

	mat.set_shader_parameter("flashlight_power", current_power)
	mat.set_shader_parameter("battery_level", current_battery / max_battery)
#endregion


#region If the battery isn't dead, allows flashlight to be toggled
func _toggle_flashlight() -> void:
	if current_battery > 0.0:
		is_on = !is_on
#endregion


#region Can be used to increase/decrease battery with items or affects
func _add_battery(amount: float) -> void:
	current_battery = clampf(current_battery + amount, 0.0, max_battery)
#endregion
