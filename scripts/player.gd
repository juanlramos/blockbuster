extends CharacterBody2D
class_name Player

const FALL_SOUND: AudioStream = preload("res://audio/sfx/fall.mp3")
const HURT_SOUND: AudioStream = preload("res://audio/sfx/hurt.mp3")

@export var player_sprite: AnimatedSprite2D
@export var player_collider: CollisionShape2D

#const SPEED = 30.0
#const JUMP_VELOCITY = -300.0

@export var start_health := 3
@export var refill_health_in_tutorial := false
var health : int
signal health_changed(health)

var cd : int = 0
signal cd_changed(cd)

#movimentação
@export var max_speed: float = 150.0
@export var time_to_max_speed: float = 0.2
@export var time_to_zero_speed: float = 0.2

#onready
@onready var fala_label: Label = $Fala
@onready var dust_particles: GPUParticles2D = $GPUParticles2D
@onready var jump_sound: AudioStreamPlayer = get_node_or_null("JumpSound") as AudioStreamPlayer
@onready var enemy_stomp_sound: AudioStreamPlayer = get_node_or_null("EnemyStompSound") as AudioStreamPlayer


#pulo
@export var jump_height: float = 1

#pulo duplo talvez
@export var jumps: int = 1

#força em que o jogador vai ser puxado para baixo
@export var gravity_scale: float = 20.0
@export var terminal_velocity: float = 500.0
@export var descending_gravity_factor: float = 1.3


#Corte de força do pulo
@export var short_hop: bool = true
@export var jump_variable: float = 2

#coyote e buffering
@export var coyote_time: float = 0.1
@export var jump_buffering: float = 0.1

#Corner cutting
@export var correction_amount: float = 1.5
@export var left_raycast: RayCast2D
@export var middle_raycast: RayCast2D
@export var right_raycast: RayCast2D

@export var tutorial: bool = true


#crouch?



#variaveis
var applied_gravity: float
var max_speed_lock: float
var applied_terminal_velocity: float

var friction: float
var acceleration: float
var deceleration: float
var instant_accel: bool = false
var instant_stop: bool = false

var jump_magnitude: float = 100.0
var jump_count: int
var jump_pressed: bool = false
var coyote_active: bool = false
var dash_magnitude: float
var gravity_active: bool = true
var was_on_floor: bool = true

var was_moving_r: bool
var was_pressing_r: bool
var movement_input_monitoring: Vector2 = Vector2(true, true)

var gdelta: float = 1
var dset = false

var collider_scale_lock_y
var collider_pos_lock_y


var damage_hop_velocity: float = 0.0
@export var invulnerability_time: float = 1.0
var is_invulnerable: bool = false
var is_attacking: bool = false
var _attack_state_id: int = 0

#anim tem praticamente a mesma função anterior
var anim
var col
var anim_scale_lock : Vector2

#inputs
var left_hold
var left_tap
var left_release
var right_hold
var right_tap
var right_release
var jump_tap
var jump_release

var can_control : bool = true
var coyote_timer_id: int = 0

func _ready():
	was_moving_r = true
	anim = player_sprite
	col = player_collider

	if Global.has_saved_state:
		health = Global.player_health
		cd = Global.player_cds
	else:
		health = start_health
		cd = 0

	emit_signal("health_changed", health)
	emit_signal("cd_changed", cd)
	_update_data()
	
func _update_data():
	acceleration = max_speed / time_to_max_speed
	deceleration = -max_speed / time_to_zero_speed

	jump_magnitude = 400.0 * jump_height 
	jump_count = jumps
	
	max_speed_lock = max_speed
	anim_scale_lock = abs(anim.scale)
	collider_scale_lock_y = col.scale.y
	collider_pos_lock_y = col.position.y
	
	max_speed_lock = max_speed
	
	anim_scale_lock = abs(anim.scale)
	collider_scale_lock_y = col.scale.y
	collider_pos_lock_y = col.position.y
	
	if time_to_max_speed == 0:
		instant_accel = true
		time_to_max_speed = 1
	elif time_to_max_speed < 0:
		time_to_max_speed = abs(time_to_max_speed)
		instant_accel = false
	else:
		instant_accel = false
		
	if time_to_zero_speed == 0:
		instant_stop = true
		time_to_zero_speed = 1
	elif time_to_max_speed < 0:
		time_to_max_speed = abs(time_to_max_speed)
		instant_stop = false
	else:
		instant_stop = false
	
	coyote_time = abs(coyote_time)
	jump_buffering = abs(jump_buffering)
	
