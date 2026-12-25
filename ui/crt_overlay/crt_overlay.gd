extends ColorRect

# FUNCTIONS START HERE **********************************************
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = SettingsManager.crt_enabled
	SettingsManager.crt_changed.connect(set_visible)
# FUNCTIONS END ***********************************************
