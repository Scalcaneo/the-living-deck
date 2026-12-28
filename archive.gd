extends RefCounted
## Only values are decoded. A bad or truncated primary never replaces its backup.
const FORMAT := 1
const LIMIT := 4194304
var base := "user://"

func _read(path:String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if not file or file.get_length() < 12 or file.get_length() > LIMIT:
		return {}
	if file.get_32() != 0x544c444b or file.get_32() != FORMAT:
		return {}
	var n := file.get_32()
	if n + 12 != file.get_length():
		return {}
	var record = bytes_to_var(file.get_buffer(n))
	return record if record is Dictionary else {}

func read_slot(name:String) -> Dictionary:
	for suffix in ["",".bak"]:
		var value := _read(base + name + suffix)
		if value.is_empty():
			continue
		if name == "journey":
			var template = preload("res://rules/game.gd").new().s
			var state = value.get("state",{})
			if not state is Dictionary or not state.has_all(template.keys()) or state.version != template.version:
				continue
			if state.ids != template.ids or state.selected not in [0,1,2]:
				continue
		return value
	return {}

func write_slot(name:String, value:Dictionary) -> bool:
	var path := base + name
	var file := FileAccess.open(path + ".tmp",FileAccess.WRITE)
	if not file:
		return false
	file.store_32(0x544c444b)
	file.store_32(FORMAT)
	file.store_var(value)
	file.close()
	if _read(path+".tmp") != value:
		return false
	if not read_slot(name).is_empty() and not _read(path).is_empty():
		if DirAccess.copy_absolute(path,path+".bak.tmp") != OK:
			return false
		if DirAccess.rename_absolute(path+".bak.tmp",path+".bak") != OK:
			return false
	return DirAccess.rename_absolute(path+".tmp",path)==OK
