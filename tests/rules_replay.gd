extends SceneTree
## Render clocks are modeled as integer accumulator increments, independent of wall time.
const Game := preload("res://rules/game.gd")
var recording: Dictionary
var failures := 0
var checks := 0


func verify(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


func _init() -> void:
	check_recording("rules_purl")
	check_recording("charcoal")
	passive_strategies()
	practice()
	placements()
	check_recording("vesper")
	passive_strategies()
	placements()
	print("Replay checks: %d passed, %d failed" % [checks - failures, failures])
	quit(int(failures > 0))


func check_recording(name: String) -> void:
	recording = JSON.parse_string(FileAccess.get_file_as_string("res://tests/%s.json" % name))
	var baseline := replay(60, 100, false)
	for key in recording.result:
		var actual: Variant = baseline.t if key == "ticks" else baseline[key]
		verify(actual == recording.result[key], "%s result: %s" % [name, key])
	var events := []
	for item in baseline.events:
		events.append([item.kind, item.tick, item.id])
	for expected in recording.get("events", []):
		verify([expected[0], int(expected[1]), expected[2]] in events, str(expected))
	for fps in [30, 60, 120]:
		for speed in [100, 75]:
			verify(replay(fps, speed, true) == baseline, "divergent replay %d fps at %d%%" % [fps, speed])


func inputs(t: int) -> Dictionary:
	var buttons := {}
	for action in recording.inputs:
		if t >= action[1] and t < action[2]:
			buttons[action[0]] = true
	return buttons


func replay(fps: int, speed: int, interrupt: bool) -> Dictionary:
	var game := Game.new()
	game.reset(false, int(recording.seed))
	game.s.selected = int(recording.get("selected", 0))
	game.s.boss = int(recording.get("boss", 0))
	for index in 3:
		game.place(index, int(recording.stops[index]))
	game.start_route()
	game.finish_route()
	game.start_duel()
	var interruptions := [112, 430, 651, 1250] if game.s.boss else [222, 675, 750, 861]
	var time := 0
	var pause_frames := 0
	var restored := 0
	while game.s.phase == "duel" and game.s.t < 1800:
		if pause_frames > 0:
			pause_frames -= 1
			continue
		time += int(recording.tick_rate) * speed
		while time >= fps * 100 and game.s.phase == "duel":
			time -= fps * 100
			game.tick(inputs(game.s.t))
			if interrupt and game.s.t in interruptions:
				if game.s.t == interruptions[2]:
					verify(game.s.pin_left * 2 == game.score().cycle, "resume exactly halfway through the pin")
				if game.s.boss and game.s.t in [112, 1250]:
					verify(game.score().rain and game.s.lanes.size() >= 3, "restore marked lanes")
				var snapshot := var_to_bytes(game.s)
				game = Game.new()
				game.s = bytes_to_var(snapshot)
				pause_frames = fps
				restored += 1
				break
	if interrupt:
		verify(restored == 4, "four restores in a single duel")
	return game.s


func passive_strategies() -> void:
	for jump in [true, false]:
		var game := Game.new()
		game.s.boss = int(recording.get("boss", 0))
		game.start_route()
		game.finish_route()
		game.start_duel()
		for t in 1500:
			game.tick({"act": true, "jump": jump and t == 0})
			if game.s.phase != "duel":
				break
		verify(game.s.phase == "lost", "standing still with charcoal should lose")


func practice() -> void:
	for phase in [1, 2]:
		for longer in [false, true]:
			var game := Game.new()
			game.s.longer = longer
			game.practice(phase)
			verify(game.score().delayed == (phase == 2), "correct opening pattern")
			for t in 2000:
				var input := inputs(t)
				if longer:
					input.act = true
					# Move during the second breath and jump over the later crease.
					input.right = t == 46 or (t >= 780 and t < 823)
					input.jump = t == 0 or t == 968
				game.tick(input)
				if game.s.phase != "duel":
					break
			verify(game.s.phase == "won", "charcoal practice %d, longer %s" % [phase, longer])
			verify(game.s.awards.is_empty(), "practice never grants an award")


func placements() -> void:
	# Check that every surviving itinerary remains winnable even without memories.
	var path := []
	for t in int(recording.result.ticks):
		path.append(inputs(t))
	var tested := 0
	for a in 6:
		for b in 6:
			for c in 6:
				if a == b or a == c or b == c:
					continue
				var game := Game.new()
				game.reset(true, tested)
				game.s.boss = int(recording.get("boss", 0))
				game.s.stops = [a, b, c]
				game.s.selected = tested % 3
				game.start_route()
				game.finish_route()
				if game.s.phase == "torn":
					continue
				game.start_duel()
				for input in path:
					game.tick(input)
				verify(game.s.phase == "won" and game.s.hearts == 4, "boss %d no-memory route %s" % [game.s.boss,game.s.stops])
				tested += 1
	verify(tested == 60, "60 distinct successful placements")
