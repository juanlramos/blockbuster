extends Node

var destination_level : String = ""

var _persistent_music_player: AudioStreamPlayer

func play_persistent_music(music: AudioStream) -> void:
	if _persistent_music_player == null:
		_persistent_music_player = AudioStreamPlayer.new()
		_persistent_music_player.finished.connect(_on_persistent_music_finished)
		add_child(_persistent_music_player)

	_persistent_music_player.stop()
	_persistent_music_player.stream = music
	_persistent_music_player.play()

func stop_persistent_music() -> void:
	if _persistent_music_player:
		_persistent_music_player.stop()

func _on_persistent_music_finished() -> void:
	if _persistent_music_player and _persistent_music_player.stream:
		_persistent_music_player.play()
