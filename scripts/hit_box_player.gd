extends Area2D

@export var damage: int = 1
@export var bounce_velocity: float = -320.0
@export var stomp_cooldown: float = 0.15

var _player: Player
var _on_cooldown: bool = false

func _ready() -> void:
	_player = _find_player()
	body_entered.connect(_on_body_entered)

func _find_player() -> Player:
	if get_parent() is Player:
		return get_parent() as Player
	if owner is Player:
		return owner as Player
	return get_tree().get_first_node_in_group("player") as Player

func _on_body_entered(body: Node2D) -> void:
	if _on_cooldown:
		return

	if body is Enemy:
		var enemy_node: Enemy = body as Enemy
		if enemy_node.dead:
			return

		if not is_instance_valid(_player):
			return

		var is_above: bool = global_position.y < enemy_node.global_position.y - 4.0

		if is_above:
			_on_cooldown = true
			_player.play_enemy_stomp_sound()

			if enemy_node.has_method("take_damage"):
				enemy_node.take_damage(damage, _player.global_position)

			_player.damage_hop_velocity = bounce_velocity

			await get_tree().create_timer(stomp_cooldown).timeout
			_on_cooldown = false
