class_name ChaseState
extends State

func update(_delta: float) -> void:
	if agent.player.is_hidden:
		get_parent().transition_to("Patrol")
		return
	if not agent.can_see_player() and agent.distance_to_player() > agent.sight_radius * 1.4:
		get_parent().transition_to("Patrol")
		return
	if agent.distance_to_player() < 80.0:
		get_parent().transition_to("Flee")

func physics_update(delta: float) -> void:
	if not is_instance_valid(agent.player):
		return
	agent.set_navigation_target(agent.player.global_position)
	agent.current_speed_multiplier = agent.fuzzy.compute(
		agent.distance_to_player(), agent.energy
	)
	agent.move_along_path(delta, agent.current_speed_multiplier)
	agent.energy = max(0.0, agent.energy - 0.08 * agent.current_speed_multiplier * delta)
