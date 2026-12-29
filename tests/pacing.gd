extends SceneTree
## Run once per size. Example with a live display and no --fixed-fps option:
##   godot --resolution 1280x720 --disable-vsync --audio-driver Dummy \
##         --script tests/pacing.gd -- --test --record <absolute-temp-dir>
## Time between completed draws includes game logic and renderer submission.
## These uncapped samples measure throughput independent of monitor refresh.
const WARM_UP_TICKS := 36
const SAMPLE_TICKS := 168

var host
var prefix: String
var driving := false
var held: Array[String] = []
var failed := false


func _init():
	var args = OS.get_cmdline_user_args()
	if "--test" not in args or "--record" not in args or not args[-1].is_absolute_path() \
			or DisplayServer.get_name() == "headless":
		push_error("Use a live display clock with -- --test --record and an absolute output directory.")
		quit(1)
		return
	run.call_deferred(args[-1])


func _finalize():
	release_buttons()
	if prefix.is_empty():
		return
	for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
		var path = prefix + "journey" + suffix
		if FileAccess.file_exists(path) and DirAccess.remove_absolute(path) != OK:
			push_error("Could not remove " + path)


func release_buttons():
	for action in held:
		Input.action_release(action)
	held.clear()


func drive():
	if not driving:
		return
	# Real action edges and holds feed the ordinary 60 Hz host.
	var t = host.s.t
	var keys = {"act": true, "left": t % 90 < 45, "right": t % 90 >= 45, "jump": t % 61 == 0}
	for action in keys:
		if keys[action] and action not in held:
			Input.action_press(action)
			held.append(action)
		elif not keys[action] and action in held:
			Input.action_release(action)
			held.erase(action)


func measure(scene: String):
	var duel = scene != "cover"
	var drill = {"Vesper":4,"Tempest":14}.get(scene,0)
	if drill:
		host.choose_menu(host.Game.Tour.DRILLS[drill-1])
		driving = true
	elif duel:
		# Begin the journey, turn the page, choose Purl and enter the duel.
		for action in ["use", "dash", "next", "act", "use"]:
			host.process_keys({action: true})
		driving = true
	if duel and host.s.practice != drill:
		push_error("Unexpected encounter during " + scene)
		failed = true
		return
	var start_tick = Engine.get_physics_frames()
	while Engine.get_physics_frames() < start_tick + WARM_UP_TICKS:
		await RenderingServer.frame_post_draw

	var times = PackedFloat64Array()
	var last = Time.get_ticks_usec()
	var previous = host.ui.feet if duel else host.ui.cards[2].position
	var last_step = Engine.get_physics_frames()
	var repeated = 0
	var intermediate = 0
	var travel = 0.0
	start_tick = last_step
	while last_step < start_tick + SAMPLE_TICKS:
		await RenderingServer.frame_post_draw
		var now = Time.get_ticks_usec()
		times.append((now - last) * .001)
		last = now
		var pos = host.ui.feet if duel else host.ui.cards[2].position
		var step = Engine.get_physics_frames()
		var movement = pos.distance_to(previous)
		travel += movement
		if step == last_step:
			repeated += 1
			intermediate += int(movement > 0.00001)
		last_step = step
		previous = pos
	driving = false
	release_buttons()
	times.sort()
	var total = 0.0
	for ms in times:
		total += ms
	var mean = total / times.size()
	var p95 = times[ceili(times.size() * .95) - 1]
	print("%s %s msaa=%d frames=%d mean_ms=%.3f p95_ms=%.3f max_ms=%.3f fps=%.1f travel=%.1f moving_between_ticks=%d/%d" % [
		root.size, scene, root.msaa_2d, times.size(), mean, p95, times[-1], 1000.0 / mean, travel, intermediate, repeated])
	var expected_ms = 1000.0 * (last_step - start_tick) / Engine.physics_ticks_per_second
	if abs(total - expected_ms) > .1 * expected_ms:
		push_error("Simulation and display clocks diverged. Check for --fixed-fps or severe stalls.")
		failed = true
	if travel < (300 if duel else 1) or (duel and (host.s.phase != "duel" or host.s.shots.is_empty())):
		push_error("Expected live movement and shots in " + scene)
		failed = true
	if repeated > 12 and not intermediate:
		push_error("No movement between physics updates in " + scene)
		failed = true


func run(folder):
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(1)
		return
	prefix = folder.path_join("pacing-%d-%d-" % [OS.get_process_id(), Time.get_ticks_usec()])
	host = load("res://main.tscn").instantiate()
	root.add_child(host)
	host.archive.base = prefix
	physics_frame.connect(drive)
	print("Renderer %s, vsync %s" % [RenderingServer.get_current_rendering_method(), DisplayServer.window_get_vsync_mode()])
	print("Warming up ", root.size)
	await measure("cover")
	await measure("Orra")
	await measure("Vesper")
	await measure("Tempest")
	if failed:
		quit(1)
	else:
		print("PASS • live motion at ", root.size)
		host.shutdown()
