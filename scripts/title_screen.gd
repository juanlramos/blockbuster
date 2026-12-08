extends Control



func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/blockbuster_outside.tscn")


func _on_credito_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scene/credito.tscn")


func _on_quit_button_pressed() -> void:
	get_tree().quit()
