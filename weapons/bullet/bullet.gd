class_name Bullet
extends Node2D

# VARIABLES START HERE: **************************
@export var speed: float = 2000.0
@export var damage := 1
@export var bullet_type: String = ""
@onready var anim: AnimatedSprite2D = $Anim
@onready var hitbox: HitboxComponent = $Hitbox
# VARIABLES END ***********************************


# FUNCTIONS START HERE: *******************************
func _ready() -> void:
	hitbox.damage = damage
	hitbox.hit_landed.connect(_on_hit_landed)
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)
	anim.visible = false
	if bullet_type != "":
		$AnimatedSprite2D.visible = false
		anim.visible = true
		anim.play(bullet_type)


func _physics_process(delta: float) -> void:
	position += transform.x * speed * delta


func _on_hit_landed(_hurtbox: HurtboxComponent) -> void:
	queue_free()
# FUNCTIONS END ************************************
