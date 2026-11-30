class_name Player
extends CharacterBody2D

enum WeaponMode { NORMAL, TRIPLE, RAPID }

# VARIABLES STARTS: *****************************************************
@onready var shoot_sound: AudioStreamPlayer = $GunShotSfx
@onready var camera: Camera2D = $Camera2D
@onready var triple_shot_sound: AudioStreamPlayer = $TripleShotSfx
@onready var rapid_shot_sound: AudioStreamPlayer = $RapidShotSfx
@onready var grenade_throw_sound: AudioStreamPlayer = $GrenadeThrowSfx
@onready var hp_powerup_sound: AudioStreamPlayer = $HpPowerupSfx
@onready var special_ammo_sound: AudioStreamPlayer = $SpecialAmmoSfx
@onready var grenade_pickup_sound: AudioStreamPlayer = $GrenadePickupSfx
var input_enabled := true
var is_jumping := false
var bullet: PackedScene = preload("res://weapons/bullet/bullet.tscn")
var attract_mode := false
var weapon_mode := WeaponMode.NORMAL
var triple_ammo := 0
var rapid_ammo := 0
var grenade_count := 0
var fire_timer := 0.0
const RAPID_FIRE_RATE := 0.12
var grenade_scene: PackedScene = preload("res://weapons/grenade/grenade_projectile.tscn")
@export var speed: float = 250.0
@export var max_triple_ammo := 10
@export var max_rapid_ammo := 30
@export var hp_restore_percent := 15
@export var grenades_per_pickup := 1
var lives := 3
var _blink_tween: Tween
@onready var run_anim: AnimatedSprite2D = $RunAnim
var force_run := false
@onready var death_anim: AnimatedSprite2D = $DeathAnim
@onready var health: HealthComponent = $HealthComponent
#VARIABLES END *******************************************************

# SIGNALS START HERE: ***********************************************
signal attract_game_over
signal ammo_changed(current_ammo: int, max_ammo: int)
signal weapon_mode_changed(mode: int)
signal grenade_count_changed(count: int)
signal lives_changed(new_lives: int)
signal player_respawn_needed
# SIGNALS END ****************************************************

#CONSTANTS STATRS HERE: *************************************************
const LEVEL_HEIGHT = 3000 # Total height of your level in pixels — change this freely
## Invincibility after a hit lasts exactly as long as the blink: loops × 2 × step.
const HIT_BLINK_LOOPS := 12
const HIT_BLINK_STEP := 0.1 # 12 × 2 × 0.1 = 2.4 s
#CONSTANTS END *****************************************************


#Step 1 preload
#FUNCTIONS START HERE: **********************************************************
# Called when the node enters the scen tree for the first time.
func _ready() -> void:
	health.damaged.connect(_on_damaged)
	health.died.connect(_handle_death)
	var vp := get_viewport_rect().size
	# X: lock exactly to screen width — no horizontal scrolling
	camera.limit_left = 0
	camera.limit_right = int(vp.x)
	# Y: level is taller than the screen
	camera.limit_top = 0 # top of the level
	camera.limit_bottom = LEVEL_HEIGHT # bottom of the level


func _handle_death() -> void:
	print("[Player] _handle_death triggered, health: ", health.current_health)
	input_enabled = false
	force_run = false
	if _blink_tween:
		_blink_tween.kill()
		_blink_tween = null
	$Sprite2D.visible = false
	run_anim.visible = false
	death_anim.visible = true
	death_anim.play("die")
	await death_anim.animation_finished
	if attract_mode:
		attract_game_over.emit()
	elif lives > 1:
		lives -= 1
		lives_changed.emit(lives)
		player_respawn_needed.emit()
	else:
		get_tree().change_scene_to_file("res://ui/menus/game_over.tscn")


func _physics_process(delta: float) -> void:
	if input_enabled:
		var direction := Input.get_vector("Move Left", "Move Right", "Move Up", "Move Down")
		velocity = speed * direction
		if fire_timer > 0:
			fire_timer -= delta

		if weapon_mode == WeaponMode.RAPID:
			if Input.is_action_pressed("Fire") and fire_timer <= 0:
				shoot()
				fire_timer = RAPID_FIRE_RATE
		else:
			if Input.is_action_just_pressed("Fire"):
				shoot()

		if Input.is_action_just_pressed("Throw Grenade") and grenade_count > 0:
			_throw_grenade()
		if get_global_mouse_position() < global_position:
			$Gun.flip_v = true
		else:
			$Gun.flip_v = false
	elif not attract_mode:
		velocity = Vector2.ZERO

	move_and_slide()

	# Run animation toggle - only when not dead
	if not health.is_dead:
		if velocity != Vector2.ZERO or force_run:
			if not run_anim.visible:
				$Sprite2D.visible = false
				run_anim.visible = true
				run_anim.play("run_up")
		else:
			if run_anim.visible:
				run_anim.visible = false
				run_anim.stop()
				$Sprite2D.visible = true

	if is_jumping == false:
		$JumpTimer.start()
		is_jumping = true


func _on_damaged(_amount: int) -> void:
	print("Player Health: ", health.current_health)
	_start_hit_invincibility()


