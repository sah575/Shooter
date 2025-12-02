extends Node
class_name StateMachine

@export var initial_state: State

var current_state: State
var states: Dictionary = {}

func _ready() -> void:
	if !multiplayer.is_server(): return
	for child in get_children():
		if child is State:
			states[child.name.to_lower()] = child
			child._transitioned.connect(on_child_transitioned)
	if initial_state:
		initial_state.enter()
		current_state = initial_state

func _process(delta: float) -> void:
	if !multiplayer.is_server(): return
	if current_state:
		current_state.update(delta)

func _physics_process(delta: float) -> void:
	if !multiplayer.is_server(): return
	if current_state:
		current_state.physics_update(delta)

func on_child_transitioned(state: State, new_state_name: String):
	if state != current_state:
		return
	
	var new_state: State = states.get(new_state_name.to_lower())
	if !new_state:
		return
	
	if current_state:
		current_state.exit()
	
	new_state.enter()
	
	current_state = new_state
	
