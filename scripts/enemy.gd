extends CharacterBody2D
class_name Enemy

@export var speed: float = 145.0
@export var patrol_speed: float = 80.0
@export var health: int = 1
@export var health_max: int = 3
@export var is_chasing: bool = true
@export var forever_chase: bool = true
@export var gravity: float = 900.0
@export var knockback_force: float = 200.0
@export var jump_velocity: float = -340.0
@export var patrol_pause_time: float = 0.0
@export var turn_cooldown: float = 0.3
@export var ledge_lookahead_x: float = 16.0
@export var ledge_ray_length: float = 28.0
@export var turn_only_at_edges_or_walls: bool = true

var dead: bool = false
var taking_damage: bool = false
var dealing_damage: bool = false
var dir: Vector2 = Vector2.RIGHT

var _hurt_timer: float = 0.0
var _attack_timer: float = 0.0
var _patrol_pause_timer: float = 0.0
var _turn_cooldown_timer: float = 0.0
var _floor_grace_timer: float = 0.0
var _death_started: bool = false
var _blink_id: int = 0

var player: Player
var player_in_area: bool = false
var hitbox: Area2D

@onready var wall_raycast: RayCast2D = $WallRayCast
@onready var floor_raycast: RayCast2D = get_node_or_null("FloorRayCast")
@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var direction_timer: Timer = get_node_or_null("DirectionTimer")

func _ready() -> void:
	health = clampi(health, 0, health_max)
	if dir.x == 0.0:
		dir = Vector2.RIGHT
	_setup_floor_raycast()
	player = get_tree().get_first_node_in_group("player") as Player

	for child in get_children():
		if child is Area2D:
			hitbox = child as Area2D
			break

func _setup_floor_raycast() -> void:
	if not floor_raycast:
		floor_raycast = RayCast2D.new()
		floor_raycast.name = "FloorRayCast"
		floor_raycast.collision_mask = collision_mask
		add_child(floor_raycast)
	floor_raycast.enabled = true
	floor_raycast.target_position = Vector2(0.0, ledge_ray_length)

func _physics_process(delta: float) -> void:
	_update_state_timers(delta)

	if is_on_floor():
		_floor_grace_timer = 0.08
	elif _floor_grace_timer > 0.0:
		_floor_grace_timer -= delta

	_update_raycasts()

	if not is_on_floor():
		velocity.y += gravity * delta
	elif is_chasing and not dead and not taking_damage and not dealing_damage:
		_chase_jump()

	move(delta)
	_update_facing()
	handle_animation()
	move_and_slide()
	_resolve_standing_on_player()

	if not is_chasing and not dead and not taking_damage and _turn_cooldown_timer <= 0.0:
		var hit_wall: bool = _is_real_wall()
		var grounded: bool = is_on_floor() or _floor_grace_timer > 0.0
		var reached_ledge: bool = grounded and floor_raycast != null and not floor_raycast.is_colliding()
		if hit_wall or reached_ledge:
			_flip_patrol_direction(true)

func _update_facing() -> void:
	if dir.x == 0.0:
		return

	var facing_left: bool = dir.x < 0.0
	anim_sprite.flip_h = facing_left

	if hitbox:
		var s: float = absf(hitbox.scale.x)
		hitbox.scale.x = -s if facing_left else s

func _update_raycasts() -> void:
	var facing_sign: float = sign(dir.x) if dir.x != 0.0 else 1.0

	if wall_raycast:
		wall_raycast.target_position.x = abs(wall_raycast.target_position.x) * facing_sign

	if floor_raycast:
		floor_raycast.position.x = abs(ledge_lookahead_x) * facing_sign
		floor_raycast.target_position = Vector2(0.0, ledge_ray_length)
		floor_raycast.force_raycast_update()

func _is_real_wall() -> bool:
	for i in get_slide_collision_count():
		var c: KinematicCollision2D = get_slide_collision(i)
		if c.get_collider() is Player:
			continue
		if abs(c.get_normal().x) > 0.7:
			return true

	if wall_raycast and wall_raycast.is_colliding():
		return not (wall_raycast.get_collider() is Player)

	return false

func _update_state_timers(delta: float) -> void:
	if taking_damage and not dead:
		_hurt_timer -= delta
		if _hurt_timer <= 0.0:
			taking_damage = false

	if dealing_damage and not dead:
		_attack_timer -= delta
		if _attack_timer <= 0.0:
			dealing_damage = false

	if _patrol_pause_timer > 0.0:
		_patrol_pause_timer -= delta

	if _turn_cooldown_timer > 0.0:
		_turn_cooldown_timer -= delta

func move(delta: float) -> void:
	if forever_chase:
		player_in_area = true

	if dead:
		velocity.x = move_toward(velocity.x, 0.0, speed * 4.0 * delta)
		return

	if taking_damage:
		velocity.x = move_toward(velocity.x, 0.0, knockback_force * 2.0 * delta)
		return

	if is_chasing:
		if not is_instance_valid(player):
			player = get_tree().get_first_node_in_group("player") as Player

		if is_instance_valid(player):
			var dx: float = player.global_position.x - global_position.x
			var dy: float = player.global_position.y - global_position.y

			var dead_zone: float = 6.0
			if dy < -24.0:
				dead_zone = 14.0

			var standing_on_player := _is_standing_on_player()
			if abs(dx) <= dead_zone and not standing_on_player:
				velocity.x = move_toward(velocity.x, 0.0, speed * 8.0 * delta)
			else:
				var horizontal_dir: float = sign(dx) if not standing_on_player else dir.x
				velocity.x = horizontal_dir * speed
				dir.x = horizontal_dir
		else:
			velocity.x = 0.0
	else:
		_patrol(delta)

