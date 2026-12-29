extends SceneTree
## Drive a packaged Linux or Windows executable through the same complete expedition.
var host
var output:String
var fixture_prefix:String
var cues := {}

func _init():
	var args = OS.get_cmdline_user_args()
	if "--test" not in args or not args[-1].is_absolute_path():
		push_error("Pass -- --test followed by the absolute project directory")
		quit(1)
		return
	run.call_deferred(args[-1])

func _finalize():
	if fixture_prefix.is_empty():
		return
	for slot in ["journey","practice","options"]:
		for suffix in ["",".bak",".tmp",".bak.tmp"]:
			var path = fixture_prefix+slot+suffix
			if FileAccess.file_exists(path) and DirAccess.remove_absolute(path)!=OK:
				push_error("Could not remove "+path)

func restore_mid_pin() -> bool:
	var snapshot = host.s.duplicate(true)
	if not snapshot.borrowed or snapshot.pin_left!=270 or not host.persist():
		return false
	var slot = host.archive.read_slot("journey")
	var backup = host.archive.read_slot("journey.bak")
	if slot.get("state")!=snapshot or backup.get("state",{}).get("phase")!="camp":
		return false
	host.cover()
	host.resume(slot)
	return host.s==snapshot

func photograph(name,expected=""):
	host.ui.refresh()
	await RenderingServer.frame_post_draw
	if "--record" in OS.get_cmdline_user_args() and expected:
		if not host.music or host.music.current!=expected or not host.music.channels[expected].playing:
			push_error("Expected music "+expected+" at "+name)
			quit(1)
			return
		cues[expected]=true
	var frame = root.get_texture().get_image()
	if frame.is_empty() or frame.save_png(output.path_join(name+".png"))!=OK:
		push_error("Capture failed for "+name)
		quit(1)

