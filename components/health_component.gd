class_name HealthComponent
extends Node

signal health_changed(current: int, maximum: int)
signal damaged(amount: int)
signal died

@export var max_health: int = 10

var current_health: int
var is_dead := false
var invincible := false


func _ready() -> void:
	current_health = max_health


func take_damage(amount: int) -> void:
	if is_dead or invincible or amount <= 0:
		return
	current_health = maxi(current_health - amount, 0)
	damaged.emit(amount)
	health_changed.emit(current_health, max_health)
	if current_health == 0:
		is_dead = true
		died.emit()


func heal(amount: int) -> void:
	if is_dead:
		return
	current_health = mini(current_health + amount, max_health)
	health_changed.emit(current_health, max_health)


func reset() -> void:
	is_dead = false
	current_health = max_health
	health_changed.emit(current_health, max_health)
