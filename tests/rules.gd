extends SceneTree
const Game := preload("res://rules/game.gd")
var passed := 0
var failures := 0


func verify(condition: bool, name: String) -> void:
	if not condition:
		failures += 1
		push_error(name)
	else:
		passed += 1


func _init() -> void:
	route()
	first_duel()
	movement()
	boss()
	overhead_pins()
	routes()
	responses()
	borrowing()
	memory()
	print("Rules checks: %d passed, %d failed" % [passed, failures])
	quit(int(failures > 0))


func route() -> void:
	var game := Game.new()
	verify(game.preview() == {"ink": 1, "stitches": 4}, "defend 1/3/5")
	game.start_route()
	game.finish_route()
	verify(game.s.phase == "camp" and game.s.ink == 1 and game.s.stitches == 4, "guard outcome")
	for id in game.s.ids:
		verify(game.s.mem[id].guard == 2, "%s earns 2 Guard" % id)
	game.plan()
	game.place(2, 2)
	verify(game.preview() == {"ink": 3, "stitches": 2}, "forage 1/2/3")
	game.start_route()
	for i in 2880:
		game.tick()
	verify(game.s.phase == "camp" and game.s.ink == 3 and game.s.stitches == 2, "real time outcome")
	game.plan()
	game.place(0, 4)
	game.start_route()
	game.finish_route()
	verify(game.s.phase == "torn", "replan on failure")


func first_duel() -> void:
	var game := Game.new()
	game.start_route()
	game.finish_route()
	verify(game.choose(2, "guard"), "stack claws")
	game.s.selected = 2
	game.start_duel()
	for i in 46:
		game.tick({"left": true, "jump": i == 0})
	game.tick({"use": true})
	verify(game.s.shield and game.s.blocks == 2 and game.s.ink == 0, "Knell")
	for i in 433:
		game.tick({"right":i==0,"act":true,"jump":i==76})
	verify(game.s.pinned == 2 and game.s.pin_left == 540, "card pinned")
	for i in 540:
		game.tick({"prev":i==128,"use":i==162,"jump":i==74,"right":i>=302 and i<327})
	verify(game.s.pinned == -1, "card returned")
	for i in 1200:
		game.tick()
	verify(game.s.phase == "lost" and game.s.last_hit != "", "defeat feedback")
	game.retry()
	verify(game.s.mem.knell.explore == 1 and game.s.ink == 1, "retry retains memory and route ink")


func duel():
	var game := Game.new()
	game.start_route()
	game.finish_route()
	game.start_duel()
	return game


func movement() -> void:
	var game = duel()
	game.tick({"dash": true})
	for i in 8:
		game.tick()
	verify(is_equal_approx(game.s.x, 324.0) and game.s.dash == 0, "dash 9 ticks")
	for i in 39:
		game.tick()
	verify(game.s.dash_cd == 0, "dash cooldown")
	game = duel()
	game.tick({"act": true})
	for i in 24:
		game.tick({"act": i == 17})
	verify(game.s.act_cd == 23 and game.s.shots.size() == 2, "100 ms mark buffer")
	for direction in [-1, 1]:
		game = duel()
		for i in 100:
			game.tick({"left": direction == -1, "right": direction == 1, "jump": i == 20 if direction == -1 else i == 39})
			if game.s.grounded and game.s.y == 264:
				break
		verify(game.s.y == 264 and game.s.grounded, "reach ledge %d with real controller" % direction)
	for delay in [5, 6]:
		game = duel()
		game.s.x = 220
		game.s.y = 264
		game.tick({"right": true})
		for i in range(1, delay):
			game.tick()
		game.tick({"jump": true})
		verify((game.s.vy < 0) == (delay == 5), "90 ms jump grace: %d" % delay)
	game = duel()
	game.tick({"jump": true})
	for i in 43:
		game.tick({"jump": i == 36})
	verify(game.s.vy < 0 and not game.s.grounded, "landing jump buffered")
	game = duel()
	game.tick({"dash": true})
	impact(game, "pin")
	game.tick()
	verify(game.s.hearts == 3, "dash gives no immunity")
	for i in 71:
		impact(game, "pin")
		game.tick()
	verify(game.s.hearts == 3, "1.2 seconds of protection")
	impact(game, "pin")
	game.tick()
	verify(game.s.hearts == 2, "protection expires")


func impact(game, kind: String) -> void:
	game.s.shots.append({"kind": kind, "x": game.s.x, "y": game.s.y - 16, "vx": 0, "vy": 0})


