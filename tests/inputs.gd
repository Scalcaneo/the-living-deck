extends SceneTree
## Real Godot keyboard and joypad events, no direct calls into the rules.
var host
var pad = false

func _init():
	run.call_deferred()

func tap(action,frames=2):
	var e = InputMap.action_get_events(action)[1 if pad else 0].duplicate()
	e.device=0
	e.pressed=true
	Input.parse_input_event(e)
	for i in frames: await physics_frame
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
		await tap("right",74)
		assert(host.exercise.can_borrow())
		await tap("use")
		assert(host.exercise.s.launch>0)
		await tap("pause")
		var pose = host.exercise.s.duplicate(true)
		for i in host.rows().find("Save and return"): await tap("down")
		await tap("use")
		assert(host.saved.lesson==pose and host.menu=="cover")
		await tap("use")
		assert(host.book=="intro" and host.exercise.s.launch>0)
		for i in 64: await physics_frame
		await tap("act",114)
		assert(host.exercise.s.hits==3)
		await tap("next")
		await tap("use")
		assert(host.exercise.s.net>0 and host.exercise.s.ink==0)
		for i in 87: await physics_frame
		await tap("jump")
		for i in 51: await physics_frame
		assert(host.exercise.s.lesson==host.exercise.SHIELD)
		await tap("next")
		await tap("use")
		assert(host.exercise.s.ink==1 and not host.exercise.on_gold())
		for i in 63: await physics_frame
		assert(host.exercise.on_gold())
		await tap("use")
		assert(host.exercise.s.lesson==host.exercise.READY and host.exercise.s.seals==1)
		await tap("use")
		assert(host.book=="game" and host.s.phase=="plan")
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
		print("PASS • %s events, lesson, mid-leap and mid-dash save, menu navigation and resume"%("Pad" if pad else "Keyboard"))
	for slot in ["journey","options","practice"]:
		for ext in ["",".bak"]:
			DirAccess.remove_absolute(host.archive.base+slot+ext)
	quit()
