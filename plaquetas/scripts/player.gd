class_name Player
extends CharacterBody2D

@export var speed: float = 200.0
@export var stealth_duration: float = 3.0
@export var stealth_cooldown_time: float = 5.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D

var is_hidden: bool = false
var stealth_timer: float = 0.0
var cooldown_timer: float = 0.0

const TEX_NORMAL := preload("res://assets/player_normal.webp")
const TEX_HIDDEN := preload("res://assets/player_hidden.png")

func _ready() -> void:
	add_to_group("player")
	sprite.texture = TEX_NORMAL
	sprite.modulate = Color(1, 1, 1, 1)
	collision.disabled = false

func _physics_process(delta: float) -> void:
	if is_hidden:
		velocity = Vector2.ZERO
		stealth_timer -= delta
		if stealth_timer <= 0.0:
			_exit_stealth()
		move_and_slide()
		return

	cooldown_timer = max(0.0, cooldown_timer - delta)
	var dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = dir * speed

	if Input.is_action_just_pressed("ui_accept") and cooldown_timer <= 0.0:
		_enter_stealth()

	move_and_slide()

func _enter_stealth() -> void:
	is_hidden = true
	stealth_timer = stealth_duration
	cooldown_timer = stealth_duration + stealth_cooldown_time
	sprite.texture = TEX_HIDDEN
	sprite.modulate = Color(0.7, 0.7, 1.0, 1.0)
	# set_deferred evita erro de "Can't change this state while flushing queries"
	collision.set_deferred("disabled", true)

func _exit_stealth() -> void:
	is_hidden = false
	stealth_timer = 0.0
	sprite.texture = TEX_NORMAL
	sprite.modulate = Color(1, 1, 1, 1)
	collision.set_deferred("disabled", false)
