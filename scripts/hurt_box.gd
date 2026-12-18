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
	if not is_instance_valid(enemy) or enemy.dead:
		return

	if player_node.is_attacking:
		enemy.take_damage(damage, player_node.global_position)
	else:
		enemy.attack()
		player_node.hurt_by_enemy()

	if not is_inside_tree():
		return

	_on_cooldown = true
	var tree := get_tree()
	if tree == null:
		_on_cooldown = false
		return

	await tree.create_timer(hit_cooldown).timeout

	if is_instance_valid(self) and is_inside_tree():
		_on_cooldown = false
