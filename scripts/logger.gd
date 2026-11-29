extends Node

var debug_mode := false

func init(msg: String) -> void:
    print("[INIT] %s" % msg)

func assets(msg: String) -> void:
    print("[ASSETS] %s" % msg)

func sprites(msg: String) -> void:
    print("[SPRITES] %s" % msg)

func animation(msg: String) -> void:
    print("[ANIMATION] %s" % msg)

func render(msg: String) -> void:
    print("[RENDER] %s" % msg)

func parallax(msg: String) -> void:
    print("[PARALLAX] %s" % msg)

func ui(msg: String) -> void:
    print("[UI] %s" % msg)

func audio(msg: String) -> void:
    print("[AUDIO] %s" % msg)

func settings(msg: String) -> void:
    print("[SETTINGS] %s" % msg)

func scene(msg: String) -> void:
    print("[SCENE] %s" % msg)

func performance(msg: String) -> void:
    print("[PERFORMANCE] %s" % msg)

func debug(msg: String) -> void:
    if debug_mode:
        print("[DEBUG] %s" % msg)

func warning(msg: String) -> void:
    print("[WARNING] %s" % msg)

func error(msg: String) -> void:
    push_error("[ERROR] %s" % msg)