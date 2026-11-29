extends Control

func _ready() -> void:
    $BackButton.pressed.connect(_on_back)

func _on_back() -> void:
    get_tree().change_scene_to_file("res://scenes/main_menu.tscn")