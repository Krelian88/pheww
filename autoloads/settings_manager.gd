extends Node

signal crt_changed(enabled: bool)

const PATH := "user://settings.cfg"

var bgm_volume := 0.0:
	set(value):
		bgm_volume = value
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index("BGM"), value)
var sfx_volume := 0.0:
	set(value):
		sfx_volume = value
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), value)
var crt_enabled := true:
	set(value):
		crt_enabled = value
		crt_changed.emit(value)


func _ready() -> void:
	var config := ConfigFile.new()
	config.load(PATH) # no file on the first launch: the defaults below are used
	bgm_volume = config.get_value("audio", "bgm_volume", 0.0)
	sfx_volume = config.get_value("audio", "sfx_volume", 0.0)
	crt_enabled = config.get_value("video", "crt_enabled", true)


func save() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "bgm_volume", bgm_volume)
	config.set_value("audio", "sfx_volume", sfx_volume)
	config.set_value("video", "crt_enabled", crt_enabled)
	config.save(PATH)
