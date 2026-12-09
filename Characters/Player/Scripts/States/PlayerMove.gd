extends State #Player Move State

var CurrentDirection: String

func _enter(_previous_state: State) -> void:
	if Input.is_action_pressed("down"): state_machine.anim_player.play(owner.HealthState + "MoveDown")
	elif Input.is_action_pressed("left"): state_machine.anim_player.play(owner.HealthState + "MoveLeft")
	elif Input.is_action_pressed("right"): state_machine.anim_player.play(owner.HealthState + "MoveRight")
	elif Input.is_action_pressed("up"): state_machine.anim_player.play(owner.HealthState + "MoveUp")


func _handle_input(event:InputEvent) -> void:
	if event.is_action_pressed("down"): state_machine.anim_player.play(owner.HealthState + "MoveDown"); CurrentDirection = "down"
	if event.is_action_pressed("left"): state_machine.anim_player.play(owner.HealthState + "MoveLeft"); CurrentDirection = "left"
	if event.is_action_pressed("right"): state_machine.anim_player.play(owner.HealthState + "MoveRight"); CurrentDirection = "right"
	if event.is_action_pressed("up"): state_machine.anim_player.play(owner.HealthState + "MoveUp"); CurrentDirection = "up"

	if CurrentDirection == "": return

	if event.is_action_released(CurrentDirection):
		if Input.is_action_pressed("down"): state_machine.anim_player.play(owner.HealthState + "MoveDown"); CurrentDirection = "down"
		elif Input.is_action_pressed("left"): state_machine.anim_player.play(owner.HealthState + "MoveLeft"); CurrentDirection = "left"
		elif Input.is_action_pressed("right"): state_machine.anim_player.play(owner.HealthState + "MoveRight"); CurrentDirection = "right"
		elif Input.is_action_pressed("up"): state_machine.anim_player.play(owner.HealthState + "MoveUp"); CurrentDirection = "up"



func _physics_update(_delta:float) -> void:
	var Direction: Vector2 = Input.get_vector("left", "right", "up", "down")
	var speed: float = owner.max_speed
#region Lowers speed depending on damage to legs
	if Direction:
		match owner.LeftLegHealth:
			"Injured":
				speed -= owner.max_speed * 0.25
			"Disabled":
				speed -= owner.max_speed * 0.5
		match owner.RightLegHealth:
			"Injured":
				speed -= owner.max_speed * 0.25
			"Disabled":
				speed -= owner.max_speed * 0.5
		if owner.LeftLegHealth == "Disabled" and owner.RightLegHealth == "Disabled": speed = owner.max_speed * 0.075 #So that the player can still move if both are disabled, preventing a softlock
#endregion
	else: state_machine._change_state("Idle")

	owner.velocity = Direction * speed
