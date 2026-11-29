extends Control

@onready var master_slider: HSlider = $MasterSlider

func _ready() -> void:
    master_slider.value = SettingsManager.master_volume
    $ApplyButton.pressed.connect(_on_apply)
    $BackButton.pressed.connect(_on_back)

func _on_apply() -> void:
    SettingsManager.master_volume = master_slider.value
    SettingsManager.save_settings()
    SettingsManager.apply_audio()

func _on_back() -> void:
    get_tree().change_scene_to_file("res://scenes/main_menu.tscn")