class_name DropComponent
extends Node

@export var health_component: HealthComponent
@export_range(0.0, 1.0) var drop_chance := 0.2
@export var drops: Array[PackedScene] = []


func _ready() -> void:
	if health_component:
		health_component.died.connect(_on_died)


func _on_died() -> void:
	if drops.is_empty() or randf() >= drop_chance:
		return
	var pickup := (drops.pick_random() as PackedScene).instantiate() as Node2D
	pickup.global_position = (owner as Node2D).global_position
	owner.get_parent().add_child.call_deferred(pickup) # into the level, not the dying enemy