func _start_hit_invincibility() -> void:
	health.invincible = true
	if _blink_tween:
		_blink_tween.kill()
	_blink_tween = create_tween()
	_blink_tween.set_loops(HIT_BLINK_LOOPS)
	_blink_tween.tween_callback(func() -> void: visible = false)
	_blink_tween.tween_interval(HIT_BLINK_STEP)
	_blink_tween.tween_callback(func() -> void: visible = true)
	_blink_tween.tween_interval(HIT_BLINK_STEP)
	_blink_tween.finished.connect(_end_hit_invincibility)


func _end_hit_invincibility() -> void:
	health.invincible = false
	visible = true


func shoot() -> void:
	match weapon_mode:
		WeaponMode.NORMAL:
			_fire_bullet(0.0) # 1 damage (default)
			shoot_sound.pitch_scale = randi_range(1, 2)
			shoot_sound.play()
		WeaponMode.TRIPLE:
			_fire_bullet(-15.0, 2, "triple") # ← change 2 to whatever
			_fire_bullet(0.0, 2, "triple")
			_fire_bullet(15.0, 2, "triple")
			_use_special_ammo()
			triple_shot_sound.play()
		WeaponMode.RAPID:
			_fire_bullet(0.0, 3, "rapid") # ← change 1 to whatever
			_use_special_ammo()
			if not rapid_shot_sound.playing:
				rapid_shot_sound.play()


func _fire_bullet(angle_offset_deg: float, damage: int = 1, bullet_type: String = "") -> void:
	var new_bullet := bullet.instantiate() as Bullet
	new_bullet.damage = damage
	new_bullet.bullet_type = bullet_type
	get_parent().add_child(new_bullet)
	new_bullet.global_position = $Gun/Muzzle.global_position
	new_bullet.global_rotation = $Gun.global_rotation + deg_to_rad(angle_offset_deg)


func _use_special_ammo() -> void:
	match weapon_mode:
		WeaponMode.TRIPLE:
			triple_ammo -= 1
			ammo_changed.emit(triple_ammo, max_triple_ammo)
			if triple_ammo <= 0:
				weapon_mode = WeaponMode.NORMAL
				weapon_mode_changed.emit(WeaponMode.NORMAL)
		WeaponMode.RAPID:
			rapid_ammo -= 1
			ammo_changed.emit(rapid_ammo, max_rapid_ammo)
			if rapid_ammo <= 0:
				weapon_mode = WeaponMode.NORMAL
				weapon_mode_changed.emit(WeaponMode.NORMAL)


func take_powerup(type: Powerup.Type) -> void:
	match type:
		Powerup.Type.TRIPLE_SHOT:
			weapon_mode = WeaponMode.TRIPLE
			triple_ammo = max_triple_ammo
			ammo_changed.emit(triple_ammo, max_triple_ammo)
			weapon_mode_changed.emit(WeaponMode.TRIPLE)
			special_ammo_sound.play()
		Powerup.Type.RAPID_SHOT:
			weapon_mode = WeaponMode.RAPID
			rapid_ammo = max_rapid_ammo
			ammo_changed.emit(rapid_ammo, max_rapid_ammo)
			weapon_mode_changed.emit(WeaponMode.RAPID)
			special_ammo_sound.play()
		Powerup.Type.HP_FILL:
			health.heal(int(health.max_health * hp_restore_percent / 100.0))
			hp_powerup_sound.play()
		Powerup.Type.GRENADE:
			grenade_count += grenades_per_pickup
			grenade_count_changed.emit(grenade_count)
			grenade_pickup_sound.play()


func _throw_grenade() -> void:
	var g := grenade_scene.instantiate() as GrenadeProjectile
	get_parent().add_child(g)
	g.global_position = $Gun/Muzzle.global_position
	g.direction = global_position.direction_to(get_global_mouse_position())
	grenade_count -= 1
	grenade_count_changed.emit(grenade_count)
	grenade_throw_sound.play()


func _on_jump_timer_timeout() -> void:
	$AnimationPlayer.play("jump")


func _on_animation_player_animation_finished(_anim_name: StringName) -> void:
	is_jumping = false


func respawn() -> void:
	if _blink_tween:
		_blink_tween.kill()
		_blink_tween = null
	health.reset()
	modulate = Color.WHITE
	visible = true
	death_anim.visible = false
	$Sprite2D.visible = true
	run_anim.visible = false
	health.invincible = true
	_blink_tween = create_tween()
	_blink_tween.set_loops()
	_blink_tween.tween_callback(func() -> void: visible = false)
	_blink_tween.tween_interval(0.15)
	_blink_tween.tween_callback(func() -> void: visible = true)
	_blink_tween.tween_interval(0.15)


func end_invincibility() -> void:
	if _blink_tween:
		_blink_tween.kill()
		_blink_tween = null
	health.invincible = false
	visible = true


func set_camera_bottom_limit(y: float) -> void:
	camera.limit_bottom = int(y)


func set_camera_top_limit(y: float) -> void:
	camera.limit_top = int(y)
#FUNCTIONS END HERE **************************************************
