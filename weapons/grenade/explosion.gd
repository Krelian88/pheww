extends Node2D

# VARIABLES START HERE: *******************************
@export var damage := 3
## How long the blast can hurt after it appears, in seconds.
@export var blast_duration := 0.1
@onready var anim: AnimatedSprite2D = $Anim
@onready var hitbox: HitboxComponent = $Hitbox
# VARIABLES END ***********************************


# FUNCTIONS START HERE: ************************************
func _ready() -> void:
	hitbox.damage = damage
	$ExplosionSfx.play()
	anim.play("explode")
	anim.animation_finished.connect(_on_animation_finished)
	await get_tree().create_timer(blast_duration).timeout
	hitbox.set_deferred("monitoring", false) # the blast is over; the animation keeps playing


func _on_animation_finished() -> void:
	anim.visible = false
	await $ExplosionSfx.finished
	queue_free()
# FUNCTIONS END ******************************************