func _process(_delta):
	#directions
	if right_hold:
		anim.scale.x = anim_scale_lock.x
	if left_hold:
		anim.scale.x = anim_scale_lock.x * -1
	
	#walk
	if abs(velocity.x) > 0.1 and is_on_floor():
		anim.speed_scale = abs(velocity.x / 150)
		anim.play("run")
	elif abs(velocity.x) < 0.1 and is_on_floor():
		anim.speed_scale = 1
		anim.play("idle")
		
	#jump
	if velocity.y < 0:
		anim.speed_scale = 1
		anim.play("jump")
		
	#if velocity.y > 40:
	#	anim.speed_scale = 1
	#	anim.play("falling")

func _physics_process(delta):
	
	if not can_control: return
	
	if !dset:
		gdelta = delta
		dset = true

		
	left_hold = Input.is_action_pressed("move_left")
	right_hold = Input.is_action_pressed("move_right")
	left_tap = Input.is_action_just_pressed("move_left")
	right_tap = Input.is_action_just_pressed("move_right")
	left_release = Input.is_action_just_released("move_left")
	right_release = Input.is_action_just_released("move_right")
	jump_tap = Input.is_action_just_pressed("jump")
	jump_release = Input.is_action_just_released("jump")
	#movimento direita e esquerda
	if right_hold and left_hold and movement_input_monitoring:
		if !instant_stop:
			_decelerate(delta, false)
		else:
			velocity.x = -0.1
	elif right_hold and movement_input_monitoring.x:
		if velocity.x > max_speed or instant_accel:
			velocity.x = max_speed
		else:
			velocity.x += acceleration * delta
		if velocity.x < 0:
			if !instant_stop:
				_decelerate(delta, false)
			else:
				velocity.x = -0.1
	elif left_hold and movement_input_monitoring.y:
		if velocity.x < -max_speed or instant_accel:
			velocity.x = -max_speed
		else:
			velocity.x -= acceleration * delta
		if velocity.x > 0:
			if !instant_stop:
				_decelerate(delta, false)
			else:
				velocity.x = 0.1
	
	if velocity.x > 0:
		was_moving_r = true
	elif velocity.x < 0:
		was_moving_r = false
		
	if right_tap:
		was_pressing_r = true
	if left_tap:
		was_pressing_r = false
	
	#particulas no pe
	dust_particles.emitting = abs(velocity.x) > 10 and is_on_floor()
	
	max_speed = max_speed_lock
	col.scale.y = collider_scale_lock_y
	col.position.y = collider_pos_lock_y
	
	if !(left_hold or right_hold):
		if !instant_stop:
			_decelerate(delta, false)
		else:
			velocity.x = 0

	#pulo
	if velocity.y > 0:
		applied_gravity = gravity_scale * descending_gravity_factor * 60
	else:
		applied_gravity = gravity_scale * 60
	
	if gravity_active:
		if not is_on_floor():
			velocity.y += applied_gravity * delta
		else:
			velocity.y = 0.0

		if velocity.y > terminal_velocity:
			velocity.y = terminal_velocity

	if short_hop and jump_release and velocity.y < 0:
		velocity.y = velocity.y / jump_variable
		
	var just_left_floor = was_on_floor and not is_on_floor()
	
	if is_on_floor():
		jump_count = jumps
		coyote_active = true
		was_on_floor = true
		if jump_pressed:
			_jump()
	else:
		if just_left_floor and coyote_time > 0:
			_coyote_time()
		
		was_on_floor = false

	if jump_tap:
		if coyote_active:
			coyote_active = false
			_jump()
		if jump_buffering > 0:
			jump_pressed = true
			_buffer_jump()
		elif jump_buffering == 0 and coyote_time == 0 and is_on_floor():
			_jump()
	
	#corner cutting
	if velocity.y < 0 and left_raycast.is_colliding() and !right_raycast.is_colliding() and !middle_raycast.is_colliding():
		position.x += correction_amount
	if velocity.y < 0 and !left_raycast.is_colliding() and right_raycast.is_colliding() and !middle_raycast.is_colliding():
		position.x -= correction_amount
		
	if damage_hop_velocity != 0.0:
		velocity.y = damage_hop_velocity
		damage_hop_velocity = 0.0
		was_on_floor = false
		coyote_active = false
		
	move_and_slide()
	
func _buffer_jump():
	await get_tree().create_timer(jump_buffering).timeout
	jump_pressed = false
	
