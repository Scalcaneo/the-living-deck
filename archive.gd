extends RefCounted
## Only values are decoded. A bad or truncated primary never replaces its backup.
const FORMAT := 1
const LIMIT := 4194304
const GAME := preload("res://rules/game.gd")
var base := "user://"
var template := GAME.new().s

func _read(path:String) -> Dictionary:
	var file := FileAccess.open(path,FileAccess.READ)
	if not file or file.get_length()<12 or file.get_length()>LIMIT:
		return {}
	if file.get_32()!=0x544c444b or file.get_32()!=FORMAT:
		return {}
	var n := file.get_32()
	if n+12!=file.get_length():
		return {}
	var record = bytes_to_var(file.get_buffer(n))
	return record if record is Dictionary else {}

func valid(name:String, value:Dictionary) -> bool:
	if value.is_empty():
		return false
	if name=="options":
		return value.get("map") is Dictionary
	var state = value.get("state")
	if not state is Dictionary or not state.has_all(template.keys()) or state.version!=GAME.VERSION:
		return false
	if not state.boss is int or state.boss<0 or state.boss>=GAME.Tour.NAMES.size():
		return false
	if not state.lanes is Array or not state.practice is int or state.practice<0 or state.practice>GAME.Tour.DRILLS.size():
		return false
	if not state.seals is int or state.seals<0 or state.seals>15 or state.rubs not in [0,1,2]:
		return false
	if value.has("lesson"):
		var lesson = value.lesson
		if not lesson is Dictionary or not lesson.has_all(template.keys()) or not lesson.has_all(["lesson","since","misses"]):
			return false
		if lesson.phase!="lesson" or lesson.lesson not in [0,1,2,3,4,5,6]:
			return false
	if state.ids!=GAME.IDS or state.selected not in [0,1,2] or state.pinned not in [-1,0,1,2]:
		return false
	if state.phase not in ["plan","route","torn","camp","duel","won","lost"]:
		return false
	if not state.mem is Dictionary or not state.choice is Dictionary:
		return false
	for id in GAME.IDS:
		if not state.mem.get(id) is Dictionary or not state.mem[id].has_all(["guard","explore"]):
			return false
		if state.choice.get(id) not in ["base","guard","explore"]:
			return false
	if not state.stops is Array or state.stops.size()!=3 or not state.cd is Array or state.cd.size()!=3:
		return false
	for stop in state.stops:
		if not stop is int or stop<0 or stop>5 or state.stops.count(stop)!=1:
			return false
	return value.get("book") in ["intro","game"] and value.get("waiting") is Dictionary \
		and value.has_all(["advance","leaf","auto","slow","fold"])

func read_slot(name:String) -> Dictionary:
	for suffix in ["",".bak"]:
		var value := _read(base+name+suffix)
		# The first release predated the rookery and locked lane attacks.
		# Retain its exact clock and omit a strike whose warning never appeared.
		if name!="options" and value.get("state") is Dictionary:
			value.state.merge({"boss":0,"lanes":[],"seals":0,"rubs":0})
			if value.get("lesson") is Dictionary:
				value.lesson.merge({"seals":0,"rubs":0})
		if valid(name,value):
			return value
	return {}

func write_slot(name:String,value:Dictionary) -> bool:
	if not valid(name,value):
		return false
	var path := base+name
	var file := FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not file:
		return false
	file.store_32(0x544c444b)
	file.store_32(FORMAT)
	file.store_var(value)
	file.close()
	if _read(path+".tmp")!=value:
		return false
	if valid(name,_read(path)):
		if DirAccess.copy_absolute(path,path+".bak.tmp")!=OK:
			return false
		if DirAccess.rename_absolute(path+".bak.tmp",path+".bak")!=OK:
			return false
	return DirAccess.rename_absolute(path+".tmp",path)==OK
