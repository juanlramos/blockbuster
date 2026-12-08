extends Control

@onready var player = get_node("../../Player")

@onready var health_label = $PopCorn/Label
@onready var cd_label = $CD/Label

func _ready():
	if player:
		player.health_changed.connect(_on_health_changed)
		player.cd_changed.connect(_on_cd_changed)
		health_label.text = "x " + str(player.health)
		cd_label.text = "x " + str(player.cd)

func _on_health_changed(new_health: int):
	health_label.text = "x " + str(new_health)

func _on_cd_changed(new_cd: int):
	cd_label.text = "x " + str(new_cd)
