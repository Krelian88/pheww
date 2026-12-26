class_name EnemyBase
extends CharacterBody2D

# SIGNALS START HERE: *****************************
signal died(points: int) # ← declares the signal
# SIGNALS END ************************************

# VARIABLES START HERE: ******************************
@export var data: EnemyData
var speed: float = 0.0
var is_entering := false
var _pause_timer := -1.0 # -1 means not yet initialised
var _is_paused := false
var points: int = 0
@onready var die_sound: AudioStreamPlayer = $DieSfx
@onready var death_anim: AnimatedSprite2D = $DeathAnim
@onready var walk_anim: AnimatedSprite2D = $WalkAnim
@onready var health: HealthComponent = $HealthComponent
# VARIABLES END *************************************


# FUNCTIONS START HERE: ****************************
func _ready() -> void:
	health.max_health = data.max_health
	health.reset() # HealthComponent was ready first, so refill it with the data's max
	$ContactHitbox.damage = data.contact_damage
	$DropComponent.coins = data.coins
	speed = data.speed
	points = data.points
	health.died.connect(_on_died)
	$Sprite2D.visible = false
	walk_anim.visible = true
	walk_anim.play("walk")


func _on_died() -> void:
	is_entering = true
	$CollisionShape2D.set_deferred("disabled", true)
	$Hurtbox/CollisionShape2D.set_deferred("disabled", true)
	$ContactHitbox/CollisionShape2D.set_deferred("disabled", true)
	$Sprite2D.visible = false
	walk_anim.visible = false
	death_anim.visible = true
	death_anim.play("die")
	die_sound.pitch_scale = randf_range(0.8, 1.3)
	die_sound.play()
	died.emit(points)
	await death_anim.animation_finished
	queue_free()


func _physics_process(delta: float) -> void:
	if is_entering:
		return
	# Initialise on first active frame with a random offset so enemies are out of sync
	if _pause_timer < 0:
		_pause_timer = randf_range(0.5, 4.0)
	_pause_timer -= delta
	if _pause_timer <= 0:
		_is_paused = !_is_paused
		if _is_paused:
			_pause_timer = randf_range(0.3, 1.0) # pause duration
		else:
			_pause_timer = randf_range(1.0, 3.5) # move duration
	var player := get_parent().get_node("Player") as Player
	if player and not _is_paused and player.input_enabled:
		var direction := global_position.direction_to(player.global_position)
		velocity = speed * direction
	else:
		velocity = Vector2.ZERO
	if global_position.x < 50:
		velocity.x = max(velocity.x, 0.0)
	elif global_position.x > 1030:
		velocity.x = min(velocity.x, 0.0)
	move_and_slide()
	position.x = clampf(position.x, 0.0, 1080.0)
# FUNCTIONS END *****************************************
