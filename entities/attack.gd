extends Area2D

@export var damage: int = 1
@export var enemy: StalkerEnemy

var is_attacking: bool = false

func _ready() -> void:
	if not enemy and get_parent() is StalkerEnemy:
		enemy = get_parent()
	self.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if is_attacking:
		return
	if body is Player:
		is_attacking = true
		if enemy and enemy.has_method("attack"):
			enemy.attack()

		if is_instance_valid(body) and body.has_method("lose_health"):
			body.lose_health()

		is_attacking = false
