extends Control

@onready var restart_btn = $VBoxContainer/RestartBtn

func _ready():
	restart_btn.grab_focus()

func _on_restart_btn_pressed() -> void:
	Global.play_first_level_music()
	Global.reset_player_data()
	get_tree().change_scene_to_file("res://scene/blockbuster_inside.tscn")


func _on_quit_btn_pressed() -> void:
	get_tree().quit()
