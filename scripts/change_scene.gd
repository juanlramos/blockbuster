extends Area2D

@export var next_scene : String = ""
@export var title_image: Texture2D
@export var transition_music: AudioStream
@export_range(0.0, 30.0, 0.1) var title_duration: float = 5.0

var player_in_range: bool = false
var player_inside: Player
var transitioning: bool = false

func _ready() -> void:
	self.body_entered.connect(_on_body_entered)
	self.body_exited.connect(_on_body_exited)
	
func _on_body_entered(body: Node2D):
	if body is Player:
		player_in_range = true
		player_inside = body

func _on_body_exited(body: Node2D):
	if body is Player:
		player_in_range = false
		player_inside = null

func _unhandled_input(event: InputEvent) -> void:
	if transitioning or not player_in_range or not event.is_action_pressed("interagir"):
		return
	if next_scene == "":
		return

	transitioning = true
	if player_inside:
		get_tree().set_meta("player_health", player_inside.health)

	if title_image:
		if transition_music:
			Global.play_persistent_music(transition_music)
		var fade_overlay := _show_title_card()
		var fade_duration := 1.5
		var fade_in := create_tween()
		fade_in.tween_property(fade_overlay, "color:a", 0.0, fade_duration)
		await fade_in.finished

		var hold_duration := maxf(title_duration - fade_duration * 2.0, 0.0)
		if hold_duration > 0.0:
			await get_tree().create_timer(hold_duration).timeout

		var fade_out := create_tween()
		fade_out.tween_property(fade_overlay, "color:a", 1.0, fade_duration)
		await fade_out.finished

	get_tree().call_deferred("change_scene_to_file", next_scene)

func _show_title_card() -> ColorRect:
	var layer := CanvasLayer.new()
	layer.name = "MovieTitleCard"
	get_tree().current_scene.add_child(layer)

	var background := ColorRect.new()
	background.color = Color.BLACK
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(background)

	var title := TextureRect.new()
	title.texture = title_image
	title.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	title.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	title.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	title.size = Vector2(512, 256)
	title.position = -title.size / 2.0
	layer.add_child(title)

	var fade_overlay := ColorRect.new()
	fade_overlay.color = Color.BLACK
	fade_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(fade_overlay)
	return fade_overlay
