extends Node2D

const Game = preload("res://rules/game.gd")
const ACTIONS = ["pause","debug_view","prev","next","left","right","up","down","jump","dash","act","use"]
const OPTIONS = {
	"slow":"Game speed", "tells":"Longer tells next duel", "toggle":"Charcoal",
	"contrast":"High contrast", "large":"Large labels", "quiet":"Reduced motion",
	"steady":"No flashes", "captions":"Sound captions", "effects":"Effects",
	"music":"Music", "ambience":"Marsh ambience", "full":"Fullscreen"
}
var prefs = {"slow":false,"tells":false,"toggle":false,"contrast":false,"large":false,"quiet":false,
	"steady":false,"captions":true,"effects":40,"music":70,"ambience":30,"full":false,"map":{}}
var archive = preload("res://archive.gd").new()
var keys = preload("res://bindings.gd").new()
var game = Game.new()
var exercise = preload("res://rules/lesson.gd").new()
var motion = preload("res://ui/motion.gd").new()
var s:Dictionary:
	get: return game.s
var book = "game"
var menu = ""
var backstack = []
var cursor = 0
var mark = ""
var ask = ""
var message = ""
var saved = {}
var drill = {}
var lesson_only = false
var mouse_held = ""
var slow_clock = 0
var waiting = {}
var autofire = false
var timeline = false
var stepping = false
var elapsed = 0
var leaf_tick = 0
var fold = 0
var last_serial = 0
var ui
var audio
var music
var clicks = []
var mouse_action = ""
var ignore_input = 0
var preview = -1
var sandbox = false
var exiting = false

func _ready():
	get_tree().auto_accept_quit = false
	sandbox = "--test" in OS.get_cmdline_user_args()
	if sandbox:
		archive.base = "user://fixture-"
	else:
		prefs.merge(archive.read_slot("options"),true)
		saved = archive.read_slot("journey")
		drill = archive.read_slot("practice")
	keys.apply(prefs.map)
	if (not sandbox or "--record" in OS.get_cmdline_user_args()) and DisplayServer.get_name() != "headless":
		audio = preload("res://sound/foley.gd").new()
		add_child(audio)
		music = preload("res://sound/music.gd").new()
		add_child(music)
	apply_options()
	cover()
	ui = preload("res://ui/atlas.gd").new()
	ui.h = self
	add_child(ui)

func cover():
	lesson_only = false
	mouse_held = ""
	book = "cover"
	menu = "cover"
	cursor = 0
	backstack.clear()
	mark = ""
	ask = ""
	preview = -1
	autofire = false
	waiting.clear()
	game.reset()

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if book == "cover" or persist():
			shutdown()
		else:
			open_menu("pause")
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not sandbox and menu=="":
		open_menu("pause")

func persist() -> bool:
	if not is_inside_tree() or book == "cover":
		return true
	var slot = {"state":s.duplicate(true),"book":book,"advance":stepping,"leaf":leaf_tick,
		"auto":autofire,"slow":slow_clock,"fold":fold,"waiting":waiting.duplicate()}
	if book=="intro":
		slot.lesson = exercise.s.duplicate(true)
	var slot_name = "practice" if s.practice else "journey"
	if lesson_only:
		slot_name = "exercise"
		slot.lesson_only = true
	if not archive.write_slot(slot_name,slot):
		message = "Save failed. Check available space."
		return false
	if s.practice:
		drill = slot
	elif not lesson_only:
		saved = slot
	message = ""
	return true

func resume(slot):
	game.s = slot.state.duplicate(true)
	lesson_only = slot.get("lesson_only",false)
	book = slot.book
	if book=="intro":
		exercise.begin()
		if slot.has("lesson"):
			exercise.s = slot.lesson.duplicate(true)
	stepping = slot.advance
	leaf_tick = slot.leaf
	autofire = slot.auto
	slow_clock = slot.slow
	fold = slot.fold
	waiting = slot.waiting.duplicate()
	last_serial = s.serial
	menu = ""
	backstack.clear()

