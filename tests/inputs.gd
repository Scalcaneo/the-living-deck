extends SceneTree
## Real Godot keyboard and joypad events, no direct calls into the rules.
var host
var pad = false

func _init():
	run.call_deferred()

func tap(action):
	var e = InputMap.action_get_events(action)[1 if pad else 0].duplicate()
	e.device=0
	e.pressed=true
	Input.parse_input_event(e)
	await physics_frame
	await physics_frame
	e=e.duplicate()
	e.pressed=false
	Input.parse_input_event(e)
	await physics_frame
	await physics_frame

func run():
	assert("--test" in OS.get_cmdline_user_args())
	host = preload("res://main.tscn").instantiate()
	root.add_child(host)
	await physics_frame
	await physics_frame
	for controller in [false,true]:
		pad=controller
		host.saved.clear()
		host.cover()
		await tap("use")
		assert(host.book=="intro")
		await tap("dash")
		await tap("right")
		await tap("next")
		assert(host.s.selected==1 and host.s.stops[0]==2)
		await tap("act")
		assert(host.s.phase=="camp")
		await tap("right")
		assert(host.s.choice.purl=="guard")
		await tap("use")
		await tap("jump")
		await tap("act")
		await tap("use")
		await tap("dash")
		assert(host.s.y<310 and host.s.dash_cd and host.s.net and host.s.shots.size()>0)
		await tap("pause")
		var state = host.s.duplicate(true)
		var n = host.rows().find("Save and return")
		for i in n:
			await tap("down")
		await tap("use")
		assert(host.menu=="cover" and host.saved.state==state)
		await tap("use")
		assert(host.s.t>state.t and host.s.t<state.t+6 and host.s.net)
		print("PASS • %s events, mid-dash save, menu navigation and resume"%("Pad" if pad else "Keyboard"))
	for slot in ["journey","options","practice"]:
		for ext in ["",".bak"]:
			DirAccess.remove_absolute(host.archive.base+slot+ext)
	quit()
