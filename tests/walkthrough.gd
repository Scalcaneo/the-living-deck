extends SceneTree
## Input-only recording. Movie Maker captures the same tick stream tested headlessly.
const MOVES = {
	75:"use",272:"use",516:"next",571:"use",663:"jump",746:"next",811:"use",890:"use",
	987:"next",1017:"left",1094:"right",1149:"jump",
	1189:"jump",1228:"jump",1267:"act",1382:"right",1502:"use"
}
var host
var frames = 0
var highlights = false

func _init():
	if "--test" not in OS.get_cmdline_user_args():
		push_error("Pass -- --test to isolate test saves")
		quit(1)
		return
	highlights = "--highlights" in OS.get_cmdline_user_args()
	run.call_deferred()

func step(actions:Dictionary, visible=true):
	if visible:
		await physics_frame
		frames+=1
	var foley = host.audio
	if not visible: host.audio = null
	host.process_keys(actions)
	if not visible:
		host.audio = foley
		host.last_serial = host.s.serial
	if visible and host.ui.visible:
		host.ui.refresh()

func run():
	host = preload("res://main.tscn").instantiate()
	root.add_child(host)
	host.archive.base="user://movie-"
	host.set_physics_process(false)
	host.set_process_input(false)
	if DisplayServer.get_name()=="headless": host.ui.visible=false
	for frame in 1503:
		var input = {}
		if MOVES.has(frame): input[MOVES[frame]] = true
		if frame>=173 and frame<247: input.right = true
		if frame>=351 and frame<470: input.act = true
		await step(input)
	var ids = ["rules_purl","vesper","brine","flint","loom","prism","tempest"]
	for index in ids.size():
		var name = ids[index]
		var clip = JSON.parse_string(FileAccess.get_file_as_string("res://tests/"+name+".json"))
		if index>0:
			await step({"use":true})
			for i in 3:
				if host.s.selected==int(clip.selected): break
				await step({"next":true})
			for t in (49 if highlights else 111): await step({})
			await step({"use":true})
		assert(host.s.phase=="duel" and host.s.boss==index)
		print("Frame ",frames,"  ",name)
		for t in int(clip.result.ticks):
			var actions = {}
			for entry in clip.inputs:
				if entry[1]<=t and t<entry[2]: actions[entry[0]]=true
			# In the short cut, skip the middle cycles after showing a complete
			# opening. The same inputs still simulate every intervening tick.
			var show_tick = not highlights or t<host.game.score().cycle+(165 if index==0 else 0) or t>=clip.result.ticks-147
			await step(actions,show_tick)
		assert(host.s.phase=="won" and host.s.hearts==4 and host.s.t==clip.result.ticks)
		assert(index!=0 or host.s.borrowed)
		for t in (174 if index==6 else 63 if highlights else 135): await step({})
	print("PASS • journal lesson, borrowed Purl and seven victories without damage in ",frames," frames")
	for file in ["journey","journey.bak"]:
		DirAccess.remove_absolute(host.archive.base+file)
	host.shutdown()
