class_name DropComponent
extends Node

const COIN := preload("res://pickups/coin.tscn")

@export var health_component: HealthComponent
@export_range(0.0, 1.0) var drop_chance := 0.2
@export var drops: Array[PackedScene] = []

var coins := 0 # set by the enemy from its EnemyData


func _ready() -> void:
	if health_component:
		health_component.died.connect(_on_died)


func _on_died() -> void:
	for _i: int in coins:
		_spawn(COIN, Vector2.from_angle(randf() * TAU) * randf_range(10.0, 40.0))
	if drops.is_empty() or randf() >= drop_chance:
		return
	_spawn(drops.pick_random() as PackedScene, Vector2.ZERO)


func _spawn(scene: PackedScene, offset: Vector2) -> void:
	var pickup := scene.instantiate() as Node2D
	var spot := (owner as Node2D).global_position + offset
	spot.x = clampf(spot.x, 30.0, 1050.0) # keep it where the player can reach it
	pickup.global_position = spot
	owner.get_parent().add_child.call_deferred(pickup) # into the level, not the dying enemy