func _coyote_time():
	coyote_timer_id += 1
	var current_id = coyote_timer_id
	
	await get_tree().create_timer(coyote_time).timeout
	
	if current_id == coyote_timer_id:
		coyote_active = false
		
func _jump():
	if jump_count > 0:
		velocity.y = -jump_magnitude
		jump_count += -1
		jump_pressed = false
		if jump_sound:
			jump_sound.play()
	
func _input_pause_reset(time):
	await get_tree().create_timer(time).timeout
	movement_input_monitoring = Vector2(true, true)
	
func _decelerate(delta, vertical):
	if !vertical:
		if (abs(velocity.x) > 0) and (abs(velocity.x) <= abs(deceleration * delta)):
			velocity.x = 0 
		elif velocity.x > 0:
			velocity.x += deceleration * delta
		elif velocity.x < 0:
			velocity.x -= deceleration * delta
	elif vertical and velocity.y > 0:
		velocity.y += deceleration * delta
	
func _pause_gravity(time):
	gravity_active = false
	await get_tree().create_timer(time).timeout
	gravity_active = true
	
func _place_holder():
	print("")

func handle_fall(checkpoint: Node2D = null) -> void:
	Global.play_sound_effect(FALL_SOUND)
	visible = false
	can_control = false
	
	lose_health()
	reset_player(checkpoint)
	
	
#falta adicionar para selecionar apenas os checkpoints que ele já passou e não por distancia.
func reset_player(checkpoint: Node2D = null) -> void:
	if is_instance_valid(checkpoint):
		global_position = checkpoint.global_position
	else:
		var checkpoints = get_tree().get_nodes_in_group("checkpoints")

		if checkpoints.size() > 0:
			var closest_checkpoint = checkpoints[0]
			var min_distance = global_position.distance_to(closest_checkpoint.global_position)

			for cp in checkpoints:
				var distance = global_position.distance_to(cp.global_position)
				if distance < min_distance:
					min_distance = distance
					closest_checkpoint = cp

			global_position = closest_checkpoint.global_position
	
	velocity = Vector2.ZERO
	visible = true
	can_control = true
	
func change_talk(novo_texto: String) -> void:
	fala_label.text = novo_texto

func lose_health():
	if is_invulnerable:
		return

	health -= 1
	if tutorial and refill_health_in_tutorial and health <= 0:
		change_talk("Não da pra morrer no tutorial né")
		health = 3
	emit_signal("health_changed", health)

	if health <= 0 and tutorial:
		change_talk("Não da pra morrer no tutorial né")
	elif health <= 0:
		Global.stop_persistent_music()
		get_tree().call_deferred("change_scene_to_file", "res://scene/game_over.tscn")
	else:
		damage_hop_velocity = -jump_magnitude * 0.3
		if is_on_floor():
			position.y -= 1.0

	if health > 0:
		_start_invulnerability(invulnerability_time)

func hurt_by_enemy() -> void:
	if is_invulnerable:
		return

	Global.play_sound_effect(HURT_SOUND)
	lose_health()

func health_collected():
	Global.play_sound_effect(Global.COLLECT_SOUND)
	health += 1
	Global.save_player_data(health, cd)
	emit_signal("health_changed", health)

func cd_collected():
	Global.play_sound_effect(Global.COLLECT_SOUND)
	cd += 1
	Global.save_player_data(health, cd)
	emit_signal("cd_changed", cd)
	
func start_attack() -> void:
	_attack_state_id += 1
	is_attacking = true

func end_attack(grace_delay: float = 0.08) -> void:
	_attack_state_id += 1
	var current_id := _attack_state_id
	if grace_delay > 0.0:
		await get_tree().create_timer(grace_delay).timeout
		if not is_inside_tree() or current_id != _attack_state_id:
			return
	is_attacking = false

func apply_stomp_bounce(bounce_speed: float = -320.0, grace_time: float = 0.15) -> void:
	damage_hop_velocity = bounce_speed
	jump_count = max(jump_count, 1)
	start_attack()
	if grace_time > 0.0:
		end_attack(grace_time)
	else:
		end_attack(0.0)

func play_enemy_stomp_sound() -> void:
	if enemy_stomp_sound:
		enemy_stomp_sound.play()

func _start_invulnerability(duration: float) -> void:
	is_invulnerable = true
	var elapsed := 0.0
	var blink_interval := 0.1

	while elapsed < duration:
		if anim:
			anim.visible = not anim.visible
		await get_tree().create_timer(blink_interval).timeout
		elapsed += blink_interval
		if not is_inside_tree():
			return

	if anim:
		anim.visible = true
	is_invulnerable = false