func boss() -> void:
	for phase in [1, 2]:
		for instant in [299, 300, 479, 480]:
			var game := Game.new()
			game.practice(phase)
			game.s.t = instant
			game.s.seals = 1
			game.s.shots = [{"kind": "mark", "x": 530, "y": 240, "vx": 240, "vy": 0}]
			game.tick()
			var exposed: bool = instant in [300, 479]
			verify(game.s.hits == int(exposed), "contact on tick %d in phase %d" % [instant, phase])
		var fight := Game.new()
		fight.practice(phase)
		var warnings := 0
		for i in 300:
			if fight.score().aim:
				warnings += 1
			fight.tick()
		verify(warnings == (42 if phase == 2 else 0), "delayed pin warning duration")
		var pin_times := []
		for event in fight.s.events:
			if event.kind in ["pin", "delayed", "crease"]:
				pin_times.append(event.tick)
		verify(pin_times == [60, 87, 156 if phase == 2 else 114, 246], "attack score")
	for reverse in [false, true]:
		var game = duel()
		game.s.t = 300
		game.s.seals = 1
		game.s.hearts = 1
		game.s.hp = 1
		impact(game, "pin")
		game.s.shots.append({"kind": "mark", "x": 530, "y": 216, "vx": 240, "vy": 0})
		if reverse:
			game.s.shots.reverse()
		game.tick()
		verify(game.s.phase == "won" and game.s.hearts == 0, "victory wins simultaneous lethal trade")
	var lane = duel()
	lane.s.t = 300
	lane.s.seals = 1
	lane.s.x = 470
	lane.s.y = 264
	for i in 68:
		lane.tick({"act": true})
	verify(lane.s.hits == 3 and lane.s.ink == 2, "right ledge lane and third hit ink")


func overhead_pins() -> void:
	for longer in [false,true]:
		var game := Game.new()
		game.s.longer = longer
		game.practice(1)
		verify(game.score().drop == -1, "first volley teaches a safe opening")
		game.s.t = game.score().cycle
		var strike := game.score()
		verify(strike.warn == strike.start, "falling pins begin at the second opening")
		for second in [false,true]:
			game.practice(2 if second else 1)
			if not second:
				game.s.t = game.score().cycle
			var cue := game.score()
			game.s.t += cue.warn - 1
			game.tick()
			var planted: Dictionary = game.s.duplicate(true)
			var lanes: Array = game.score().lanes.duplicate()
			verify(lanes[0] == 270 and lanes.size() == (3 if second else 1), "lock current position")
			for t in range(cue.warn,cue.drop):
				var pose := game.score()
				if not pose.rain or pose.lanes != lanes:
					verify(false, "a falling pin changed target after its warning")
					break
				game.tick({"right": t < cue.warn + 13})
			verify(not game.score().rain and cue.drop-cue.warn == (90 if longer else 60), "full lane warning")
			var restore := Game.new()
			restore.s = bytes_to_var(var_to_bytes(game.s))
			game.tick()
			verify(game.s.shots.size() == lanes.size(), "one drop per line")
			for i in 49:
				game.tick()
			for i in 50:
				restore.tick()
			verify(game.s == restore.s and game.s.hearts == 4, "step between pins after reloading")
			game.s = planted
			for i in cue.drop - cue.warn + 50:
				game.tick({"act": true})
			verify(game.s.last_hit == "Falling pin" and game.s.hearts == 3, "shooting in place is unsafe")


func routes() -> void:
	for a in 6:
		for b in 6:
			for c in 6:
				if a == b or a == c or b == c:
					continue
				var game := Game.new()
				for i in 3:
					game.place(i, [a, b, c][i])
				var prediction := game.preview()
				game.start_route()
				game.finish_route()
				var outcome := {"ink": game.s.ink, "stitches": game.s.stitches}
				verify(game.s.stops == [a, b, c] and prediction == outcome, "plan %s" % [game.s.stops])
	var skipped := Game.new()
	skipped.place(2, 0)
	skipped.start_route()
	verify(skipped.s.ink == 2, "resolve stop zero at t=0")
	var stepped := Game.new()
	stepped.s = skipped.s.duplicate(true)
	var full := Game.new()
	full.s = skipped.s.duplicate(true)
	for i in 1440:
		full.tick()
	verify(full.s.ink == 3 and full.s.stop == 0, "resolve stop zero at t=24s")
	for i in 1440:
		full.tick()
	skipped.finish_route()
	for i in 12:
		stepped.step_route()
	verify(full.s == skipped.s and skipped.s == stepped.s and full.s.ink == 3, "identical route and no third arrival")
	var challenge := Game.new()
	challenge.reset(true)
	challenge.start_route()
	challenge.finish_route()
	verify(challenge.s.awards.is_empty() and not challenge.choose(0, "guard"), "challenge has no upgrades")


func companion(id: String, response: String):
	var game = duel()
	game.s.selected = game.s.ids.find(id)
	game.s.choice[id] = response
	game.s.mem[id].guard = 0
	game.s.ink = 5
	return game


