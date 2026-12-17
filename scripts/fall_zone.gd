extends Area2D

@export var checkpoint_path: NodePath

var assigned_checkpoint: Node2D

func _ready() -> void:
	self.body_entered.connect(_on_body_entered)
	if not checkpoint_path.is_empty():
		assigned_checkpoint = get_node_or_null(checkpoint_path) as Node2D

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("handle_fall"):
		body.handle_fall(assigned_checkpoint)