func cue(kind,id=""):
	if audio:
		audio.cue(kind,id)
		music.accent(kind)

func apply_options():
	if audio:
		audio.levels(prefs.effects*0.01,prefs.ambience*0.01)
	if DisplayServer.get_name()!="headless":
		var mode = DisplayServer.WINDOW_MODE_FULLSCREEN if prefs.full else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode()!=mode:
			DisplayServer.window_set_mode(mode)

func rows() -> Array:
	match menu:
		"cover":
			return ["Continue","New journey","Practice","Settings","Quit"] if saved else ["Begin journey","Practice","Settings","Quit"]
		"new": return ["Fresh journal","No memory challenge","Back"]
		"confirm": return ["Keep my journey","Replace journal"]
		"practice":
			var choices = ["Field lesson","First volley","Delayed pin","Vesper  ·  Quills","Vesper  ·  Storm","Back"]
			if drill and drill.state.phase=="duel":
				choices.push_front("Resume practice")
			return choices
		"pause":
			var tasks = ["Resume","Field guide","Settings"]
			if s.phase=="duel":
				tasks.append("Restart practice" if s.practice else "Retry at camp")
			if not s.practice and not lesson_only:
				if s.phase in ["route","camp","duel","lost","won","torn"]:
					tasks.append("Replan route")
				tasks.append("New journey")
			tasks.append_array(["Save and return","Save and quit"])
			return tasks
		"settings": return ["Controls"]+OPTIONS.keys()+["Back"]
		"controls": return keys.NAMES.keys()+["Restore defaults","Back"]
		"guide": return ["Back"]
	return []

func open_menu(name):
	mouse_held = ""
	backstack.append([menu,cursor])
	menu = name
	cursor = 0
	cue("turn")

func close_menu():
	if menu=="settings" or menu=="controls":
		if not archive.write_slot("options",prefs):
			message = "Could not save preferences."
	if backstack.is_empty():
		menu = ""
	else:
		var parent = backstack.pop_back()
		menu = parent[0]
		cursor = parent[1]
	cue("cancel")

func adjust(name, direction):
	if name in ["effects","ambience","music"]:
		prefs[name] = posmod(prefs[name]+10*direction,110)
	else:
		prefs[name] = not prefs[name]
	if name=="toggle":
		autofire = false
	apply_options()

func start_journey(challenge,rehearsal=false):
	lesson_only = rehearsal
	game.reset(challenge)
	book = "intro"
	exercise.begin()
	menu = ""
	backstack.clear()
	leaf_tick = 0
	fold = 0
	stepping = false
	autofire = false
	preview = -1
	last_serial = 0
	slow_clock = 0
	waiting.clear()
	persist()

func choose_menu(task):
	cue("confirm")
	if menu=="controls" and task in keys.NAMES:
		mark = task
		return
	if task in OPTIONS:
		adjust(task,1)
		return
	match task:
		"Begin journey": start_journey(false)
		"Continue": resume(saved)
		"New journey": open_menu("new")
		"Fresh journal","No memory challenge":
			ask = task
			if saved or book != "cover":
				open_menu("confirm")
				cursor = 0
			else:
				start_journey(task=="No memory challenge")
		"Replace journal": start_journey(ask=="No memory challenge")
		"Keep my journey","Back","Resume": close_menu()
		"Practice": open_menu("practice")
		"Field lesson":
			var page = archive.read_slot("exercise")
			if page.get("lesson_only",false):
				resume(page)
			else:
				start_journey(false,true)
		"Resume practice": resume(drill)
		"First volley","Delayed pin","Vesper  ·  Quills","Vesper  ·  Storm","Restart practice":
			var phase = {"First volley":1,"Delayed pin":2,"Vesper  ·  Quills":3,
				"Vesper  ·  Storm":4,"Restart practice":s.practice}[task]
			game.reset()
			s.longer = prefs.tells
			game.practice(phase)
			book = "game"
			menu = ""
			backstack.clear()
			reset_input()
		"Settings": open_menu("settings")
		"Controls": open_menu("controls")
		"Restore defaults":
			prefs.map = {}
			keys.apply({})
		"Field guide": open_menu("guide")
		"Retry at camp","Replan route":
			if task=="Retry at camp":
				game.retry()
			else:
				game.plan()
			close_menu()
			reset_input()
			persist()
		"Save and return":
			if persist():
				cover()
		"Save and quit","Quit":
			if persist():
				shutdown()

