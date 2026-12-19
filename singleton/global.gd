extends Node

const BUTTON_SELECT_SOUND: AudioStream = preload("res://audio/sfx/menu select.mp3")
const COLLECT_SOUND: AudioStream = preload("res://audio/sfx/popcorn.mp3")
const FIRST_LEVEL_MUSIC: AudioStream = preload("res://audio/music/firstLevel_menu.mp3")
const SHINING_MUSIC: AudioStream = preload("res://first_movie/the shinning song.mp3")

var destination_level: String = ""

var _persistent_music_player: AudioStreamPlayer

func _ready() -> void:
	get_tree().node_added.connect(_on_scene_tree_node_added)
	get_tree().scene_changed.connect(_on_scene_changed)
	_connect_buttons_in(get_tree().root)
	if get_tree().current_scene:
		_on_scene_changed()

func _on_scene_tree_node_added(node: Node) -> void:
	_connect_button(node)

func _connect_buttons_in(node: Node) -> void:
	_connect_button(node)
	for child in node.get_children():
		_connect_buttons_in(child)

func _connect_button(node: Node) -> void:
	if node is BaseButton and not node.pressed.is_connected(_on_button_pressed):
		node.pressed.connect(_on_button_pressed)

func _on_button_pressed() -> void:
	play_sound_effect(BUTTON_SELECT_SOUND)

func _on_scene_changed() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var scene_path := scene.scene_file_path
	var should_play_first_level_music := scene_path in [
		"res://scene/title_screen.tscn",
		"res://scene/blockbuster_outside.tscn",
		"res://scene/blockbuster_inside.tscn"
	]

	if should_play_first_level_music:
		var music_needs_restart := _persistent_music_player == null
		if _persistent_music_player != null:
			if _persistent_music_player.stream != FIRST_LEVEL_MUSIC:
				music_needs_restart = true
			elif not _persistent_music_player.playing:
				music_needs_restart = true
		if music_needs_restart:
			play_persistent_music(FIRST_LEVEL_MUSIC)
	elif scene_path.begins_with("res://first_movie/"):
		var music_needs_restart := _persistent_music_player == null
		if _persistent_music_player != null:
			if _persistent_music_player.stream != SHINING_MUSIC:
				music_needs_restart = true
			elif not _persistent_music_player.playing:
				music_needs_restart = true
		if music_needs_restart:
			play_persistent_music(SHINING_MUSIC)
	else:
		stop_persistent_music()

func play_persistent_music(music: AudioStream) -> void:
	if _persistent_music_player == null:
		_persistent_music_player = AudioStreamPlayer.new()
		_persistent_music_player.finished.connect(_on_persistent_music_finished)
		add_child(_persistent_music_player)

	_persistent_music_player.stop()
	_persistent_music_player.stream = music
	_persistent_music_player.play()

func play_first_level_music() -> void:
	play_persistent_music(FIRST_LEVEL_MUSIC)

func stop_persistent_music() -> void:
	if _persistent_music_player:
		_persistent_music_player.stop()

func play_sound_effect(sound: AudioStream) -> void:
	if not sound:
		return

	var sound_player := AudioStreamPlayer.new()
	sound_player.stream = sound
	add_child(sound_player)
	sound_player.finished.connect(sound_player.queue_free)
	sound_player.play()

func _on_persistent_music_finished() -> void:
	if _persistent_music_player and _persistent_music_player.stream:
		_persistent_music_player.play()

# player global variables
var player_health: int = 3
var player_cds: int = 0
var has_saved_state: bool = false

func save_player_data(health: int, cds: int) -> void:
	player_health = health
	player_cds = cds
	has_saved_state = true

func reset_player_data(default_health: int = 3) -> void:
	player_health = default_health
	player_cds = 0
	has_saved_state = false
