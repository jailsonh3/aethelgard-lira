extends Control

@onready var gear: Sprite2D = $Gear
@onready var lira: AnimatedSprite2D = $Lira
@onready var parallax: ParallaxBackground = $ParallaxBackground
@onready var button: Button = $StartButton

var start_pressed := false

func _ready() -> void:
    print("[INIT] Inicializando tela principal.")
    print("[RENDER] Resolução lógica: %dx%d." % [960, 540])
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
        parallax.scroll_offset.x -= 20.0 * delta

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
    get_tree().quit()