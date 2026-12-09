extends Node2D

@onready var player: Player = get_node_or_null("Player") as Player
@onready var agent: Agent = get_node_or_null("Agent") as Agent
@onready var goal_area: Area2D = get_node_or_null("GoalArea")
@onready var hud_state: Label = get_node_or_null("HUD/StateLabel")
@onready var hud_energy: Label = get_node_or_null("HUD/EnergyLabel")
@onready var hud_speed: ProgressBar = get_node_or_null("HUD/SpeedBar")
@onready var hud_stealth: Label = get_node_or_null("HUD/StealthLabel")
@onready var hud_result: Label = get_node_or_null("HUD/ResultLabel")

var game_over: bool = false

func _ready() -> void:
	var ok := true

	if player == null:
		push_error("Player não encontrado como filho direto de Main (esperado: 'Player').")
		ok = false
	if agent == null:
		push_error("Agent não encontrado como filho direto de Main (esperado: 'Agent').")
		ok = false
	if goal_area == null:
		push_error("GoalArea não encontrado como filho direto de Main (esperado: 'GoalArea').")
		ok = false
	if hud_state == null:
		push_warning("HUD/StateLabel não encontrado.")
	if hud_energy == null:
		push_warning("HUD/EnergyLabel não encontrado.")
	if hud_speed == null:
		push_warning("HUD/SpeedBar não encontrado.")
	if hud_stealth == null:
		push_warning("HUD/StealthLabel não encontrado.")
	if hud_result == null:
		push_warning("HUD/ResultLabel não encontrado.")

	# Só conecta o sinal se o GoalArea existir
	if goal_area != null and not goal_area.body_entered.is_connected(_on_goal_reached):
		goal_area.body_entered.connect(_on_goal_reached)

	# Só esconde o ResultLabel se ele existir
	if hud_result != null:
		hud_result.visible = false

	if not ok:
		push_error("Corrija os nós faltantes acima antes de testar a vitória.")

func _process(_delta: float) -> void:
	if game_over:
		return
	if agent != null and player != null and not player.is_hidden:
		if player.global_position.distance_to(agent.global_position) < 100.0:
			_lose()
	if hud_state != null:
		hud_state.text = "Estado: %s" % agent.state_machine.current_state.name
	if hud_energy != null:
		hud_energy.text = "Energia do agente: %.0f%%" % (agent.energy * 100.0)
	if hud_speed != null:
		hud_speed.value = agent.current_speed_multiplier * 100.0

	if hud_stealth != null and player != null:
		if player.is_hidden:
			hud_stealth.text = "🟣 FURTIVO: %.1fs" % player.stealth_timer
		elif player.cooldown_timer > 0.0:
			hud_stealth.text = "⏳ Recarregando: %.1fs" % player.cooldown_timer
		else:
			hud_stealth.text = "🟢 Espaço = Furtivo"

func _on_goal_reached(body: Node) -> void:
	if body == player:
		_win()

func _win() -> void:
	if game_over:
		return
	game_over = true
	get_tree().paused = true
	if hud_result != null:
		hud_result.text = "🏆 VOCÊ GANHOU!"
		hud_result.visible = true
func _lose() -> void:
	game_over = true
	get_tree().paused = true
	if hud_result != null:
		hud_result.text = "💀 VOCÊ PERDEU!"
		hud_result.visible = true
