extends SceneTree
## Run with --script tests/session.gd -- --test.
## Drive the same host commands as live input, with isolated, disposable disk slots.

const Scene := preload("res://main.tscn")
var host
var prefix := "user://qa-session-%d-" % OS.get_process_id()
var checks := 0
var failures := 0


func _init() -> void:
	if "--test" not in OS.get_cmdline_user_args():
		push_error("Pass -- --test to isolate this fixture from player saves")
		quit(2)
		return
	run.call_deferred()


func verify(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		push_error(label)
		failures += 1


func restart() -> void:
	if host:
		host.free()
	host = Scene.instantiate()
	root.add_child(host)
	host.set_physics_process(false)
	host.archive.base = prefix
	# The sandbox deliberately skips normal startup reads.
	host.saved = host.archive.read_slot("journey")
	host.drill = host.archive.read_slot("practice")
	host.prefs.merge(host.archive.read_slot("options"), true)
	host.keys.apply(host.prefs.map)
	host.apply_options()


func tap(action: String) -> void:
	host.process_keys({action: true})


func select(item: String) -> void:
	var index: int = host.rows().find(item)
	verify(index >= 0, "menu %s missing %s" % [host.menu, item])
	if index == -1:
		return
	for step in posmod(index - host.cursor, host.rows().size()):
		tap("down")
	tap("use")


func save_and_return() -> void:
	var state: Dictionary = host.s.duplicate(true)
	tap("pause")
	for i in 10:
		host.process_keys({})
	verify(host.s == state, "menu freezes simulation")
	select("Save and return")
	verify(host.menu == "cover", "save and return to cover")


func show_screen(label: String) -> void:
	host.ui.refresh()
	await process_frame
	var actions := []
	var bounds := Rect2(0, 0, 1280, 720)
	var in_bounds := true
	for hit in host.clicks:
		in_bounds = in_bounds and bounds.encloses(hit[0])
		actions.append(hit[1])
	verify(in_bounds and not actions.is_empty(), label + " active input regions fit the viewport")
	if host.menu:
		verify(actions == range(host.rows().size()), label + " menu isolates input")
	else:
		verify("pause" in actions and "use" in actions, label + " pause and interact available")
	if host.s.phase == "duel":
		verify("select0" in actions and "select1" in actions and "select2" in actions, "all cards reachable")
		verify(host.ui.cards[host.s.selected].z_index == 2, "selected card is foremost")


func run() -> void:
	restart()
	await migration()
	await slow_inputs()
	await challenge()
	restart()
	host.prefs.quiet=false
	host.prefs.slow=false
	host.start_journey(false)
	tap("dash")
	tap("act")
	tap("use")
	host.ui.refresh()
	var a = host.s.selected
	tap("next")
	var b = host.s.selected
	host.ui.refresh()
	for tick in 3: host.process_keys({})
	host.ui.refresh()
	var cards = host.ui.cards
	verify(cards[b].z_index==2 and cards[b].position.y>77 and cards[b].position.y<92,
		"immediate selection while rising")
	verify(is_equal_approx(cards[b].position.y+cards[a].position.y,169.0),"balanced card heights")
	tap("prev")
	host.ui.refresh()
	verify(cards[a].z_index==2 and cards[b].position.y>77,"reverse in mid-flip")
	host.prefs.quiet=true
	host.ui.refresh()
	verify(cards[a].position.y==92 and cards[b].position.y==77, "quiet mode seats cards immediately")
	await replay_lesson()
	for slot in ["journey", "options", "practice", "exercise"]:
		for suffix in ["", ".bak", ".tmp", ".bak.tmp"]:
			var path: String = prefix + slot + suffix
			if FileAccess.file_exists(path):
				verify(DirAccess.remove_absolute(path) == OK, "clean %s" % path)
	host.free()
	print("Session checks: %d passed, %d failed" % [checks - failures, failures])
	quit(int(failures > 0))


func migration() -> void:
	select("Begin journey")
	verify(host.book == "intro", "first wet print")
	tap("dash")
	tap("right")
	tap("next")
	tap("right")
	var forecast = host.game.forecast_route()
	verify(forecast.visits==[2,1,1], "truncate per-card forecast at the last stitch")
	tap("act")
	verify(host.ui.station_label(1,host.s,false)=="Gathered 1 ink", "only completed forages count")
	verify(host.ui.station_label(2,host.s,false)=="Blocked 1 pin", "show guard counts, not projected marks")
	verify(host.s.phase == "torn" and host.s.stitches == 0, "one guarded stop fails")
	await show_screen("torn")
	tap("use")
	tap("left")
	verify(host.s.phase == "plan" and host.s.stops == [2, 3, 5], "repair the route")
	tap("jump")
	tap("jump")
	verify(host.stepping and host.s.t == 240, "step once")
	save_and_return()
	restart()
	select("Continue")
	host.process_keys({})
	verify(host.s.phase == "route" and host.stepping and host.s.t == 240, "restore step mode from disk")
	tap("act")
	tap("right")
	verify(host.s.phase == "camp" and host.s.ink == 3 and host.s.choice.purl == "guard", "learn at camp")
	await show_screen("camp")


func slow_inputs() -> void:
	tap("pause")
	select("Settings")
	var effects = host.prefs.effects
	var habitat = host.prefs.ambience
	var next_level = posmod(host.prefs.music+10,110)
	select("music")
	verify(host.prefs.music==next_level and host.prefs.effects==effects and host.prefs.ambience==habitat,
		"the music slider is independent")
	for option in ["slow", "toggle", "contrast", "large", "quiet"]:
		select(option)
	await show_screen("settings")
	select("Back")
	select("Resume")
	tap("use")
	tap("act")
	host.process_keys({})
	host.process_keys({})
	tap("jump")
	verify(host.s.t == 3 and host.autofire and host.waiting.has("jump"), "fourth frame defers jump")
	save_and_return()
	restart()
	select("Continue")
	verify(host.prefs.music==next_level,"restore the music preference")
	verify(host.prefs.slow and host.prefs.toggle and host.autofire, "restore settings and held charcoal")
	verify(host.s.t == 3 and host.waiting.has("jump"), "restore queued jump on same tick")
	host.process_keys({})
	verify(host.s.vy < 0 and host.waiting.is_empty(), "use queued input exactly once")
	for i in 31:
		host.process_keys({})
	verify(host.s.t == 27 and host.s.act_cd == 21, "two shots after 36 host frames at 75 percent")
	tap("pause")
	select("Retry at camp")
	verify(host.s.phase == "camp" and host.s.ink == 3 and host.s.choice.purl == "guard", "pause retry")
	tap("pause")
	select("Replan route")
	verify(host.s.phase == "plan" and host.s.mem.purl.guard == 2, "replan retains memories")
	save_and_return()


func challenge() -> void:
	select("Settings")
	select("toggle")
	select("slow")
	select("Back")
	select("New journey")
	select("No memory challenge")
	select("Replace journal")
	tap("dash")
	tap("next")
	tap("act")
	tap("right")
	verify(host.s.challenge and host.s.awards.is_empty() and host.s.choice.purl == "base", "no response in challenge")
	await show_screen("challenge")
	tap("use")
	var recording = JSON.parse_string(FileAccess.get_file_as_string("res://tests/rules_purl.json"))
	for t in int(recording.result.ticks):
		if t == 750:
			verify(host.s.borrowed and host.s.pin_left == 270, "half cycle after borrowing")
			var journey: Dictionary = host.s.duplicate(true)
			save_and_return()
			await practice()
			select("Continue")
			verify(host.s == journey, "practice preserves the paused challenge")
		if t == 1020:
			verify(host.s.pinned == -1, "unpin on schedule after switching modes")
		if t in [508, 610, 655, 743]:
			await show_screen("play-%d" % t)
		var buttons := {}
		for event in recording.inputs:
			if t >= event[1] and t < event[2]:
				buttons[event[0]] = true
		host.process_keys(buttons)
	verify(host.s.phase == "won" and host.s.hearts == 4 and host.s.awards.is_empty(), "challenge victory")
	await show_screen("victory")
	restart()
	select("Continue")
	verify(host.s.phase == "won" and host.s.challenge, "victory saved automatically")


func practice() -> void:
	select("Practice")
	select("Delayed pin")
	verify(host.s.practice == 2 and host.s.hp == 7 and host.s.ink == 5, "phase two practice")
	for i in 121:
		host.process_keys({})
	verify(host.game.score().aim, "held pin is visible")
	await show_screen("practice")
	save_and_return()
	restart()
	select("Practice")
	select("Resume practice")
	verify(host.s.practice == 2 and host.s.t == 121, "practice restores own tick")
	tap("pause")
	select("Restart practice")
	verify(host.s.practice == 2 and host.s.t == 0 and host.s.shots.is_empty(), "restart current phase")
	save_and_return()

func replay_lesson() -> void:
	restart()
	var journal = host.saved.duplicate(true)
	var duel = host.drill.duplicate(true)
	select("Practice")
	select("Field lesson")
	host.prefs.slow=false
	for i in 75: tap("right")
	tap("use")
	var snapshot = host.exercise.s.duplicate(true)
	verify(snapshot.launch>0, "practice free leap")
	await save_and_return()
	restart()
	select("Practice")
	select("Field lesson")
	verify(host.exercise.s==snapshot and host.lesson_only, "restore a practice leap")
	tap("dash")
	verify(host.menu=="practice", "exit the rehearsal")
	verify(host.saved==journal and host.drill==duel, "preserve both other slots")
	select("Vesper  ·  Storm")
	verify(host.s.boss==1 and host.s.practice==4 and host.s.hp==9, "storm drill")
	await save_and_return()
	restart()
	select("Practice")
	select("Resume practice")
	verify(host.s.boss==1 and host.s.delayed and host.saved==journal, "restore a separate storm drill")
