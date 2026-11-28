class_name HurtboxComponent
extends Area2D

@export var health_component: HealthComponent


func _ready() -> void:
	monitoring = false # a hurtbox is found by hitboxes; it never searches


func receive_hit(damage: int) -> void:
	if health_component:
		health_component.take_damage(damage)
