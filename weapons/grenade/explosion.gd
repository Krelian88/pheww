extends Area2D

# VARIABLES START HERE: *******************************
@export var damage := 3
@onready var anim: AnimatedSprite2D = $Anim
# VARIABLES END ***********************************


# FUNCTIONS START HERE: ************************************
func _ready() -> void:
	$ExplosionSfx.play()
	anim.play("explode")
	anim.animation_finished.connect(_on_animation_finished)
	await get_tree().physics_frame
	var targets: Array[Node] = []
	for body: Node2D in get_overlapping_bodies():
		if body.is_in_group("Enemies"):
			targets.append(body)
	for area: Area2D in get_overlapping_areas():
		if area.owner is Boss and not targets.has(area.owner):
			targets.append(area.owner)
	for target: Node in targets:
		target.take_damage(damage)


func _on_animation_finished() -> void:
	anim.visible = false
	await $ExplosionSfx.finished
	queue_free()
# FUNCTIONS END ******************************************
