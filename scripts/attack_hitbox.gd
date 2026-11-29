extends Area2D

var damage := 1
var knockback := Vector2(200, -100)

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	monitoring = false
	monitorable = false

func set_active(value: bool) -> void:
	monitoring = value
	monitorable = value

func _on_body_entered(body: Node) -> void:
	if not monitoring:
		return
	if body.is_in_group("enemies"):
		var dir: float = signf(body.global_position.x - global_position.x)
		if dir == 0:
			dir = 1
		body.take_damage(damage, Vector2(dir * knockback.x, knockback.y))