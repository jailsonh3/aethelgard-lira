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

var spawn_position: Vector2
var dash_remaining := 0.0
var dash_cooldown := 0.0
var dash_direction := 1.0

var current_state: String = "idle"

func _ready() -> void:
	add_to_group("player")
	spawn_position = global_position
	_configure_inputs()
	_create_touch_controls()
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
		coyote_timer = 0
		_is_jumping = true

	# Gravidade
	if not is_on_floor():
		velocity.y += gravity * delta

	# Time slow (apenas inimigos, não Engine.time_scale)
	if Input.is_action_just_pressed("time_slow") and time_slow_timer <= 0 and time_slow_cooldown_timer <= 0 and GameManager.spend_time(TIME_SLOW_COST):
		time_slow_timer = TIME_SLOW_DURATION
		_modulate_temporal = true
	if time_slow_timer > 0:
		time_slow_timer = maxf(0.0, time_slow_timer - delta)
		_aplicar_time_slow_inimigos(0.35)
		if time_slow_timer <= 0:
			_modulate_temporal = false
			time_slow_cooldown_timer = TIME_SLOW_COOLDOWN
			_aplicar_time_slow_inimigos(1.0)
	else:
		time_slow_cooldown_timer = maxf(0.0, time_slow_cooldown_timer - delta)
		GameManager.regen_time(delta)
	if not is_attacking and not is_hurt:
		modulate = Color(0.65, 0.95, 1.0) if _modulate_temporal else Color.WHITE

	# Ataque
	attack_cooldown = max(0.0, attack_cooldown - delta)
	if Input.is_action_just_pressed("attack") and attack_cooldown <= 0 and not is_attacking and not is_hurt:
		_attack()

	# Movimento horizontal
	var speed := RUN_SPEED if Input.is_action_pressed("run") else SPEED
	var dir := Input.get_axis("move_left", "move_right")
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	if Input.is_action_just_pressed("dash") and dash_cooldown <= 0 and not is_hurt:
		dash_direction = signf(dir) if dir != 0 else (-1.0 if anim.flip_h else 1.0)
		dash_remaining = 0.16
		dash_cooldown = 0.65

	if not is_attacking and not is_hurt:
		velocity.x = move_toward(velocity.x, dir * speed, (1800.0 if dir != 0 else 2200.0) * delta)

	if dash_remaining > 0:
		dash_remaining -= delta
		velocity.x = dash_direction * 480.0
		velocity.y = 0.0
	move_and_slide()
	if global_position.y > spawn_position.y + 700:
		die()
		return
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
	attack_hitbox.scale.x = -1.0 if anim.flip_h else 1.0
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
	if GameManager.player_health <= 0:
		is_hurt = false
		die()
		return
	anim.play("hurt")
	modulate = Color(1, 0.3, 0.3)
	await get_tree().create_timer(0.5).timeout
	modulate = Color(1, 1, 1)
	is_hurt = false

func die() -> void:
	is_dead = true
	time_slow_timer = 0.0
	_modulate_temporal = false
	_aplicar_time_slow_inimigos(1.0)
	anim.play("death")
	velocity = Vector2(0, -200)
	print("[PLAYER] Morte. Respawn em checkpoint.")
	await get_tree().create_timer(1.5).timeout
	_respawn()

func _respawn() -> void:
	is_dead = false
	modulate = Color(1, 1, 1)
	global_position = spawn_position
	GameManager.player_health = GameManager.player_max_health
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
		if anim.animation != "jump":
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
func _configure_inputs() -> void:
	if not InputMap.has_action("dash"):
		InputMap.add_action("dash")
	for pair in [["move_left", KEY_LEFT], ["move_right", KEY_RIGHT], ["jump", KEY_W], ["time_slow", KEY_K], ["dash", KEY_R], ["dash", KEY_SHIFT]]:
		var event := InputEventKey.new()
		event.physical_keycode = pair[1]
		if not InputMap.action_has_event(pair[0], event):
			InputMap.action_add_event(pair[0], event)
	for pair in [["move_left", JOY_BUTTON_DPAD_LEFT], ["move_right", JOY_BUTTON_DPAD_RIGHT], ["jump", JOY_BUTTON_A], ["attack", JOY_BUTTON_X], ["time_slow", JOY_BUTTON_Y], ["dash", JOY_BUTTON_RIGHT_SHOULDER]]:
		var event := InputEventJoypadButton.new()
		event.button_index = pair[1]
		if not InputMap.action_has_event(pair[0], event):
			InputMap.action_add_event(pair[0], event)
	for pair in [["move_left", -1.0], ["move_right", 1.0]]:
		var event := InputEventJoypadMotion.new()
		event.axis = JOY_AXIS_LEFT_X
		event.axis_value = pair[1]
		InputMap.action_set_deadzone(pair[0], 0.2)
		if not InputMap.action_has_event(pair[0], event):
			InputMap.action_add_event(pair[0], event)
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	if not InputMap.action_has_event("attack", mouse):
		InputMap.action_add_event("attack", mouse)

func _create_touch_controls() -> void:
	if not OS.has_feature("web") and not DisplayServer.is_touchscreen_available():
		return
	var layer := CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	var root := Control.new()
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var specs := [["move_left", "◀", Vector2(0.08, 0.83)], ["move_right", "▶", Vector2(0.20, 0.83)], ["jump", "↑", Vector2(0.91, 0.83)], ["attack", "J", Vector2(0.78, 0.83)], ["time_slow", "Q", Vector2(0.91, 0.62)], ["dash", "»", Vector2(0.78, 0.62)]]
	for spec in specs:
		var touch := TouchScreenButton.new()
		touch.action = spec[0]
		touch.visibility_mode = TouchScreenButton.VISIBILITY_TOUCHSCREEN_ONLY
		var shape := CircleShape2D.new()
		shape.radius = 32
		touch.shape = shape
		touch.shape_centered = false
		root.add_child(touch)
		var panel := Panel.new()
		panel.position = Vector2(-32, -32)
		panel.size = Vector2(64, 64)
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.04, 0.12, 0.23, 0.78)
		style.border_color = Color(0.93, 0.77, 0.43)
		style.set_border_width_all(2)
		style.set_corner_radius_all(32)
		panel.add_theme_stylebox_override("panel", style)
		touch.add_child(panel)
		var label := Label.new()
		label.text = spec[1]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.size = Vector2(64, 64)
		label.add_theme_font_size_override("font_size", 28)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(label)
		touch.position = get_viewport_rect().size * spec[2]
		get_viewport().size_changed.connect(func(): touch.position = get_viewport_rect().size * spec[2])
