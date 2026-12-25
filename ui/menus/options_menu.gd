extends Control

# ONREADY VARIABLES START HERE: *****************************************************
@onready var bgm_slider: HSlider = %BgmSlider
@onready var sfx_slider: HSlider = %SfxSlider
@onready var crt_toggle: CheckButton = %CrtToggle
@onready var back_button: Button = %BackButton
@onready var hover_sound: AudioStreamPlayer = $HoverSfx
@onready var select_sound: AudioStreamPlayer = $SelectSfx
@onready var toggle_sound: AudioStreamPlayer = %ToggleSfx
# ONREADY VARIABLES END ************************************************************


# FUNCTIONS START HERE: ****************************************************
func _ready() -> void:
	print("bgm_slider: ", bgm_slider)
	print("back_button: ", back_button)
	print("hover_sound: ", hover_sound)
	_load_settings()

	bgm_slider.value_changed.connect(_on_bgm_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	crt_toggle.toggled.connect(_on_crt_toggled)

	back_button.pressed.connect(_on_back_pressed)
	back_button.mouse_entered.connect(func() -> void: back_button.grab_focus())
	back_button.focus_entered.connect(_on_hover)

	bgm_slider.mouse_entered.connect(_on_hover)
	sfx_slider.mouse_entered.connect(_on_hover)
	crt_toggle.mouse_entered.connect(_on_hover)
	crt_toggle.mouse_entered.connect(func() -> void: crt_toggle.grab_focus())
	crt_toggle.focus_entered.connect(_on_hover)
	var teal_style := StyleBoxFlat.new()
	teal_style.bg_color = Color(0.686, 0.976, 0.910, 1.0)
	teal_style.set_border_width_all(2)
	teal_style.border_color = Color(1, 1, 1, 1)
	teal_style.content_margin_left = 30.0
	teal_style.content_margin_top = 10.0
	teal_style.content_margin_right = 30.0
	teal_style.content_margin_bottom = 10.0
	crt_toggle.add_theme_stylebox_override("hover", teal_style)
	crt_toggle.add_theme_stylebox_override("hover_pressed", teal_style)

	back_button.grab_focus()


func _load_settings() -> void:
	bgm_slider.value = SettingsManager.bgm_volume
	sfx_slider.value = SettingsManager.sfx_volume
	crt_toggle.button_pressed = SettingsManager.crt_enabled
	crt_toggle.text = "ON" if SettingsManager.crt_enabled else "OFF"


func _on_bgm_changed(value: float) -> void:
	SettingsManager.bgm_volume = value


func _on_sfx_changed(value: float) -> void:
	SettingsManager.sfx_volume = value


func _on_crt_toggled(button_pressed: bool) -> void:
	crt_toggle.text = "ON" if button_pressed else "OFF"
	toggle_sound.play()
	SettingsManager.crt_enabled = button_pressed


func _on_hover() -> void:
	hover_sound.play()


func _on_back_pressed() -> void:
	select_sound.play()
	await get_tree().create_timer(0.3).timeout
	queue_free()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_back_pressed()
	elif event is InputEventMouseMotion:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	elif event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion:
		Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)


func _exit_tree() -> void:
	SettingsManager.save() # once when the menu closes, not on every slider tick
# FUNCTIONS END ***********************************************************
