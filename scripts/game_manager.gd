extends Node

var gears_collected := 0
var time_energy := 100.0
var max_time_energy := 100.0
var player_health := 3
var player_max_health := 3
var current_checkpoint := "start"

func add_gear() -> void:
	gears_collected += 1
	print("[GAME] Engrenagem coletada. Total: %d" % gears_collected)

func spend_time(amount: float) -> bool:
	if time_energy >= amount:
		time_energy -= amount
		return true
	return false

func regen_time(delta: float) -> void:
	time_energy = min(max_time_energy, time_energy + 5.0 * delta)