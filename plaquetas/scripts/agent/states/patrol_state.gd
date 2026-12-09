class_name PatrolState
extends State

func enter() -> void:
	agent.current_speed_multiplier = 1.0
	# Força o agente a sair de qualquer colisão antes de recalcular a rota
	_push_out_of_walls()
	agent.nav_agent.target_position = agent.global_position
	_next_waypoint()

func _push_out_of_walls() -> void:
	# Tenta mover o agente 5px em 8 direções até encontrar uma posição livre
	var directions := [
		Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT,
		Vector2(1, 1).normalized(), Vector2(-1, 1).normalized(),
		Vector2(1, -1).normalized(), Vector2(-1, -1).normalized(),
	]
	for dir in directions:
		var test_pos : Vector2 = agent.global_position + dir * 60.0
		if agent.test_move(agent.global_transform, dir * 60.0) == false:
			agent.global_position = test_pos
			return

func update(_delta: float) -> void:
	if agent.can_see_player():
		get_parent().transition_to("Chase")

func physics_update(delta: float) -> void:
	agent.move_along_path(delta, 1.0)
	if agent.nav_agent.is_navigation_finished():
		_next_waypoint()

func _next_waypoint() -> void:
	if agent.waypoints.is_empty():
		return
	agent.set_navigation_target(agent.waypoints[agent.wp_index])
	agent.wp_index = (agent.wp_index + 1) % agent.waypoints.size()
