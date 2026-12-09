class_name Agent
extends CharacterBody2D

@export var patrol_speed: float = 80.0
@export var sight_radius: float = 300.0
@export var waypoints: Array[Vector2] = []

@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D
@onready var state_machine: StateMachine = $StateMachine
@onready var fuzzy := FuzzyController.new()

var current_speed_multiplier: float = 1.0
var energy: float = 1.0
var player: Player = null
var wp_index: int = 0

func _ready() -> void:
	await get_tree().physics_frame
	nav_agent.path_desired_distance = 40.0
	nav_agent.target_desired_distance = 60.0
	nav_agent.avoidance_enabled = false
	player = get_tree().get_first_node_in_group("player") as Player
	state_machine.setup(self)
	state_machine.transition_to("Patrol")

func _physics_process(delta: float) -> void:
	state_machine.update(delta)
	state_machine.physics_update(delta)

func move_along_path(_delta: float, multiplier: float = 1.0) -> void:
	if nav_agent.is_navigation_finished():
		return
	var next := nav_agent.get_next_path_position()
	var direction := global_position.direction_to(next)
	velocity = direction * patrol_speed * multiplier
	move_and_slide()

func set_navigation_target(target: Vector2) -> void:
	nav_agent.target_position = target

func distance_to_player() -> float:
	if not is_instance_valid(player):
		return INF
	return global_position.distance_to(player.global_position)

func can_see_player() -> bool:
	if not is_instance_valid(player):
		return false
	if player.is_hidden:
		return false
	return distance_to_player() <= sight_radius
