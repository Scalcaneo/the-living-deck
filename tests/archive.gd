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
	assert(a.write_slot("journey", {"state":g.s}))
	for i in 200:
		g.tick()
	assert(a.write_slot("journey", {"state":g.s}))
	var loaded = a.read_slot("journey").state
	assert(loaded==g.s)
	var resumed = preload("res://rules/game.gd").new()
	resumed.s = loaded
	for i in 300:
		g.tick()
		resumed.tick()
		assert(g.s == resumed.s)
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
