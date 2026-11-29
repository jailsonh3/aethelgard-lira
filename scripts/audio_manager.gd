extends Node

var master_volume := 0.8
var music_volume := 0.6
var sfx_volume := 0.8
var mute_all := false

func _ready() -> void:
    if SettingsManager:
        master_volume = SettingsManager.master_volume
        music_volume = SettingsManager.music_volume
        sfx_volume = SettingsManager.sfx_volume
        mute_all = SettingsManager.mute_all

func play_music(path: String) -> void:
    if mute_all:
        return
    var stream = load(path)
    if stream:
        var player = $Music
        if not player:
            player = AudioStreamPlayer.new()
            add_child(player)
            player.name = "Music"
        player.stream = stream
        player.volume_db = decibel(music_volume * master_volume)
        player.loop = true
        player.play()

func play_sfx(path: String) -> void:
    if mute_all:
        return
    var stream = load(path)
    if stream:
        var player = AudioStreamPlayer.new()
        add_child(player)
        player.stream = stream
        player.volume_db = decibel(sfx_volume * master_volume)
        player.finished.connect(player.queue_free)
        player.play()

func decibel(volume: float) -> float:
    if volume <= 0:
        return -80.0
    return 20.0 * log(volume) / log(10.0)