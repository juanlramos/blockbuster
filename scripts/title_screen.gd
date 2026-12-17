extends Control

@onready var start_btn = $MarginContainer/HBoxContainer/VBoxContainer/StartButton

func _ready():
	start_btn.grab_focus()

func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/blockbuster_outside.tscn")


func _on_credito_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/credito.tscn")


func _on_quit_button_pressed() -> void:
	get_tree().quit()
