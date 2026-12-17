extends Area2D

@export var collision: CollisionPolygon2D


func _ready() -> void:
	self.body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body is Player && body.has_method("lose_health"):
		body.lose_health()
		
