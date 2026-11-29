class_name Boss
extends CharacterBody2D

signal died

# MOVEMENT STATE
enum State { PATROL, CHARGE }

# THIS IS FOR PATROL BOUNDARIES (segment 4: y=0 to y=750, boss starts in top half)
const PATROL_BOUNDARY_LEFT := 100.0
const PATROL_BOUNDARY_RIGHT := 980.0
const PATROL_BOUNDARY_TOP := 50.0
const PATROL_BOUNDARY_BOTTOM := 350.0

# STATS
@export_group("Movement")
@export var SPEED_PHASE_1: float = 100.0
@export var SPEED_PHASE_2: float = 180.0
@export var CHARGE_SPEED: float = 350.0

var phase := 1
# MOVEMENT
var speed := SPEED_PHASE_1
var direction := 1.0 # 1 = right, -1 = left
var direction_y := 1.0 # vertical:   1 = down,  -1 = up
# SHOOTING
var shoot_timer: Timer = null
var bullet: PackedScene = preload("res://enemies/boss/boss_bullet.tscn")
var player: CharacterBody2D = null
var segment_manager: Node = null
# MOVEMENT STATE
var state := State.PATROL
var charge_timer: Timer = null
var charge_direction := Vector2.ZERO
# MINIONS
var minion_timer: Timer = null
# ENTRANCE
var is_entering := true # Frozen until entrance animation completes

@onready var death_anim: AnimatedSprite2D = $DeathAnim
@onready var boss_die_sound: AudioStreamPlayer = $DieSfx
@onready var health: HealthComponent = $HealthComponent


func _ready() -> void:
	health.damaged.connect(_on_damaged)
	health.died.connect(_die)
	speed = SPEED_PHASE_1
	add_to_group("Enemies")
	player = get_parent().get_node("Player")
	segment_manager = get_parent().get_node("SegmentManager")
	_start_shoot_timer()
	_start_charge_timer()


func _physics_process(_delta: float) -> void:
	if is_entering:
		return
	match state:
		State.PATROL:
			_patrol()
		State.CHARGE:
			velocity = charge_direction * CHARGE_SPEED
	move_and_slide()


## Temporary bridge: bullets and explosions still call this until batch 4.
func take_damage(amount: int = 1) -> void:
	health.take_damage(amount)


func _on_damaged(_amount: int) -> void:
	_flash_damage()
	print("[Boss] Health: %d" % health.current_health)
	if phase == 1 and health.current_health <= health.max_health / 2.0:
		_enter_phase_2()


func _die() -> void:
	velocity = Vector2.ZERO
	is_entering = true
	remove_from_group("Enemies")
	$FeetShape.set_deferred("disabled", true)
	$Hurtbox/CollisionShape2D.set_deferred("disabled", true)
	$FeetHitbox/CollisionShape2D.set_deferred("disabled", true)
	if shoot_timer:
		shoot_timer.stop()
	if charge_timer:
		charge_timer.stop()
	if minion_timer:
		minion_timer.stop()
	$Sprite2D.visible = false
	death_anim.visible = true
	death_anim.play("die")
	boss_die_sound.play()
	await death_anim.animation_finished
	died.emit()
	# No queue_free(): the corpse stays on its last frame until the scene changes.


func _flash_damage() -> void:
	var tween := create_tween()
	tween.set_loops(3)
	tween.tween_property(self, "modulate", Color.RED, 0.05)
	tween.tween_property(self, "modulate", Color.WHITE, 0.05)


func _enter_phase_2() -> void:
	phase = 2
	speed = SPEED_PHASE_2
	print("[Boss] Phase 2 activated!")
	shoot_timer.wait_time = 0.8
	if charge_timer:
		charge_timer.wait_time = randf_range(1.5, 2.5)
	_start_minion_timer()


func _patrol() -> void:
	velocity.x = speed * direction
	velocity.y = speed * direction_y
	if position.x >= PATROL_BOUNDARY_RIGHT:
		direction = -1.0
	elif position.x <= PATROL_BOUNDARY_LEFT:
		direction = 1.0
	if position.y >= PATROL_BOUNDARY_BOTTOM:
		direction_y = -1.0
	elif position.y <= PATROL_BOUNDARY_TOP:
		direction_y = 1.0


func _start_charge() -> void:
	if is_entering or not player:
		return
	state = State.CHARGE
	charge_direction = global_position.direction_to(player.global_position)
	# Calculate duration so the charge actually reaches the player's position
	var dist := global_position.distance_to(player.global_position)
	var duration := clampf(dist / CHARGE_SPEED, 0.3, 1.5)
	# Re-randomize next charge interval
	charge_timer.wait_time = randf_range(2.0, 4.0)
	# Timer to end this charge
	var dur_timer := Timer.new()
	dur_timer.wait_time = duration
	dur_timer.one_shot = true
	dur_timer.timeout.connect(_end_charge)
	dur_timer.timeout.connect(dur_timer.queue_free)
	add_child(dur_timer)
	dur_timer.start()


func _end_charge() -> void:
	state = State.PATROL
	velocity = Vector2.ZERO


func _start_charge_timer() -> void:
	charge_timer = Timer.new()
	charge_timer.wait_time = randf_range(2.0, 4.0)
	charge_timer.one_shot = false
	charge_timer.timeout.connect(_start_charge)
	add_child(charge_timer)
	charge_timer.start()


func _start_shoot_timer() -> void:
	shoot_timer = Timer.new()
	shoot_timer.wait_time = 2.0
	shoot_timer.one_shot = false
	shoot_timer.timeout.connect(_shoot)
	add_child(shoot_timer)
	shoot_timer.start()


func _shoot() -> void:
	if is_entering or not player:
		return
	var new_bullet := bullet.instantiate() as BossBullet
	new_bullet.direction = global_position.direction_to(player.global_position)
	new_bullet.position = global_position
	get_parent().add_child(new_bullet)


func _start_minion_timer() -> void:
	minion_timer = Timer.new()
	minion_timer.wait_time = randf_range(4.0, 8.0)
	minion_timer.one_shot = false
	minion_timer.timeout.connect(_spawn_minion)
	add_child(minion_timer)
	minion_timer.start()


func _spawn_minion() -> void:
	var enemy_scenes := [
		preload("res://enemies/enemy_01/enemy_01.tscn"),
		preload("res://enemies/enemy_02/enemy_02.tscn"),
		preload("res://enemies/enemy_03/enemy_03.tscn"),
	]
	var count := randi_range(1, 2)
	for i: int in range(count):
		var scene: PackedScene = enemy_scenes[randi() % enemy_scenes.size()]
		var minion: EnemyBase = scene.instantiate()
		var entries: Array = segment_manager.SPAWN_ENTRIES[3]
		var entry: Dictionary = entries[randi() % entries.size()]
		minion.position = entry["from"]
		minion.is_entering = true
		var tween := create_tween()
		tween.set_ease(Tween.EASE_OUT)
		tween.set_trans(Tween.TRANS_QUAD)
		tween.tween_property(minion, "position", entry["to"], 0.8)
		var enemy_id := minion.get_instance_id()
		tween.tween_callback(
			func() -> void:
				var e := instance_from_id(enemy_id) as EnemyBase
				if is_instance_valid(e):
					e.is_entering = false
		)
		minion.died.connect(segment_manager.on_enemy_died)
		get_parent().add_child(minion)
		segment_manager.enemies_alive += 1
	minion_timer.wait_time = randf_range(4.0, 8.0)