func _patrol(delta: float) -> void:
	if _patrol_pause_timer > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, patrol_speed * 8.0 * delta)
		return

	if dir.x == 0.0:
		dir = choose([Vector2.LEFT, Vector2.RIGHT])

	var grounded: bool = is_on_floor() or _floor_grace_timer > 0.0
	if grounded and floor_raycast != null and not floor_raycast.is_colliding() and _turn_cooldown_timer <= 0.0:
		_flip_patrol_direction(true)

	velocity.x = dir.x * patrol_speed

func _flip_patrol_direction(pause_briefly: bool = false) -> void:
	dir.x = -dir.x if dir.x != 0.0 else 1.0
	_turn_cooldown_timer = turn_cooldown
	_update_raycasts()

	position.x += dir.x * 2.0
	velocity.x = dir.x * patrol_speed

	if pause_briefly and patrol_pause_time > 0.0:
		_patrol_pause_timer = patrol_pause_time

func _on_direction_timer_timeout() -> void:
	if direction_timer:
		direction_timer.wait_time = choose([1.5, 2.0, 2.5])

	if turn_only_at_edges_or_walls:
		return

	if not is_chasing and not taking_damage and not dead and _turn_cooldown_timer <= 0.0:
		var next_dir: Vector2 = choose([Vector2.RIGHT, Vector2.LEFT])
		if next_dir.x != dir.x:
			dir = next_dir
			_turn_cooldown_timer = turn_cooldown
			_update_raycasts()
			if patrol_pause_time > 0.0:
				_patrol_pause_timer = patrol_pause_time
		else:
			_flip_patrol_direction(false)

func choose(array: Array):
	array.shuffle()
	return array.front()

func handle_animation() -> void:
	if dead:
		if not _death_started:
			_death_started = true
			handle_death()
		return

	if dealing_damage:
		if anim_sprite.animation != "attack":
			anim_sprite.play("attack")
		return

	if abs(velocity.x) > 1.0:
		var move_anim: StringName = &"walk" if (not is_chasing and anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("walk")) else &"run"
		if anim_sprite.animation != move_anim:
			anim_sprite.play(move_anim)
	else:
		if anim_sprite.animation != "idle" and anim_sprite.sprite_frames and anim_sprite.sprite_frames.has_animation("idle"):
			anim_sprite.play("idle")
		elif anim_sprite.animation != "run":
			anim_sprite.play("run")

func handle_death() -> void:
	queue_free()

func _start_blink(duration: float, interval: float = 0.1) -> void:
	_blink_id += 1
	var current_id: int = _blink_id
	var elapsed: float = 0.0

	while elapsed < duration:
		if not is_inside_tree() or dead or current_id != _blink_id:
			break
		anim_sprite.visible = not anim_sprite.visible
		await get_tree().create_timer(interval).timeout
		elapsed += interval

	if is_instance_valid(anim_sprite) and current_id == _blink_id:
		anim_sprite.visible = true

func attack() -> void:
	if dead:
		return
	dealing_damage = true
	_attack_timer = 0.6

func jump() -> void:
	if is_on_floor() and not dead and not taking_damage and not dealing_damage:
		velocity.y = jump_velocity

func take_damage(amount: int = 1, source_position: Vector2 = Vector2.ZERO) -> void:
	if dead or taking_damage:
		return

	health = maxi(health - amount, 0)
	velocity.y = -120.0

	if source_position != Vector2.ZERO:
		var push_dir: float = sign(global_position.x - source_position.x)
		if push_dir == 0.0:
			push_dir = -dir.x if dir.x != 0.0 else -1.0
		velocity.x = push_dir * knockback_force

	if health <= 0:
		dead = true
		taking_damage = false
		dealing_damage = false
		return

	taking_damage = true
	_hurt_timer = 0.8
	_start_blink(_hurt_timer)

func _chase_jump() -> void:
	if not is_instance_valid(player):
		return

	var dy: float = player.global_position.y - global_position.y

	var wall_ahead: bool = wall_raycast != null \
		and wall_raycast.is_colliding() \
		and not (wall_raycast.get_collider() is Player)
	var gap_ahead: bool = floor_raycast != null and not floor_raycast.is_colliding()

	if wall_ahead:
		velocity.y = jump_velocity
		return

	if gap_ahead and dy < 16.0:
		velocity.y = jump_velocity

func _is_standing_on_player() -> bool:
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		if c.get_collider() is Player and c.get_normal().y < -0.5:
			return true
	return false

func _resolve_standing_on_player() -> void:
	if dead or taking_damage or not _is_standing_on_player():
		return

	var push_sign := 1.0
	if is_instance_valid(player):
		var diff_x := global_position.x - player.global_position.x
		if absf(diff_x) > 0.5:
			push_sign = sign(diff_x)
		elif dir.x != 0.0:
			push_sign = sign(dir.x)

	dir.x = push_sign
	velocity.x = push_sign * maxf(speed, knockback_force * 0.8)
	position.x += push_sign * 3.0
