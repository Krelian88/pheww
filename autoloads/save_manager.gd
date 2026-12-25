extends Node
## Slot 0 is the autosave. Slots 1 to 6 are the manual slots.

const AUTOSAVE_SLOT := 0
const SAVE_VERSION := 1 # add 1 when the saved data changes shape


func save_game(slot: int) -> bool:
	var text := JSON.stringify(
		{
			"version": SAVE_VERSION,
			"saved_at": Time.get_datetime_string_from_system(),
			"state": GameState.to_dict(),
		},
		"\t",
	)
	var temp_path := _path(slot) + ".tmp"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file:
		file.store_string(text)
		file.close()
	# Only replace the old save once the new one is safely on disk.
	if FileAccess.get_file_as_string(temp_path) != text \
			or DirAccess.rename_absolute(temp_path, _path(slot)) != OK:
		push_error("[SaveManager] Could not save slot %d" % slot)
		return false
	return true


func load_game(slot: int) -> bool:
	var data := read_slot(slot)
	if data.is_empty():
		return false
	if int(data.get("version", 0)) > SAVE_VERSION:
		push_error("[SaveManager] Slot %d was saved by a newer version of the game" % slot)
		return false
	GameState.from_dict(data.get("state", { }))
	return true


## Reads a slot without loading it (for the slot screen). Empty if there is no usable save.
func read_slot(slot: int) -> Dictionary:
	var path := _path(slot)
	if not FileAccess.file_exists(path):
		path += ".tmp" # a crash during the swap can leave only this file
	if not FileAccess.file_exists(path):
		return { }
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if data is Dictionary:
		return data
	push_error("[SaveManager] Slot %d is damaged" % slot)
	return { }


func delete_save(slot: int) -> void:
	for path: String in [_path(slot), _path(slot) + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


func _path(slot: int) -> String:
	return "user://save_%d.json" % slot
