extends Node

# ONREADY VARIABLES START HERE: ****************************************
@onready var play_again_button: Button = %PlayAgainButton
@onready var quit_button: Button = %QuitButton
@onready var hover_sound: AudioStreamPlayer = $HoverSfx
@onready var select_sound: AudioStreamPlayer = $SelectSfx
@onready var score_label: Label = $ScoreLabel
# ONREADY VARIABLES END ************************************************


# FUNCTIONS START HERE: ************************************************
func _ready() -> void:
	play_again_button.pressed.connect(_on_play_again_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	play_again_button.mouse_entered.connect(func() -> void: play_again_button.grab_focus())
	quit_button.mouse_entered.connect(func() -> void: quit_button.grab_focus())
	play_again_button.focus_entered.connect(_on_button_hover)
	quit_button.focus_entered.connect(_on_button_hover)
	play_again_button.grab_focus()
	score_label.text = "0"
	var tween := create_tween()
	tween.tween_method(
		func(val: float) -> void: score_label.text = str(int(val)),
		0.0,
		float(GameState.score),
		2.5, # 2.5 seconds to count up on win screen — adjust to taste
	)


func _input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion:
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	elif event is InputEventMouseMotion:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _on_button_hover() -> void:
	hover_sound.play()


func _on_play_again_pressed() -> void:
	await _flash_button(play_again_button)
	select_sound.play()
	await get_tree().create_timer(0.3).timeout
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().change_scene_to_file("res://levels/game.tscn")


func _on_quit_pressed() -> void:
	await _flash_button(quit_button)
	select_sound.play()
	await get_tree().create_timer(0.3).timeout
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().change_scene_to_file("res://ui/menus/main_menu.tscn")


func _flash_button(button: Button) -> void:
	var tween := create_tween()
	tween.tween_property(button, "modulate", Color(0.887, 0.136, 0.085, 1.0), 0.08)
	tween.tween_property(button, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.08)
	await tween.finished
# FUNCTIONS END ********************************************************
