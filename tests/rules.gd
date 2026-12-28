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