func responses() -> void:
	var game = companion("sedge", "guard")
	impact(game, "pin")
	game.tick({"use": true})
	verify(game.s.barrier == 0 and game.s.hearts == 4 and game.s.vy == -395, "launch barrier consumes one pin")
	verify(game.s.pending.size() == 1 and game.s.cd[0] == 299, "launch guard and cooldown")
	game = companion("sedge", "base")
	game.s.grounded = false
	game.s.y = 290
	impact(game, "crease")
	game.tick({"use": true})
	verify(game.s.vy == -395 and game.s.pending.size() == 1, "base launch over crease from midair")
	game = companion("sedge", "explore")
	game.tick({"use": true, "jump": true})
	game.tick()
	verify(game.s.double_jump and game.s.vy == -380, "launch requires fresh press")
	game.tick({"jump": true})
	verify(not game.s.double_jump and game.s.vy == -285, "second jump is 300/s")
	game = companion("purl", "guard")
	game.s.hearts = 2
	impact(game, "pin")
	impact(game, "delayed")
	game.tick({"use": true})
	verify(game.s.hearts == 3 and game.s.shots.is_empty() and game.s.pending.size() == 1, "first catch heals once")
	game = companion("purl", "explore")
	game.s.seals = 1
	game.s.x = 470
	impact(game, "pin")
	game.tick({"use": true})
	verify(game.s.shots[0].kind == "return" and game.s.pending.size() == 2, "return and both memories")
	for i in 25:
		game.tick()
	verify(game.s.hp == 14 and game.s.hits == 0, "return damages Orra without earning ink")
	for guarded in [true, false]:
		game = companion("knell", "guard" if guarded else "base")
		impact(game, "crease")
		impact(game, "pin")
		game.tick({"use": true})
		verify(game.s.hearts == (4 if guarded else 3) and not game.s.blocks, "claw capacity")
	game = companion("knell", "explore")
	game.tick({"use": true})
	verify(game.s.x == 342, "72 unit slide")
	game = companion("knell", "explore")
	game.s.x = 48
	game.tick({"left": true, "use": true})
	verify(game.s.x == 24, "slide stops at wall")
	game.tick({"next": true, "use": true})
	verify(game.s.ink == 3 and game.s.cd == [299, 0, 298], "independent cooldowns")


func borrowing() -> void:
	for index in 3:
		var game = duel()
		game.s.selected = index
		for t in 480:
			game.tick({"left": t < 46, "jump": t == 0, "use": t == 41})
		verify(game.s.pinned == index, "pin selected card")
		game.s.ink = 0
		game.s.x = game.s.print_x + 33
		verify(not game.can_borrow(), "outside print")
		game.s.x = game.s.print_x + 32
		verify(game.can_borrow(), "within print")
		game.tick({"next": true, "use": true})
		verify(game.s.ink == 0 and game.s.cd[index] == 299 and game.s.borrowed, "borrow overrides selected companion")
		verify(not game.can_borrow() and game.s.pending.size() == 1, "single-use print and memory")
		for i in 269:
			game.tick({"left":i<100,"jump":i==22})
		var resumed := Game.new()
		resumed.s = bytes_to_var(var_to_bytes(game.s))
		for i in 270:
			game.tick()
			resumed.tick()
		verify(resumed.s == game.s and resumed.s.pinned == -1 and resumed.s.t == 1020, "return after reload")


func memory() -> void:
	var game := Game.new()
	for lap in 2:
		if lap == 1:
			game.plan()
		game.place(2, 2)
		game.start_route()
		game.finish_route()
		for attempt in 2:
			game.start_duel()
			verify(game.s.shots.is_empty() and game.s.hearts == 4 and not game.s.invuln, "clean spawn")
			game.s.x = 160
			game.s.selected = 2
			impact(game, "pin")
			game.tick({"use": true})
			for i in 2000:
				game.tick()
			verify(game.s.phase == "lost", "award even after loss")
			game.retry()
			verify(game.s.ink == 3 and game.s.mem.knell == {"explore": lap + 1, "guard": lap + 1}, "no duplicate awards")
		verify(game.choose(2, "explore") == (lap == 1), "unlock after two separate encounters")
	verify(game.choose(2, "guard") and game.choose(2, "base") and game.choose(2, "explore"), "free reversal")
	game.s = bytes_to_var(var_to_bytes(game.s))
	verify(game.s.choice.knell == "explore" and game.s.mem.knell.explore == 2, "save learned response")
	game = duel()
	for attempt in 2:
		game.s.x = 160
		game.tick({"use": true})
		game.retry()
		verify(game.s.mem.sedge.explore == 1, "pause retry banks gains exactly once")
		game.start_duel()
	var history: Dictionary = game.s.awards.duplicate()
	game.plan()
	verify(game.s.awards == history and history.has("1/sedge/duel/explore"), "retain encounter award history")
