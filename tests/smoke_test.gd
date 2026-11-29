extends Node

var passed := 0
var failed := 0

func _ready() -> void:
	print("[SMOKE] Iniciando smoke test da Fase 1...")
	
	# Verifica se a cena principal pode ser carregada
	var scene = load("res://scenes/ruins_01.tscn")
	if scene:
		print("[SMOKE] PASS: Cena ruins_01.tscn carregada.")
		passed += 1
	else:
		print("[SMOKE] FAIL: Falha ao carregar ruins_01.tscn.")
		failed += 1
	
	# Verifica scripts
	for script_path in [
		"res://scripts/player.gd",
		"res://scripts/fragment.gd",
		"res://scripts/game_manager.gd",
		"res://scripts/hud.gd",
		"res://scripts/portal.gd",
		"res://scripts/gear.gd",
		"res://scripts/terrain_builder.gd",
		"res://scripts/attack_hitbox.gd",
		"res://scripts/transition_manager.gd",
		"res://scripts/settings_manager.gd",
	]:
		var s = load(script_path)
		if s:
			print("[SMOKE] PASS: Script %s carregado." % script_path)
			passed += 1
		else:
			print("[SMOKE] FAIL: Falha ao carregar script %s." % script_path)
			failed += 1
	
	# Verifica assets
	for asset_path in [
		"res://assets/sprites/lira/lira.spriteframes.tres",
		"res://assets/sprites/enemies/fragment_basic.png",
		"res://assets/sprites/items/gear_of_time.png",
		"res://assets/tilesets/tileset_floating_ruins.png",
		"res://assets/fonts/PressStart2P-Regular.ttf",
		"res://assets/backgrounds/background_floating_ruins_01_sky.png",
	]:
		var r = load(asset_path)
		if r:
			print("[SMOKE] PASS: Asset %s carregado." % asset_path)
			passed += 1
		else:
			print("[SMOKE] FAIL: Falha ao carregar asset %s." % asset_path)
			failed += 1
	
	print("[SMOKE] Resultado: %d passou, %d falhou." % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)