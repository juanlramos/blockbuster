extends Camera2D

@export var door_sprite: AnimatedSprite2D
@export var door_animation: StringName = &"break"
@export var door_collider: CollisionShape2D
@export var player_camera_path: NodePath
@export var cinematic_duration: float = 4.5
@export var auto_play_on_ready: bool = true

var _is_playing: bool = false

func _ready() -> void:
	enabled = false
	if auto_play_on_ready:
		play_door_cinematic()

func play_door_cinematic() -> void:
	if _is_playing:
		return
	_is_playing = true

	var player := _find_player()
	var player_cam := _get_player_camera(player)

	if player != null:
		player.can_control = false
		player.velocity = Vector2.ZERO

	enabled = true
	make_current()

	if door_sprite != null and door_sprite.sprite_frames != null and door_sprite.sprite_frames.has_animation(door_animation):
		door_sprite.play(door_animation)

	await get_tree().create_timer(cinematic_duration).timeout
	if not is_inside_tree():
		return

	if door_collider != null:
		door_collider.set_deferred("disabled", true)

	if player_cam != null:
		player_cam.enabled = true
		player_cam.make_current()
	enabled = false

	if player != null:
		player.can_control = true

	_is_playing = false

func _find_player() -> Player:
	for node in get_tree().get_nodes_in_group("player"):
		if node is Player:
			return node
	if get_tree().current_scene != null:
		return _find_player_recursive(get_tree().current_scene)
	return null

func _find_player_recursive(node: Node) -> Player:
	if node is Player:
		return node
	for child in node.get_children():
		var found := _find_player_recursive(child)
		if found != null:
			return found
	return null

func _get_player_camera(player: Player) -> Camera2D:
	if not player_camera_path.is_empty():
		var cam := get_node_or_null(player_camera_path)
		if cam is Camera2D:
			return cam
	if player == null:
		return null
	for child in player.get_children():
		if child is Camera2D:
			return child
	return null
