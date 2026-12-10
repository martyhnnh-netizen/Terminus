extends Node
class_name StateMachine

var current_state: State = null
var states:Dictionary = {} #creates an empty dictionary

func _ready() -> void:
	for child in get_children(): #returns a lift of all nodes that are children in the statemachine
		if child is State: #if child is in the custom class called "State" 
			states[child.name] = child #add the state to the empty dictonary from above
			child.state_machine = self #creates a node reference for later
	
	if states.size() > 0:
		_change_state(states.keys()[0])

func _change_state(state_name:String) -> void:
	if not states.has(state_name):  #if there isnt a state name what you declared
		push_warning("No state name %s found" % state_name) #prints this message
		return
	
	var new_state = states[state_name]
	
	if current_state != null:  #if current state is not a state
		current_state._exit(new_state)  #calls exit from that state
	
#setting the opposite calls the enter of the new state
	var previous = current_state
	current_state = new_state
	current_state._enter(previous)

#the next functions make it so only the current physics and inputs update
func _physics_process(delta: float) -> void:
	if current_state:
		current_state._physics_update(delta)

func _unhandled_input(event: InputEvent) -> void:
	if current_state:
		current_state._handle_input(event)
