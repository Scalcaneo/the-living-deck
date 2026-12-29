extends SceneTree

func _init():
	var a = preload("res://archive.gd").new()
	a.base = "user://test-"
	var g = preload("res://rules/game.gd").new()
	g.practice(1)
	for i in 520:
		g.tick({"jump":i==0,"left":i<46})
	assert(g.s.pinned >= 0)
	var original = g.s.duplicate(true)
	var record = {"state":g.s,"book":"game","waiting":{},"advance":false,"leaf":0,"auto":false,"slow":0,"fold":0}
	assert(a.write_slot("journey",record))
	for i in 200:
		g.tick()
	assert(a.write_slot("journey",record))
	var loaded = a.read_slot("journey").state
	assert(loaded==g.s)
	var stored = loaded.duplicate(true)
	var resumed = preload("res://rules/game.gd").new()
	resumed.s = loaded
	for i in 300:
		g.tick()
		resumed.tick()
		assert(g.s == resumed.s)
	var legacy = record.duplicate(true)
	legacy.state = stored.duplicate(true)
	legacy.state.erase("boss")
	legacy.state.erase("lanes")
	var old = FileAccess.open(a.base+"practice",FileAccess.WRITE)
	old.store_32(0x544c444b)
	old.store_32(1)
	old.store_var(legacy)
	old.close()
	assert(a.read_slot("practice").state==stored)
	DirAccess.remove_absolute(a.base+"practice")
	var malformed = record.duplicate(true)
	malformed.state.stops = [0,0,2]
	assert(not a.write_slot("journey",malformed))
	assert(not a.write_slot("practice",malformed))
	assert(a.read_slot("journey").state==stored)
	var bad = FileAccess.open(a.base+"journey",FileAccess.WRITE)
	bad.store_string("interrupted")
	bad.close()
	assert(a.read_slot("journey").state==original)
	for ext in ["",".bak"]:
		DirAccess.remove_absolute(a.base+"journey"+ext)
	var keys = preload("res://bindings.gd").new()
	var overrides = {}
	var key = InputEventKey.new()
	key.physical_keycode = KEY_R
	assert(keys.bind(overrides,"act",key))
	assert(keys.label("act")=="R" and keys.label("next")=="J")
	var button = InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_X
	assert(keys.bind(overrides,"dash",button))
	assert(keys.label("dash",true)=="X" and keys.label("act",true)=="B")
	keys.apply({})
	assert(keys.label("dash",true)=="B")
	print("PASS • paused print restore, backup recovery, duplicate-key swap and pad rebind")
	quit()
