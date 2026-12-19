extends Control

@onready var restart_btn: Button = $VBoxContainer/RestartBtn
@onready var cd_label: Label = $VBoxContainer2/CD/Label

func _ready() -> void:
	_update_cd_display()
	restart_btn.call_deferred("grab_focus")

func _update_cd_display() -> void:
	var cds := 0
	if typeof(Global) != TYPE_NIL and "player_cds" in Global:
		cds = int(Global.player_cds)
	elif get_tree().has_meta("player_cd"):
		cds = int(get_tree().get_meta("player_cd"))

	if cd_label != null:
		cd_label.text = "x " + str(cds)

func _on_restart_btn_pressed() -> void:
	Global.play_first_level_music()
	Global.reset_player_data()
	get_tree().change_scene_to_file("res://scene/blockbuster_outside.tscn")


func _on_quit_btn_pressed() -> void:
	get_tree().quit()
