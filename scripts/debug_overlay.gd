extends CanvasLayer

var visible_flag := false

func _ready() -> void:
    visible = false

func _process(_delta: float) -> void:
    if Input.is_action_just_pressed("ui_cancel"):
        pass
    if Input.is_key_pressed(KEY_F3):
        visible_flag = !visible_flag
        visible = visible_flag
    if visible:
        $Label.text = "FPS: %d\nRes: %dx%d" % [Engine.get_frames_per_second(), get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y]