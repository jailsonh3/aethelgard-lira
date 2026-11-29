extends CharacterBody2D

class_name Player

const SPEED := 160.0
const RUN_SPEED := 260.0
const JUMP_VELOCITY := -360.0
const COYOTE := 0.1
const JUMP_BUFFER := 0.1
const ATTACK_COOLDOWN := 0.3
const TIME_SLOW_COST := 30.0
const TIME_SLOW_DURATION := 4.0
const TIME_SLOW_COOLDOWN := 6.0

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var coyote_timer := 0.0
var jump_buffer_timer := 0.0
var attack_cooldown := 0.0
var time_slow_timer := 0.0
var time_slow_cooldown_timer := 0.0
var is_attacking := false
var is_hurt := false
var is_dead := false
var _is_jumping := false
var _modulate_temporal := false

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_hitbox: Area2D = $AttackHitbox

var current_state: String = "idle"

func _ready() -> void:
	add_to_group("player")
	attack_hitbox.monitoring = false
	attack_hitbox.monitorable = false

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	# Coyote time
	if not is_on_floor():
		coyote_timer -= delta
	else:
		coyote_timer = COYOTE

	# Jump buffer
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER
	else:
		jump_buffer_timer -= delta

	# Pulo
	if jump_buffer_timer > 0 and coyote_timer > 0:
		velocity.y = JUMP_VELOCITY
		jump_buffer_timer = 0
		_is_jumping = true

	# Gravidade
	if not is_on_floor():
		velocity.y += gravity * delta

	# Time slow (apenas inimigos, não Engine.time_scale)
	if Input.is_action_pressed("time_slow") and GameManager.time_energy >= TIME_SLOW_COST and time_slow_cooldown_timer <= 0:
		GameManager.time_energy -= TIME_SLOW_COST * delta
		time_slow_timer = TIME_SLOW_DURATION
		_modulate_temporal = true
		_aplicar_time_slow_inimigos(0.35)
	else:
		time_slow_timer -= delta
		if time_slow_timer <= 0:
			_modulate_temporal = false
			_aplicar_time_slow_inimigos(1.0)

	if time_slow_cooldown_timer > 0:
		time_slow_cooldown_timer -= delta

	GameManager.regen_time(delta)

	# Ataque
	attack_cooldown = max(0.0, attack_cooldown - delta)
	if Input.is_action_just_pressed("attack") and attack_cooldown <= 0 and not is_attacking and not is_hurt:
		_attack()

	# Movimento horizontal
	var speed := RUN_SPEED if Input.is_action_pressed("run") else SPEED
	var dir := Input.get_axis("move_left", "move_right")

	if not is_attacking and not is_hurt:
		velocity.x = dir * speed

	move_and_slide()
	_update_anim(dir)

func _aplicar_time_slow_inimigos(fator: float) -> void:
	var inimigos := get_tree().get_nodes_in_group("enemies")
	for inimigo in inimigos:
		if inimigo.has_method("set_time_slow_factor"):
			inimigo.set_time_slow_factor(fator)

func _attack() -> void:
	is_attacking = true
	attack_cooldown = ATTACK_COOLDOWN
	anim.play("attack")
	attack_hitbox.monitoring = true
	attack_hitbox.monitorable = true
	# Efeito visual de ataque (flash rápido)
	modulate = Color(1, 1, 0.8, 1)
	# Desativar hitbox após 0.2s
	await get_tree().create_timer(0.2).timeout
	attack_hitbox.monitoring = false
	attack_hitbox.monitorable = false
	await get_tree().create_timer(0.1).timeout
	modulate = Color(1, 1, 1, 1)
	is_attacking = false

func take_damage(amount: int, knockback: Vector2) -> void:
	if is_hurt or is_dead:
		return
	is_hurt = true
	GameManager.player_health = max(0, GameManager.player_health - amount)
	velocity = knockback
	anim.play("hurt")
	modulate = Color(1, 0.3, 0.3)
	await get_tree().create_timer(0.5).timeout
	modulate = Color(1, 1, 1)
	is_hurt = false

func die() -> void:
	is_dead = true
	anim.play("death")
	velocity = Vector2(0, -200)
	print("[PLAYER] Morte. Respawn em checkpoint.")
	await get_tree().create_timer(1.5).timeout
	_respawn()

func _respawn() -> void:
	is_dead = false
	modulate = Color(1, 1, 1)
	position = Vector2(100, 200)
	velocity = Vector2.ZERO
	anim.play("idle")

func _update_anim(dir: float) -> void:
	if is_dead:
		if anim.animation != "death":
			anim.play("death")
		return
	if is_hurt:
		if anim.animation != "hurt":
			anim.play("hurt")
		return
	if is_attacking:
		if anim.animation != "attack":
			anim.play("attack")
		return

	if not is_on_floor():
		anim.play("jump")
	elif dir != 0:
		var run_anim := "run" if Input.is_action_pressed("run") else "walk"
		if anim.animation != run_anim:
			anim.play(run_anim)
	else:
		if anim.animation != "idle":
			anim.play("idle")

	if dir != 0 and not is_attacking and not is_hurt:
		anim.flip_h = dir < 0