func run(folder):
	var demo = JSON.parse_string(FileAccess.get_file_as_string(folder+"/tests/rules_purl.json"))
	output = folder.path_join("build/stills-windows" if OS.get_name()=="Windows" else "build/stills")
	DirAccess.make_dir_recursive_absolute(output)
	host = load("res://main.tscn").instantiate()
	root.add_child(host)
	fixture_prefix = output.path_join("desktop-check-%d-"%OS.get_process_id())
	host.archive.base = fixture_prefix
	host.set_physics_process(false)
	host.set_process_input(false)
	await photograph("cover","cover")
	host.choose_menu("Settings")
	host.cursor=host.rows().find("music")
	await photograph("settings","cover")
	host.choose_menu("Back")
	host.process_keys({"use":true})
	for t in 170: host.process_keys({})
	await photograph("intro","intro")
	for i in 74: host.process_keys({"right":true})
	host.process_keys({"use":true})
	for i in 25: host.process_keys({})
	await photograph("leap","intro")
	for i in 38: host.process_keys({})
	for i in 110: host.process_keys({"act":true})
	await photograph("silk","intro")
	host.process_keys({"next":true})
	host.process_keys({"use":true})
	for i in 160:
		var pins = host.exercise.s.shots
		var jump = not pins.is_empty() and pins[0].x-host.exercise.s.x<52
		host.process_keys({"jump":jump})
	host.process_keys({"next":true})
	for tick in 70: host.process_keys({})
	await photograph("shield","intro")
	host.process_keys({"use":true})
	if host.exercise.s.seals!=1:
		push_error("Knell did not break the lesson seal")
		quit(1)
		return
	host.process_keys({"use":true})
	if host.book!="game":
		push_error("Failed to learn the journal actions")
		quit(1)
		return
	for t in 27: host.process_keys({})
	host.process_keys({"next":true})
	await photograph("plan","plan")
	host.process_keys({"use":true})
	for t in 180: host.process_keys({})
	await photograph("route","route")
	host.process_keys({"act":true})
	for t in 72: host.process_keys({})
	await photograph("camp","camp")
	host.process_keys({"use":true})
	for t in int(demo.result.ticks):
		if t==750 and not restore_mid_pin():
			push_error("Failed to rotate and resume the desktop save at tick 750")
			quit(1)
			return
		var input = {}
		for interval in demo.inputs:
			if interval[1]<=t and t<interval[2]:
				input[interval[0]]=true
		host.process_keys(input)
		if t in [55,108,146,333,512,610,650,877,1215]:
			await photograph("duel-"+str(t),"delayed" if t>=540 else "duel")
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
	await photograph("unfastened","won")
	var s = host.s
	if s.phase!="won" or s.hearts!=4 or not s.borrowed or s.hits!=15 or s.pinned!=-1:
		push_error("Desktop replay diverged")
		quit(1)
		return
	host.process_keys({"use":true})
	if host.s.boss!=1 or host.s.phase!="camp" or host.s.mem.purl.guard!=2:
		push_error("The party did not reach the Rookery with memories")
		quit(1)
		return
	await photograph("rookery","camp")
	host.process_keys({"use":true})
	var flight = JSON.parse_string(FileAccess.get_file_as_string(folder+"/tests/vesper.json"))
	for t in int(flight.result.ticks):
		if t==598:
			var suspended = host.s.duplicate(true)
			if not host.persist():
				push_error("Could not save the moving track")
				quit(1)
				return
			host.cover()
			host.resume(host.archive.read_slot("journey"))
			if host.s!=suspended:
				push_error("The moving print or marked lanes changed on resume")
				quit(1)
				return
		var actions = {}
		for interval in flight.inputs:
			if interval[1]<=t and t<interval[2]: actions[interval[0]]=true
		host.process_keys(actions)
		if t in [26,136,239,298,580,1249,1299]:
			await photograph("vesper-"+str(t),"tempest" if t>=924 else "vesper")
	if host.s.phase!="won" or host.s.hearts!=4 or host.s.hits!=18:
		push_error("Rookery replay diverged")
		quit(1)
		return
	for t in 152: host.process_keys({})
	await photograph("bells","won")
	print("PASS • Vesper, checkpoint during feather rain, 18 marks and 4 hearts")
	var names = ["brine","flint","loom","prism","tempest"]
	for stage in names.size():
		var id = names[stage]
		var music = "typhoon" if id=="tempest" else id
		var record = JSON.parse_string(FileAccess.get_file_as_string(folder+"/tests/"+id+".json"))
		host.process_keys({"use":true})
		if host.s.boss!=stage+2 or host.s.phase!="camp":
			push_error("Camp not reached for "+id)
			quit(1)
			return
		while host.s.selected!=record.selected:
			host.process_keys({"next":true})
		if stage==4: await photograph("spire","camp")
		host.process_keys({"use":true})
		var peak = 0
		var late = false
		for t in int(record.result.ticks):
			if t==188:
				var saved = host.s.duplicate(true)
				if not host.persist():
					push_error("Cannot save "+id)
					quit(1)
					return
				host.cover()
				host.resume(host.archive.read_slot("journey"))
				if saved!=host.s:
					push_error("Save diverged for "+id)
					quit(1)
					return
			var buttons = {}
			for interval in record.inputs:
				if interval[1]<=t and t<interval[2]: buttons[interval[0]]=true
			host.process_keys(buttons)
			peak=maxi(peak,host.s.shots.size())
			late=late or host.s.delayed
			if t in [68,157,247,303,338,507,712]:
				await photograph(id+"-"+str(t),music)
			if t==67 and stage==4:
				host.prefs.large=true
				host.prefs.contrast=true
				host.prefs.quiet=true
				await photograph("storm-comfort",music)
				host.prefs.large=false
				host.prefs.contrast=false
				host.prefs.quiet=false
		if host.s.phase!="won" or host.s.hearts!=4 or host.s.t!=record.result.ticks or not late:
			push_error("%s diverged at tick %d, phase %s, hearts %d, second phase %s"%[id,host.s.t,host.s.phase,host.s.hearts,late])
			quit(1)
			return
		for t in 130: host.process_keys({})
		await photograph(id+"-won","won")
		print("PASS • %s restored, both phases, %d projectiles at peak, no hits"%[id,peak])
	host.cover()
	host.choose_menu("Practice")
	host.cursor=host.rows().size()-2
	await photograph("drills","cover")
	host.choose_menu("First volley")
	await photograph("practice","practice")
	for t in 3600:
		host.process_keys({})
		if host.s.phase=="lost": break
	await photograph("defeat","lost")
	host.start_journey(false)
	for action in ["dash","right","next","right","act"]:
		host.process_keys({action:true})
	await photograph("torn","torn")
	if "--record" in OS.get_cmdline_user_args():
		if cues.size()!=18:
			push_error("Missing music cue")
			quit(1)
			return
		print("PASS • eighteen scene cues playing in the desktop mixer")
	print("PASS • desktop replay, mid-pin save and resume, 15 marks, 4 hearts, borrowed and returned")
	host.shutdown()