func reset_input():
	waiting.clear()
	autofire = false
	last_serial = s.serial
	preview = -1
	leaf_tick = 0

func _input(event):
	if event is InputEventKey or event is InputEventJoypadButton:
		keys.pad = event is InputEventJoypadButton
		if mark!="" and event.is_pressed() and not event.is_echo():
			if keys.bind(prefs.map,mark,event):
				mark = ""
				ignore_input = 2
				cue("confirm")
			return
	if event is InputEventJoypadMotion and abs(event.axis_value)>.5:
		keys.pad = true
	if event is InputEventMouseButton and not event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		mouse_held = ""
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		var hit = ""
		for item in clicks:
			if item[0].has_point(get_local_mouse_position()):
				hit = item[1]
		if hit is int and hit<rows().size() and mark=="":
			cursor = hit
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
			mouse_action = "use" if hit is int else hit
			if book=="intro" and menu=="" and (mouse_action in ["left","right"] or (mouse_action=="act" and not prefs.toggle)):
				mouse_held = mouse_action
			keys.pad = false

func _physics_process(_delta):
	var edge = {}
	for action in ACTIONS:
		if Input.is_action_just_pressed(action):
			edge[action] = true
	if mouse_held!="" and menu=="" and book=="intro":
		edge[mouse_held] = true
	if mouse_action!="":
		if mouse_action.begins_with("pick") and book=="intro":
			exercise.s.selected = int(mouse_action.right(1))
			cue("turn")
		elif mouse_action.begins_with("learn"):
			preview = int(mouse_action.right(1))
			game.choose(s.selected,["base","guard","explore"][preview])
			cue("turn")
		elif mouse_action.begins_with("select"):
			s.selected = int(mouse_action.right(1))
			preview = -1
			leaf_tick = 0
			cue("turn")
		elif mouse_action.begins_with("place") and s.phase=="plan":
			game.place(s.selected,int(mouse_action.right(1)))
			cue("turn")
		else:
			edge[mouse_action] = true
		mouse_action = ""
	var cast = exercise.s if book=="intro" else s
	var was_duel = cast.phase in ["duel","lesson"]
	var feet = Vector2(cast.x,cast.y)
	var tick = cast.t
	if ignore_input>0:
		ignore_input -= 1
	elif not mark:
		process_keys(edge)
	motion.record(was_duel,tick,feet,exercise.s if book=="intro" else s)

func _process(_delta):
	if not is_physics_processing() or not ui:
		return
	if menu not in ["","cover"] or timeline:
		motion.time_back = 0
	else:
		motion.phase(Engine.get_physics_interpolation_fraction(),
			prefs.slow and (book=="intro" or s.phase in ["route","duel"]),slow_clock)
	ui.refresh()

func control_actor(edge:Dictionary):
	if prefs.toggle and edge.has("act") and (book!="intro" or exercise.s.lesson==exercise.THROW):
		autofire = not autofire
	for action in ["left","right","act"]:
		edge[action] = Input.is_action_pressed(action) or edge.get(action,false)
	if prefs.toggle:
		edge.act = autofire

