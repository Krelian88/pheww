extends Area2D

const BLINK_LOOPS := 15
const BLINK_STEP := 0.1 # 15 × 2 × 0.1 = 3 s of blinking

## Seconds before the coin disappears, blinking included. 0 = it stays until picked up.
@export var lifetime := 10.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if lifetime > 0.0:
		_start_expiring()


func _start_expiring() -> void:
	var tween := create_tween()
	tween.tween_interval(maxf(lifetime - BLINK_LOOPS * 2 * BLINK_STEP, 0.0))
	for _i: int in BLINK_LOOPS:
		tween.tween_callback(hide)
		tween.tween_interval(BLINK_STEP)
		tween.tween_callback(show)
		tween.tween_interval(BLINK_STEP)
	tween.tween_callback(queue_free)


func _on_body_entered(body: Node2D) -> void:
	var player := body as Player
	if player == null:
		return
	if not player.attract_mode: # the main menu demo must not earn coins
		GameState.coins += 1
	queue_free()
