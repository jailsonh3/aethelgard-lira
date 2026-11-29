extends Node

const CFG_PATH := "user://settings.cfg"
var config := ConfigFile.new()

var master_volume := 0.8
var music_volume := 0.6
var sfx_volume := 0.8
var ambient_volume := 0.5
var ui_volume := 0.7
var mute_all := false
var pixel_perfect := true
var parallax_enabled := true
var particles_enabled := true
var reduce_motion := false

func _ready() -> void:
    load_settings()
    apply_audio()

func load_settings() -> void:
    var err := config.load(CFG_PATH)
    if err != OK:
        return
    master_volume = config.get_value("audio", "master", master_volume)
    music_volume = config.get_value("audio", "music", music_volume)
    sfx_volume = config.get_value("audio", "sfx", sfx_volume)
    ambient_volume = config.get_value("audio", "ambient", ambient_volume)
    ui_volume = config.get_value("audio", "ui", ui_volume)
    mute_all = config.get_value("audio", "mute", mute_all)
    pixel_perfect = config.get_value("video", "pixel_perfect", pixel_perfect)
    parallax_enabled = config.get_value("video", "parallax", parallax_enabled)
    particles_enabled = config.get_value("video", "particles", particles_enabled)
    reduce_motion = config.get_value("access", "reduce_motion", reduce_motion)

func save_settings() -> void:
    config.set_value("audio", "master", master_volume)
    config.set_value("audio", "music", music_volume)
    config.set_value("audio", "sfx", sfx_volume)
    config.set_value("audio", "ambient", ambient_volume)
    config.set_value("audio", "ui", ui_volume)
    config.set_value("audio", "mute", mute_all)
    config.set_value("video", "pixel_perfect", pixel_perfect)
    config.set_value("video", "parallax", parallax_enabled)
    config.set_value("video", "particles", particles_enabled)
    config.set_value("access", "reduce_motion", reduce_motion)
    config.save(CFG_PATH)

func apply_audio() -> void:
    # placeholder: apply to buses if exist
    pass

func restore_defaults() -> void:
    master_volume = 0.8
    music_volume = 0.6
    sfx_volume = 0.8
    ambient_volume = 0.5
    ui_volume = 0.7
    mute_all = false
    pixel_perfect = true
    parallax_enabled = true
    particles_enabled = true
    reduce_motion = false
    save_settings()