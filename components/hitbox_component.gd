class_name HitboxComponent
extends Area2D

signal hit_landed(hurtbox: HurtboxComponent)

@export var damage: int = 1
## True for bullets: only the first hurtbox counts.
@export var one_shot := false
## 0 = hit once when a hurtbox enters.
## Above 0 = keep hitting every hit_interval seconds while it stays inside (contact damage).
@export var hit_interval := 0.0

var _spent := false
var _cooldown := 0.0


func _ready() -> void:
	monitorable = false # a hitbox searches; nothing needs to find it
	area_entered.connect(_on_area_entered)
	set_physics_process(hit_interval > 0.0) # only contact hitboxes need the repeat loop


func _physics_process(delta: float) -> void:
	_cooldown -= delta
	if _cooldown > 0.0:
		return
	_cooldown = hit_interval
	for area: Area2D in get_overlapping_areas():
		_hit(area)


func _on_area_entered(area: Area2D) -> void:
	_hit(area)
	_cooldown = hit_interval # the repeat loop waits a full interval after the first touch


func _hit(area: Area2D) -> void:
	if _spent or not area is HurtboxComponent:
		return
	if one_shot:
		_spent = true
	(area as HurtboxComponent).receive_hit(damage)
	hit_landed.emit(area)
