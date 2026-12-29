extends SceneTree
## Inputs only. Record this from the command line with Godot Movie Maker.
const MOVES = {
	120:"use", 380:"dash", 478:"next", 518:"left", 610:"right", 677:"jump",
	725:"jump", 765:"jump", 805:"jump", 850:"jump", 896:"jump", 940:"act",
	1065:"next", 1168:"right", 1245:"prev", 1345:"right", 1440:"use"
}
var host
var recording:Dictionary

func _init():
	if "--test" not in OS.get_cmdline_user_args():
		push_error("Pass -- --test to isolate test saves")
		quit(1)
		return
	run.call_deferred()

func run():
	recording = JSON.parse_string(FileAccess.get_file_as_string("res://tests/rules_purl.json"))
	host = preload("res://main.tscn").instantiate()
	root.add_child(host)
	host.archive.base="user://movie-"
	host.set_physics_process(false)
	host.set_process_input(false)
	if DisplayServer.get_name()=="headless":
		host.ui.visible=false
	for frame in 3160:
		await physics_frame
		var input = {}
		if MOVES.has(frame):
			input[MOVES[frame]] = true
		if host.s.phase=="duel":
			for interval in recording.inputs:
				if interval[1]<=host.s.t and host.s.t<interval[2]:
					input[interval[0]]=true
		host.process_keys(input)
		if host.ui.visible:
			host.ui.refresh()
		if frame%300==0:
			print("Frame ",frame,"  ",host.book," / ",host.s.phase,"  ",host.s.t)
	assert(host.s.phase=="won" and host.s.borrowed and host.s.pinned==-1)
	assert(host.s.hits==15 and host.s.hearts==4)
	print("PASS • full journey with borrowed Purl and no damage")
	for file in ["journey","journey.bak"]:
		DirAccess.remove_absolute(host.archive.base+file)
	host.shutdown()
