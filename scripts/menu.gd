extends CanvasLayer

@onready var resume_btn = $MarginContainer/HBoxContainer/VBoxContainer/ResumeButton

func _ready():
	visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ESC"):
		visible = true
		get_tree().paused = true
		resume_btn.grab_focus()

func _on_restart_button_pressed() -> void:
	Global.reset_player_data()
	get_tree().paused = false
	visible = false
	

func _on_quit_button_pressed() -> void:
	get_tree().quit()
