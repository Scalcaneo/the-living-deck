extends SceneTree
## An external runner also usable against the exported Linux executable.
var host
var output:String

func _init():
	var args = OS.get_cmdline_user_args()
	if "--test" not in args or not args[-1].is_absolute_path():
		push_error("Pass -- --test followed by the absolute project directory")
		quit(1)
		return
	run.call_deferred(args[-1])

func photograph(name):
	host.ui.refresh()
	await RenderingServer.frame_post_draw
	var frame = root.get_texture().get_image()
	if frame.is_empty() or frame.save_png(output.path_join(name+".png"))!=OK:
		push_error("Capture failed for "+name)
		quit(1)

func run(folder):
	var demo = JSON.parse_string(FileAccess.get_file_as_string(folder+"/tests/rules_purl.json"))
	output = folder+"/build/stills"
	DirAccess.make_dir_recursive_absolute(output)
	host = load("res://main.tscn").instantiate()
	root.add_child(host)
	host.archive.base = "user://desktop-check-"
	host.set_physics_process(false)
	host.set_process_input(false)
	await photograph("cover")
	host.process_keys({"use":true})
	for t in 170: host.process_keys({})
	await photograph("intro")
	host.process_keys({"use":true})
	for t in 27: host.process_keys({})
	host.process_keys({"next":true})
	await photograph("plan")
	host.process_keys({"act":true})
	for t in 72: host.process_keys({})
	await photograph("camp")
	host.process_keys({"use":true})
	for t in int(demo.result.ticks):
		var input = {}
		for interval in demo.inputs:
			if interval[1]<=t and t<interval[2]:
				input[interval[0]]=true
		host.process_keys(input)
		if t in [146,333,512,610,650,1215]:
			await photograph("duel-"+str(t))
		if t==1215:
			host.timeline=true
			await photograph("collision")
			host.timeline=false
			host.prefs.large=true
			host.prefs.quiet=true
			host.prefs.contrast=true
			await photograph("comfort")
			host.prefs.large=false
			host.prefs.quiet=false
			host.prefs.contrast=false
	for t in 152: host.process_keys({})
	await photograph("unfastened")
	var s = host.s
	for file in ["journey","journey.bak"]:
		DirAccess.remove_absolute(host.archive.base+file)
	if s.phase!="won" or s.hearts!=4 or not s.borrowed or s.hits!=15 or s.pinned!=-1:
		push_error("Desktop replay diverged")
		quit(1)
	else:
		print("PASS • desktop replay, 15 marks, 4 hearts, borrowed and returned")
		host.shutdown()
