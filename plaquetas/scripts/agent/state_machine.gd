class_name StateMachine
extends Node

var current_state: State
var states: Dictionary = {}
var agent: Agent

func setup(p_agent: Agent) -> void:
	agent = p_agent
	for child in get_children():
		if child is State:
			states[child.name] = child
			child.agent = agent

func transition_to(state_name: String) -> void:
	if not states.has(state_name):
		push_error("Estado não encontrado: " + state_name)
		return
	if current_state:
		current_state.exit()
	current_state = states[state_name]
	current_state.enter()

func update(delta: float) -> void:
	if current_state:
		current_state.update(delta)

func physics_update(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)