func process_keys(edge:Dictionary):
	if edge.has("debug_view"):
		timeline = not timeline
	if edge.has("pause"):
		if menu=="":
			open_menu("pause")
		elif menu!="cover":
			close_menu()
		return
	var dx = int(edge.has("right")) - int(edge.has("left"))
	var dy = int(edge.has("down")) - int(edge.has("up"))
	var cycle = int(edge.has("next")) - int(edge.has("prev"))
	if menu!="":
		if book=="cover":
			elapsed += 1
		var items = rows()
		if dy or cycle:
			cursor = posmod(cursor+dy+cycle,items.size())
			cue("turn")
		if dx and menu=="settings" and items[cursor] in OPTIONS:
			adjust(items[cursor],dx)
			cue("turn")
		if edge.has("use") or edge.has("jump"):
			choose_menu(items[cursor])
		elif edge.has("dash") and menu!="cover":
			close_menu()
		return
	if prefs.slow and (book=="intro" or s.phase in ["route","duel"]):
		slow_clock = (slow_clock+1)%4
		if slow_clock==0:
			waiting.merge(edge,true)
			return
	if waiting:
		edge.merge(waiting)
		waiting.clear()
	elapsed += 1
	leaf_tick += 1
	if fold>0:
		fold -= 1
	if book=="intro":
		var old_serial = exercise.s.serial
		control_actor(edge)
		if exercise.play(edge):
			mouse_held = ""
			if lesson_only:
				# Reset only the rehearsal. Keep both the journal and combat drill.
				start_journey(false,true)
				cover()
				open_menu("practice")
				return
			book = "game"
			fold = 23
			reset_input()
			slow_clock = 0
			cue("page")
			persist()
		elif audio:
			for event in exercise.s.events.slice(-8):
				if event.serial>old_serial:
					cue(event.kind,event.id)
		return
	var was = s.phase
	if s.phase in ["camp","plan"] and (cycle or dy):
		s.selected = posmod(s.selected + cycle + dy, 3)
		preview = -1
		leaf_tick = 0
		cue("turn")
	match s.phase:
		"plan":
			if dx:
				game.place(s.selected, posmod(s.stops[s.selected]+dx,6))
				cue("turn")
			if edge.has("use") or edge.has("act") or edge.has("jump"):
				stepping = edge.has("jump")
				game.start_route()
				if edge.has("act"):
					game.finish_route()
		"route":
			if edge.has("jump"):
				stepping = true
				game.step_route()
			elif edge.has("act"):
				game.finish_route()
			elif edge.has("use"):
				stepping = not stepping
			elif not stepping:
				game.tick()
		"torn":
			if edge.has("use"):
				game.plan()
		"camp":
			if dx:
				var choices = ["base","guard","explore"]
				var at = choices.find(s.choice[s.ids[s.selected]]) if preview<0 else preview
				preview = posmod(at+dx,3)
				game.choose(s.selected,choices[preview])
				cue("turn")
			if edge.has("act"):
				leaf_tick = 0
				preview = -1
			if edge.has("use"):
				s.longer = prefs.tells
				game.start_duel()
		"duel":
			control_actor(edge)
			game.tick(edge)
			var timing = game.score()
			if timing.beat==timing.start:
				cue("open")
			if timing.beat in [0,timing.crouch,timing.warn] or (not s.boss and timing.delayed and timing.beat==timing.pins[2]-42):
				cue("warn")
		"won","lost":
			if edge.has("use"):
				if s.practice:
					choose_menu("Restart practice")
				elif s.phase=="won" and not s.boss:
					game.advance_boss()
				else:
					game.retry()
			elif edge.has("act"):
				if s.practice:
					cover()
				else:
					if s.phase=="won": s.boss = 0
					game.plan()
	if s.serial!=last_serial and audio:
		for event in s.events.slice(-5):
			if event.serial>last_serial:
				cue(event.kind,event.id)
		last_serial = s.serial
	if s.phase != was:
		reset_input()
		cue("confirm")
		if s.phase == "duel":
			cue("warn")
		else:
			persist()

func shutdown():
	if exiting:
		return
	exiting = true
	set_physics_process(false)
	set_process_input(false)
	if audio:
		for player in audio.get_children()+music.get_children():
			player.stop()
			player.stream = null
		audio.queue_free()
		music.queue_free()
		music = null
		audio = null
		# Retire queued players before timing the audio server's final mix.
		# A long final render can otherwise consume the timer in this frame.
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().create_timer(0.18,true,false,true).timeout
	get_tree().quit()
