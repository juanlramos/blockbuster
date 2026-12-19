extends Area2D

var transition_started: bool = false
@export_file("*.tscn") var next_scene: String = ""

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if transition_started or not (body is Player):
		return

	transition_started = true
	Global.stop_persistent_music()

	var transition := get_tree().current_scene.get_node("Transition/AnimationPlayer") as AnimationPlayer
	transition.play("fade_in")
	await transition.animation_finished
	
	get_tree().change_scene_to_file(next_scene)
	
