extends SceneTree
## End-to-end two-boss progression and targeted rookery collision checks.
const Game = preload("res://rules/game.gd")
var failures := 0
var checks := 0
var vesper: Dictionary


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		push_error(label)
		failures += 1


func _init() -> void:
	vesper = JSON.parse_string(FileAccess.get_file_as_string("res://tests/vesper.json"))
	journey()
	for phase in [3, 4]:
		for longer in [false, true]:
			rehearse(phase, longer)
	moving_print()
	interception()
	print("Rookery checks: %d passed, %d failed" % [checks - failures, failures])
	quit(int(failures > 0))


func controls(record: Dictionary, t: int, longer := false) -> Dictionary:
	var buttons := {}
	for entry in record.inputs:
		var at := int(entry[1])
		var offset := 0
		if longer:
			# Hold the same movement for the same duration, delaying it
			# for one, two or three extended warnings in the score.
			offset = floori(at / 462.0) * 90
			if at % 462 >= 195:
				offset += 90
			elif at % 462 >= 108:
				offset += 30
		if at + offset <= t and t < entry[2] + offset:
			buttons[entry[0]] = true
	return buttons


func journey() -> void:
	var orra: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/rules_purl.json"))
	var game := Game.new()
	game.place(2, 2)
	game.start_route()
	game.finish_route()
	game.s.selected = 1
	check(game.choose(1, "guard"), "mend unlocked at first camp")
	game.start_duel()
	check(not game.advance_boss(), "no early passage")
	for t in int(orra.result.ticks):
		game.tick(controls(orra,t))
	check(game.s.phase == "won" and game.s.borrowed, "finish marsh with a borrowed companion")
	var memories: Dictionary = game.s.mem.duplicate(true)
	var awards: Dictionary = game.s.awards.duplicate(true)
	var previous: int = game.s.encounter
	check(game.advance_boss() and game.s.boss == 1 and game.s.phase == "camp", "second camp")
	check(game.s.encounter == previous + 1 and game.s.ink == 3, "fresh award budget, same provisions")
	check(game.s.choice.purl == "guard" and game.s.mem == memories and game.s.awards == awards,
		"carry equipped response, memories and history")
	game.start_duel()
	for i in 2000:
		if game.s.phase != "duel":
			break
		game.tick()
	check(game.s.phase == "lost", "idle loses in the rookery")
	game.retry()
	check(game.s.hp == 18 and game.s.hearts == 4 and game.s.ink == 3 and game.s.boss == 1,
		"retry without fighting Orra again")
	game.start_duel()
	for i in int(vesper.result.ticks):
		game.tick(controls(vesper,i))
	check(game.s.phase == "won" and game.s.hearts == 4 and game.s.hits == 18, "finish rookery")
	check(not game.advance_boss(), "one forward passage per journal")
	game.plan()
	check(game.s.boss == 1, "replanning retains the second boss")
	game.reset()
	check(game.s.boss == 0 and game.s.hp == 15, "new journey returns to marsh")


func rehearse(phase: int, longer: bool) -> void:
	var game := Game.new()
	game.s.longer = longer
	game.practice(phase)
	var late := phase == 4
	var extra := 30 if longer else 0
	check(game.s.hp == (9 if late else 18) and game.s.boss == 1, "practice entry")
	var first := game.score()
	var warnings := 0
	var launches := []
	for tick in 2400:
		if game.s.phase != "duel":
			break
		var score := game.score()
		if tick < first.cycle:
			if score.rain:
				warnings += 1
				if score.beat == score.warn:
					check(score.lanes.size() == (5 if late else 3), "target and flank lanes")
			if score.beat == score.drop:
				launches.append(score.beat)
		var input := controls(vesper,tick,longer)
		input.act = true
		if late:
			# Starting in the second phase adds a first-cycle retaliation.
			if tick >= 325 + extra * 3 and tick < 336 + extra * 3:
				input.right = true
			if tick == 744 + extra * 6:
				input.jump = true
		game.tick(input)
	var expected := [162 + extra * 2]
	if late:
		expected.append(354 + extra * 4)
	check(launches == expected and warnings == (54 + extra) * expected.size(), "full rain warnings")
	check(game.s.phase == "won" and game.s.hearts == 4, "no-hit practice with charcoal alone")
	check(game.s.awards.is_empty() and not game.advance_boss(), "practice isolated from the journal")
	for boundary in [first.start - 1, first.start, first.end - 1, first.end]:
		game.practice(phase)
		game.s.t = boundary
		game.s.shots = [{"kind":"mark", "x":530, "y":240, "vx":240, "vy":0}]
		game.tick()
		check(game.s.hits == int(boundary >= first.start and boundary < first.end), "opening boundary")


func moving_print() -> void:
	for i in 3:
		var game := Game.new()
		game.s.boss = 1
		game.s.selected = i
		game.start_route()
		game.finish_route()
		game.start_duel()
		for t in 420:
			game.tick(controls(vesper, t))
		check(game.s.pinned == i and game.s.pin_left == 462, "pin starts as the bell closes")
		var start: int = game.s.print_x
		for t in range(420, 651):
			if game.s.print_x not in game.tracks():
				check(false, "moving track and borrow position diverged")
				break
			game.tick(controls(vesper,t))
		check(start != game.s.print_x and game.s.pin_left == 231, "moving at mid-pin")
		var resume := Game.new()
		resume.s = bytes_to_var(var_to_bytes(game.s))
		for t in range(651, 882):
			var input := controls(vesper,t)
			game.tick(input)
			resume.tick(input)
		check(game.s == resume.s and game.s.pinned == -1, "moving print returns after replay")

		# A separate fresh encounter tests the exact edge of a moving footprint.
		game.retry()
		game.start_duel()
		for t in 420:
			game.tick(controls(vesper,t))
		game.s.x = game.s.print_x + 33
		check(not game.can_borrow(), "just outside moving print")
		game.s.x -= 1
		game.s.ink = 0
		game.tick({"next":true,"use":true})
		check(game.s.borrowed and game.s.cd[i] == 299 and game.s.ink == 0,
			"borrow overrules selected card and empty ink")
		game.retry()
		check(game.s.mem[game.s.ids[i]].explore == 1, "bank a moving-track memory")


func interception() -> void:
	for hazard in ["quill","feather","chime"]:
		for index in [-1,1,2]:
			var game := Game.new()
			game.practice(3)
			game.s.shots = [{"kind":hazard,"x":270,"y":294,"vx":0,"vy":0}]
			game.s.selected = maxi(index,0)
			game.tick({"use":index >= 0})
			var hurt: bool = index < 0 or (hazard == "chime" and index == 1)
			check(game.s.hearts == (3 if hurt else 4), "net catches feathers, shell stops all")
			if hurt:
				check(game.s.last_hit == Game.CAUSES[hazard], "named rookery damage")
