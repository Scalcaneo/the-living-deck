extends SceneTree
## Use Godot's scheduler as a second check alongside rules_replay's modeled clocks.
var rate:int

func _init():
	var flags = OS.get_cmdline_user_args()
	if "--test" not in flags or flags[-1].to_int() not in [30,60,120]:
		push_error("Use --fixed-fps N --script tests/clocks.gd -- --test N")
		quit(1)
		return
	rate=flags[-1].to_int()
	run.call_deferred()

func run():
	var demo = JSON.parse_string(FileAccess.get_file_as_string("res://tests/rules_purl.json"))
	var host = preload("res://main.tscn").instantiate()
	root.add_child(host)
	host.set_physics_process(false)
	host.ui.visible=false
	host.archive.base="user://clock-%d-"%rate
	for slow in [false,true]:
		host.prefs.slow=slow
		host.start_journey(false)
		for key in ["dash","next","act","dash"]:
			host.process_keys({key:true})
		var reference = preload("res://rules/game.gd").new()
		reference.s=host.s.duplicate(true)
		await physics_frame
		var start = Engine.get_process_frames()
		var tick = Engine.get_physics_frames()
		var repeated = false
		while host.s.phase=="duel" and host.s.t<int(demo.result.ticks):
			var actions={}
			for e in demo.inputs:
				if e[1]<=host.s.t and host.s.t<e[2]:
					actions[e[0]]=true
			# A press on an omitted tick must survive, even after release.
			var before = host.s.t
			host.process_keys({} if repeated else actions.duplicate())
			repeated = host.s.t==before
			if not repeated:
				reference.tick(actions)
				if reference.s!=host.s:
					push_error("Replay diverged at tick "+str(before))
					quit(1)
					return
			await physics_frame
		var frames = Engine.get_process_frames()-start
		var calls = Engine.get_physics_frames()-tick
		var expected = calls*rate/60.0
		if absf(expected-frames)>1.01 or host.s.phase!="won" or host.s.t!=1528:
			push_error("Scheduler mismatch or failed finish")
			quit(1)
			return
		print("PASS • %d fps at %d%%, %d frames, %d physics callbacks, identical state at every tick" % [rate,75 if slow else 100,frames,calls])
	for file in ["journey","journey.bak"]:
		DirAccess.remove_absolute(host.archive.base+file)
	quit()
