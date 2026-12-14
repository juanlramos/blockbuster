extends Area2D

@export var damage: int = 1
@export var enemy: Enemy
@export var hit_cooldown: float = 0.4

var _on_cooldown: bool = false

func _ready() -> void:
	if not enemy and get_parent() is Enemy:
		enemy = get_parent() as Enemy

func _physics_process(_delta: float) -> void:
	if _on_cooldown:
		return

	for body in get_overlapping_bodies():
		if body is Player:
			_hit_player(body as Player)
			break

func _hit_player(player_node: Player) -> void:
	if enemy.dead:
		return

	var player_is_attacking: bool = bool(player_node.get("is_attacking"))

	if player_is_attacking:
		if enemy.has_method("take_damage"):
			enemy.take_damage(damage, player_node.global_position)
	else:
		if enemy.has_method("attack"):
			enemy.attack()
		if player_node.has_method("lose_health"):
			player_node.lose_health()

	_on_cooldown = true
	await get_tree().create_timer(hit_cooldown).timeout
	_on_cooldown = false
