class_name FleeState
extends State

var flee_timer: float = 0.0

func enter() -> void:
	flee_timer = 2.5
	if is_instance_valid(agent.player):
		var away_dir := agent.global_position - agent.player.global_position
		agent.set_navigation_target(agent.global_position + away_dir.normalized() * 300.0)

func update(delta: float) -> void:
	flee_timer -= delta
	if flee_timer <= 0.0:
		agent.energy = 1.0
		get_parent().transition_to("Patrol")

func physics_update(delta: float) -> void:
	agent.move_along_path(delta, 1.4)
