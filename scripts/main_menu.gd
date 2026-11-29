extends Control

@onready var gear: Sprite2D = $Gear
@onready var lira: AnimatedSprite2D = $Lira
@onready var parallax: ParallaxBackground = $ParallaxBackground
@onready var button: Button = $StartButton

var start_pressed := false

func _ready() -> void:
    print("[INIT] Inicializando tela principal.")
    print("[RENDER] Resolução lógica: %dx%d." % [960, 540])
    _style_menu()
    button.pressed.connect(_on_start_pressed)
    button.mouse_entered.connect(_on_hover)
    button.mouse_exited.connect(_on_exit)
    $SettingsButton.pressed.connect(_on_settings)
    $CreditsButton.pressed.connect(_on_credits)
    $QuitButton.pressed.connect(_on_quit)
    if lira and lira.sprite_frames:
        lira.play("idle")
        print("[ANIMATION] Idle configurado: 2 frames.")
        print("[ANIMATION] Estado inicial: Idle.")
    print("[UI] Menu principal inicializado.")
    print("[SCENE] Tela inicial pronta.")

func _process(delta: float) -> void:
    if gear:
        gear.rotation += delta * 0.5
    if parallax:
        parallax.scroll_offset.x -= 3.0 * delta

func _on_hover() -> void:
    button.scale = Vector2(1.05, 1.05)
    print("[UI] Hover no botão Jogar.")

func _on_exit() -> void:
    button.scale = Vector2(1.0, 1.0)

func _on_start_pressed() -> void:
    if start_pressed:
        return
    start_pressed = true
    button.scale = Vector2(0.95, 0.95)
    button.disabled = true
    print("[UI] Botão Jogar pressionado.")
    TransitionManager.fade_out(0.6, Callable(get_tree(), "change_scene_to_file").bind("res://scenes/ruins_01.tscn"))

func _on_settings() -> void:
    print("[UI] Abrindo configurações.")
    get_tree().change_scene_to_file("res://scenes/settings_panel.tscn")

func _on_credits() -> void:
    print("[UI] Abrindo créditos.")
    get_tree().change_scene_to_file("res://scenes/credits.tscn")

func _on_quit() -> void:
    print("[UI] Saindo do jogo.")
    if not OS.has_feature("web"):
        get_tree().quit()
func _style_menu() -> void:
    var gold := Color("#e8c481")
    $Title.add_theme_color_override("font_color", gold)
    $Title.add_theme_color_override("font_shadow_color", Color("#5c391c"))
    $Title.add_theme_constant_override("shadow_offset_y", 3)
    for b in [$StartButton, $SettingsButton, $CreditsButton, $QuitButton]:
        b.pivot_offset = b.size / 2
        b.add_theme_color_override("font_color", Color("#f6e6c5"))
        b.add_theme_color_override("font_hover_color", Color.WHITE)
        for state in ["normal", "hover", "pressed", "focus"]:
            var style := StyleBoxFlat.new()
            style.bg_color = Color("#10273d") if state == "normal" else Color("#4b3926")
            style.border_color = gold if state != "normal" or b == button else Color("#8b795a")
            style.set_border_width_all(2)
            style.set_corner_radius_all(6)
            style.shadow_color = Color(0.8, 0.55, 0.2, 0.35) if state != "normal" else Color(0, 0, 0, 0.4)
            style.shadow_size = 5
            b.add_theme_stylebox_override(state, style)
    if OS.has_feature("web"):
        $QuitButton.hide()
    button.grab_focus()
