extends CharacterBody2D

class_name StalkerEnemy

@export var speed: float = 120.0
@export var health: int = 1
@export var health_max: float = 1.0
@export var is_chasing: bool = true
@export var forever_chase: bool = true
@export var gravity: float = 900.0
@export var knockback_force: float = 200.0

var dead: bool = false
var taking_damage: bool = false
var dealing_damage: bool = false
var is_roaming: bool = true
var dir: Vector2 = Vector2.RIGHT

var player: Player
var player_in_area: bool = false

@export var jump_velocity: float = -340.0
@onready var wall_raycast: RayCast2D = $WallRaycast

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Player

func _physics_process(delta: float) -> void:
	if wall_raycast:
		wall_raycast.target_position.x = abs(wall_raycast.target_position.x) * sign(dir.x if dir.x != 0.0 else 1.0)

	if not is_on_floor():
		velocity.y += gravity * delta
	elif wall_raycast and wall_raycast.is_colliding() and not dead and not taking_damage and not dealing_damage:
		velocity.y = jump_velocity

	move(delta)
	handle_animation()
	move_and_slide()

func move(_delta: float) -> void:
	if forever_chase:
		player_in_area = true

	if dead:
		velocity.x = 0.0
		return

	if is_chasing and not taking_damage:
		if not is_instance_valid(player):
			player = get_tree().get_first_node_in_group("player") as Player

		if is_instance_valid(player):
			var horizontal_dir: float = sign(player.global_position.x - global_position.x)
			velocity.x = horizontal_dir * speed
			if horizontal_dir != 0.0:
				dir.x = horizontal_dir
		else:
			velocity.x = 0.0
	elif not is_chasing:
		velocity.x = dir.x * speed

	is_roaming = true

func _on_direction_timer_timeout() -> void:
	$DirectionTimer.wait_time = choose([1.5, 2.0, 2.5])
	if not is_chasing:
		dir = choose([Vector2.RIGHT, Vector2.LEFT])
		velocity.x = 0.0

func choose(array: Array):
	array.shuffle()
	return array.front()

func handle_animation() -> void:
	var anim_sprite := $AnimatedSprite2D

	if not dead and not taking_damage and not dealing_damage:
		anim_sprite.play("run")
		if dir.x < 0.0:
			anim_sprite.flip_h = true
		elif dir.x > 0.0:
			anim_sprite.flip_h = false
	elif not dead and taking_damage and not dealing_damage:
		anim_sprite.play("hurt")
		await get_tree().create_timer(0.8).timeout
		taking_damage = false
	elif not dead and not taking_damage and dealing_damage:
		anim_sprite.play("attack")
		await get_tree().create_timer(0.6).timeout
		dealing_damage = false
	elif dead and is_roaming:
		is_roaming = false
		anim_sprite.play("death")
		await get_tree().create_timer(1.0).timeout
		handle_death()

func handle_death() -> void:
	queue_free()

func attack():
	dealing_damage = true

func jump() -> void:
	if is_on_floor() and not dead and not taking_damage and not dealing_damage:
		velocity.y = jump_velocity
		
