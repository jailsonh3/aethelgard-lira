extends CanvasLayer

var textures := {
 "lira_idle": "res://assets/sprites/lira/lira_idle.png",
 "lira_walk": "res://assets/sprites/lira/lira_walk.png",
 "lira_run": "res://assets/sprites/lira/lira_run.png",
 "lira_jump": "res://assets/sprites/lira/lira_jump.png",
 "lira_attack": "res://assets/sprites/lira/lira_attack.png",
 "lira_time_slow": "res://assets/sprites/lira/lira_time_slow.png",
 "lira_hurt": "res://assets/sprites/lira/lira_hurt.png",
 "lira_death": "res://assets/sprites/lira/lira_death.png",
 "fragment_basic": "res://assets/sprites/enemies/fragment_basic.png",
 "fragment_fast": "res://assets/sprites/enemies/fragment_fast.png",
 "fragment_tank": "res://assets/sprites/enemies/fragment_tank.png",
 "gear_of_time": "res://assets/sprites/items/gear_of_time.png",
 "pocket_watch": "res://assets/sprites/items/pocket_watch.png",
 "light_blade": "res://assets/sprites/items/light_blade.png",
 "tileset_ruins": "res://assets/tilesets/tileset_floating_ruins.png",
 "ui_gear": "res://assets/ui/ui_gear.png",
 "ui_heart": "res://assets/ui/ui_heart_full.png",
 "ui_time_bar": "res://assets/ui/ui_time_bar_full.png",
}

var current_scale := 2.0
var current_key := "lira_idle"

func _ready() -> void:
    visible = false
    var opt = $Panel/OptionButton
    opt.clear()
    for k in textures.keys():
        opt.add_item(k)
    opt.item_selected.connect(_on_select)
    var slider = $Panel/ScaleSlider
    slider.value = current_scale
    slider.value_changed.connect(_on_scale)
    $Panel/CloseButton.pressed.connect(_on_close)
    _load_current()

func _process(_delta: float) -> void:
    if Input.is_key_pressed(KEY_F4):
        visible = !visible

func _on_select(idx: int) -> void:
    current_key = $Panel/OptionButton.get_item_text(idx)
    _load_current()

func _on_scale(v: float) -> void:
    current_scale = v
    _load_current()

func _on_close() -> void:
    visible = false

func _load_current() -> void:
    var tex = load(textures[current_key])
    $Panel/Sprite.texture = tex
    $Panel/Sprite.scale = Vector2(current_scale, current_scale)