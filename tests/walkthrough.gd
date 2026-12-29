extends SceneTree
## Inputs only. Record this from the command line with Godot Movie Maker.
const MOVES = {
	75:"use", 272:"use", 516:"next", 571:"use", 663:"jump", 778:"use",
	875:"next", 905:"left", 982:"right", 1037:"jump",
	1077:"jump", 1116:"jump", 1155:"act", 1270:"right", 1390:"use",
	3100:"use", 3225:"use"
}
var host
var clips := []

func _init():
	if "--test" not in OS.get_cmdline_user_args():
		push_error("Pass -- --test to isolate test saves")
		quit(1)
		return
	run.call_deferred()

func run():
	for name in ["rules_purl","vesper"]:
		clips.append(JSON.parse_string(FileAccess.get_file_as_string("res://tests/"+name+".json")))
	host = preload("res://main.tscn").instantiate()
	root.add_child(host)
	host.archive.base="user://movie-"
	host.set_physics_process(false)
	host.set_process_input(false)
	if DisplayServer.get_name()=="headless":
		host.ui.visible=false
	for frame in 5106:
		await physics_frame
		var input = {}
		if MOVES.has(frame):
			input[MOVES[frame]] = true
		if frame>=173 and frame<247: input.right = true
		if frame>=351 and frame<470: input.act = true
		if frame==3099:
			assert(host.s.phase=="won" and host.s.hits==15 and host.s.borrowed and host.s.hearts==4)
		if host.s.phase=="duel":
			for interval in clips[host.s.boss].inputs:
				if interval[1]<=host.s.t and host.s.t<interval[2]:
					input[interval[0]]=true
		host.process_keys(input)
		if host.ui.visible:
			host.ui.refresh()
		if frame%300==0:
			print("Frame ",frame,"  ",host.book," / ",host.s.phase,"  ",host.s.t)
	assert(host.s.phase=="won" and host.s.boss==1 and host.s.pinned==-1)
	assert(host.s.hits==18 and host.s.hearts==4)
	print("PASS • journal lesson, borrowed Purl and two victories without damage")
	for file in ["journey","journey.bak"]:
		DirAccess.remove_absolute(host.archive.base+file)
	host.shutdown()
