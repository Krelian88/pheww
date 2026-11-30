class_name BossBullet
extends Node2D

# VARIABLES START HERE: *******************************************
@export var speed := 200.0
var direction := Vector2.ZERO
@onready var hitbox: HitboxComponent = $Hitbox
# VARIABLES END ****************************************************


# FUNCTIONS START HERE: *******************************************
func _ready() -> void:
	hitbox.hit_landed.connect(_on_hit_landed)
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)


func _physics_process(delta: float) -> void:
	position += direction * speed * delta


func _on_hit_landed(_hurtbox: HurtboxComponent) -> void:
	queue_free()
# FUNCTIONS END *******************************************
