extends CharacterBody2D

class_name Fragment

enum State { IDLE, PATROL, DETECT, CHASE, ATTACK, HURT, RECOVER, DEATH }

var state := State.PATROL
const SPEED := 80.0
const CHASE_SPEED := 140.0
const DETECT_RANGE := 200.0
const ATTACK_RANGE := 40.0
var health := 3
var max_health := 3
var patrol_dir := 1.0
var target: Node2D = null
var damage_cooldown := 0.0
var attack_cooldown := 0.0
var hurt_timer := 0.0
var is_dead := false
var time_slow_factor := 1.0
var flash_timer := 0.0

@onready var sprite: Sprite2D = $Sprite2D if has_node("Sprite2D") else null

func _ready() -> void:
	add_to_group("enemies")
	if sprite:
		sprite.modulate = Color(1, 1, 1, 1)

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	var effective_delta: float = delta * time_slow_factor

	damage_cooldown = max(0.0, damage_cooldown - effective_delta)
	attack_cooldown = max(0.0, attack_cooldown - effective_delta)
	hurt_timer = max(0.0, hurt_timer - effective_delta)
	flash_timer = max(0.0, flash_timer - effective_delta)

	# Flash branco ao receber dano
	if flash_timer > 0 and sprite:
		var flash_intensity := clamp(flash_timer / 0.5, 0.0, 1.0)
		sprite.modulate = Color(1, 0.5 + 0.5 * flash_intensity, 0.5 + 0.5 * flash_intensity, 1)
	elif sprite and not is_dead:
		sprite.modulate = Color(1, 1, 1, 1)

	target = get_tree().get_first_node_in_group("player")
	var dist: float = 9999.0
	if target:
		dist = global_position.distance_to(target.global_position)

	match state:
		State.PATROL:
			if target and dist < DETECT_RANGE:
				state = State.DETECT
			else:
				velocity.x = SPEED * patrol_dir
				if is_on_wall():
					patrol_dir *= -1
				if sprite:
					sprite.flip_h = velocity.x < 0

		State.DETECT:
			if target and dist < ATTACK_RANGE:
				state = State.ATTACK
			elif target:
				state = State.CHASE
			else:
				state = State.PATROL

		State.CHASE:
			if target and dist < ATTACK_RANGE:
				state = State.ATTACK
			elif target:
				var dir: int = sign(target.global_position.x - global_position.x)
				velocity.x = dir * CHASE_SPEED
				if sprite:
					sprite.flip_h = velocity.x < 0
			else:
				state = State.PATROL

		State.ATTACK:
			velocity.x = 0
			if target and dist > ATTACK_RANGE:
				state = State.CHASE
			elif attack_cooldown <= 0:
				attack_cooldown = 1.0
				_attack()

		State.HURT:
			velocity.x = 0
			if hurt_timer <= 0:
				state = State.RECOVER

		State.RECOVER:
			if target and dist < ATTACK_RANGE:
				state = State.ATTACK
			elif target:
				state = State.CHASE
			else:
				state = State.PATROL

	if not is_on_floor():
		velocity.y += 900.0 * effective_delta
	damage_cooldown = max(0.0, damage_cooldown - effective_delta)
	move_and_slide()

	if damage_cooldown <= 0:
		for i in range(get_slide_collision_count()):
			var collider: Node = get_slide_collision(i).get_collider()
			if collider and collider.is_in_group("player"):
				collider.take_damage(1, Vector2(patrol_dir * 200, -100))
				damage_cooldown = 1.0

func _attack() -> void:
	print("[ENEMY] Ataque de contato")

func take_damage(amount: int, knockback: Vector2) -> void:
	if is_dead or state == State.DEATH:
		return
	health -= amount
	state = State.HURT
	hurt_timer = 0.5
	flash_timer = 0.5
	velocity = knockback
	print("[ENEMY] Dano recebido. Vida: %d" % health)
	if health <= 0:
		die()

func set_time_slow_factor(fator: float) -> void:
	time_slow_factor = fator

func die() -> void:
	is_dead = true
	state = State.DEATH
	print("[ENEMY] Fragmento derrotado.")
	queue_free()