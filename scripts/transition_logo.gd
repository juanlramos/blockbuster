extends CanvasLayer

@onready var anim_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	play_and_remove()

func play_and_remove(anim_name: StringName = &"RESET") -> void:
	if anim_player == null or not anim_player.has_animation(anim_name):
		queue_free()
		return

	anim_player.play(anim_name)
	await anim_player.animation_finished

	if is_inside_tree():
		queue_free()
