extends SceneTree
## Replay at fixed simulation ticks with an independent integer render clock.
const Game := preload("res://rules/game.gd")
const RECORDINGS := ["rules_purl", "vesper", "brine", "flint", "loom", "prism", "tempest"]
var recording: Dictionary
var path: Array[Dictionary] = []
var failures := 0
var checks := 0


func verify(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


func _init() -> void:
	for boss in RECORDINGS.size():
		check_recording(boss)
		without_animals(boss)
		placements(boss)
	for phase in range(1, Game.Tour.DRILLS.size() + 1):
		for longer in [false, true]:
			practice(phase, longer)
	print("Replay checks: %d passed, %d failed" % [checks - failures, failures])
	quit(int(failures > 0))


func check_recording(boss: int) -> void:
	var name: String = RECORDINGS[boss]
	recording = JSON.parse_string(FileAccess.get_file_as_string("res://tests/%s.json" % name))
	verify(int(recording.get("boss", 0)) == boss, "Wrong recording for " + name)
	path.clear()
	for t in int(recording.result.ticks):
		var buttons := {}
		for action in recording.inputs:
			if t >= action[1] and t < action[2]:
				buttons[action[0]] = true
		path.append(buttons)
	var baseline := replay(boss, 60, 100, false)
	for key in recording.result:
		var actual: Variant = baseline.state.t if key == "ticks" else baseline.state[key]
		verify(actual == recording.result[key], "%s result: %s" % [name, key])
	var events := []
	for item in baseline.timeline:
		events.append([item.kind, item.tick, item.id])
	for expected in recording.get("events", []):
		verify([expected[0], int(expected[1]), expected[2]] in events, str(expected))
	for fps in [30, 60, 120]:
		for speed in [100, 75]:
			verify(replay(boss, fps, speed, true) == baseline,
				"%s divergent replay %d fps at %d%%" % [name, fps, speed])


func replay(boss: int, fps: int, speed: int, interrupt: bool) -> Dictionary:
	var game := Game.new()
	game.reset(false, int(recording.seed))
	game.s.selected = int(recording.selected)
	game.s.boss = boss
	for index in 3:
		game.place(index, int(recording.stops[index]))
	game.start_route()
	game.finish_route()
	game.start_duel()
	var clock := game.score()
	# Save before the first call, just after the pin, midway through it
	# (odd cycles round down), then in another attack after the card returns.
	var first_call: int = clock.due - clock.width + 1
	var halfway: int = clock.end + int(clock.cycle / 2)
	var interruptions := [first_call, clock.end + 10, halfway, clock.cycle * 2 + first_call]
	if boss == 0:
		interruptions.append_array([222, 675, 861])
	elif boss == 1:
		interruptions.append_array([112, 1250])
	var time := 0
	var pause_frames := 0
	var restored := 0
	var timeline := []
	while game.s.phase == "duel" and game.s.t < path.size():
		if pause_frames > 0:
			pause_frames -= 1
			continue
		time += int(recording.tick_rate) * speed
		while time >= fps * 100 and game.s.phase == "duel" and game.s.t < path.size():
			time -= fps * 100
			# The live event ring retains only the most recent 96 entries.
			# Compare the whole timeline, including encounters with dense fire.
			var before: int = game.s.serial
			game.tick(path[game.s.t])
			if game.s.serial > before:
				timeline.append_array(game.s.events.slice(before - game.s.serial))
			if interrupt and game.s.t in interruptions:
				if game.s.t == first_call:
					verify(game.score().ready, "restore active signal for " + RECORDINGS[boss])
				if game.s.t == halfway:
					verify(game.s.pinned >= 0 and absi(2 * game.s.pin_left - clock.cycle) <= 1,
						"mid-pin restore for " + RECORDINGS[boss])
				if boss == 1 and game.s.t in [112, 1250]:
					verify(game.score().rain and game.s.lanes.size() >= 3, "restore marked lanes")
				var snapshot := var_to_bytes(game.s)
				game = Game.new()
				game.s = bytes_to_var(snapshot)
				pause_frames = fps
				restored += 1
				break
	if interrupt:
		verify(restored == interruptions.size(), "restore every checkpoint for " + RECORDINGS[boss])
	return {"state": game.s, "timeline": timeline}


func without_animals(boss: int) -> void:
	# Even the winning movement and shot sequence cannot bypass the seals.
	for strategy in ["stationary", "jump", "replay"]:
		var game := Game.new()
		game.s.boss = boss
		game.s.selected = int(recording.selected)
		game.start_route()
		game.finish_route()
		game.start_duel()
		for t in 3000:
			var buttons := {"act": true, "jump": strategy == "jump" and t == 0}
			if strategy == "replay" and t < path.size():
				buttons = path[t].duplicate()
				buttons.erase("use")
			game.tick(buttons)
			if game.s.phase != "duel":
				break
		verify(game.s.phase == "lost" and game.s.hp == Game.Tour.HP[boss] and not game.s.hits,
			"%s charcoal only (%s) must lose without breaking armor" % [RECORDINGS[boss], strategy])


func practice(phase: int, longer: bool) -> void:
	var game := Game.new()
	game.s.longer = longer
	game.practice(phase)
	var boss := int((phase - 1) / 2)
	var late := phase % 2 == 0
	var label := "%s, longer %s" % [Game.Tour.DRILLS[phase - 1], longer]
	var first := game.score()
	verify(first.delayed == late and game.s.boss == boss, "practice entry " + label)
	var calls := []
	# Stand still and make only the calls indicated by the warnings. The
	# test stops at the first opening, before a second wave can arrive.
	for t in first.start:
		var cue := game.score()
		var buttons := {"act": true}
		if cue.ready:
			calls.append(cue.animal)
			buttons.use = true
			if cue.animal != game.s.selected:
				buttons.next = (game.s.selected + 1) % 3 == cue.animal
				buttons.prev = not buttons.next
		game.tick(buttons)
	verify(calls == Game.Tour.PATTERNS[boss][int(late)], "one call per seal " + label)
	verify(game.s.phase == "duel" and game.score().open and game.s.seals == first.need,
		"all counters expose the core " + label)
	verify(game.s.awards.is_empty() and game.s.pending.is_empty(), "practice grants no memories " + label)


func placements(boss: int) -> void:
	# Vary route ink and the side the pin falls on. Keep the card the
	# recording chose at camp, with every learned response disabled.
	var tested := 0
	for a in 6:
		for b in 6:
			for c in 6:
				if a == b or a == c or b == c:
					continue
				var game := Game.new()
				game.reset(true, tested)
				game.s.boss = boss
				game.s.stops = [a, b, c]
				game.s.selected = int(recording.selected)
				game.start_route()
				game.finish_route()
				if game.s.phase == "torn":
					continue
				game.start_duel()
				for buttons in path:
					game.tick(buttons)
				verify(game.s.phase == "won" and game.s.hearts == 4 and game.s.awards.is_empty(),
					"%s no-memory route %s" % [RECORDINGS[boss], game.s.stops])
				tested += 1
	verify(tested == 60, "60 surviving placements for " + RECORDINGS[boss])
