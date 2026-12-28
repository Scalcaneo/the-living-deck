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
		game.tick()
	verify(game.s.pinned == 2 and game.s.pin_left == 540, "card pinned")
	for i in 540:
		game.tick()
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
	lane.s.x = 470
	lane.s.y = 264
	for i in 68:
		lane.tick({"act": true})
	verify(lane.s.hits == 3 and lane.s.ink == 2, "right ledge lane and third hit ink")
