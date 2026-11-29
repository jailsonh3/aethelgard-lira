extends CanvasLayer

@onready var heart_container: HBoxContainer = $HeartContainer
@onready var time_bar_fill: ColorRect = $TimeBarContainer/TimeBarFill
@onready var time_label: Label = $TimeLabel
@onready var gears_label: Label = $GearsContainer/GearsLabel

var hearts: Array = []

func _ready() -> void:
	for i in range(heart_container.get_child_count()):
		var child = heart_container.get_child(i)
		if child is TextureRect:
			hearts.append(child)
	_update_hearts()
	_update_time()
	_update_gears()

func _process(_delta: float) -> void:
	_update_hearts()
	_update_time()
	_update_gears()

func _update_hearts() -> void:
	var health := GameManager.player_health
	var max_health := GameManager.player_max_health
	for i in range(hearts.size()):
		var heart = hearts[i]
		if i < health:
			heart.modulate = Color(1, 1, 1, 1)
		else:
			heart.modulate = Color(0.3, 0.3, 0.3, 0.5)

func _update_time() -> void:
	var energy := GameManager.time_energy
	var max_energy := GameManager.max_time_energy
	var ratio: float = energy / max_energy if max_energy > 0 else 0.0
	time_bar_fill.size = Vector2(int(92 * ratio), 20)
	time_label.text = "%d" % int(energy)
	# Cor da barra: teal normal, vermelho quando baixa
	if ratio < 0.3:
		time_bar_fill.modulate = Color(1, 0.3, 0.3, 1)
	elif ratio < 0.6:
		time_bar_fill.modulate = Color(1, 0.8, 0.2, 1)
	else:
		time_bar_fill.modulate = Color(0.2, 0.8, 0.7, 1)

func _update_gears() -> void:
	gears_label.text = "%d" % GameManager.gears_collected