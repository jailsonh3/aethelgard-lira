extends Node

var fading := false

func fade_out(duration: float, callback: Callable) -> void:
    if fading:
        return
    fading = true
    var fade = ColorRect.new()
    fade.color = Color(0, 0, 0, 0)
    fade.size = Vector2(960, 540)
    fade.z_index = 999
    add_child(fade)
    var t = create_tween()
    t.tween_property(fade, "modulate:a", 1.0, duration)
    t.tween_callback(callback)
    t.tween_property(fade, "modulate:a", 0.0, 0.1)
    t.finished.connect(Callable(fade, "queue_free"))
    t.finished.connect(func(): fading = false)

func fade_in(duration: float) -> void:
    var fade = ColorRect.new()
    fade.color = Color(0, 0, 0, 1)
    fade.size = Vector2(960, 540)
    fade.z_index = 999
    add_child(fade)
    var t = create_tween()
    t.tween_property(fade, "modulate:a", 0.0, duration)
    t.finished.connect(Callable(fade, "queue_free"))