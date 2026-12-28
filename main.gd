extends Node2D

const Game = preload("res://rules/game.gd")
const ACTIONS = ["pause","debug_view","prev","next","left","right","up","down","jump","dash","act","use"]
var game = Game.new()
var paused := false
var timeline := false
var stepping := false
var s: Dictionary:
	get: return game.s

func _physics_process(_delta):
	var edge = {}
	for action in ACTIONS:
		if Input.is_action_just_pressed(action):
			edge[action] = true
	process_keys(edge)
	queue_redraw()

func process_keys(edge: Dictionary):
	if edge.has("debug_view"):
		timeline = not timeline
	if edge.has("pause"):
		paused = not paused
		return
	if paused:
		return
	var dx := int(edge.has("right")) - int(edge.has("left"))
	var dy := int(edge.has("down")) - int(edge.has("up"))
	var cycle := int(edge.has("next")) - int(edge.has("prev"))
	if s.phase in ["camp","plan"]:
		s.selected = posmod(s.selected + cycle + dy, 3)
	match s.phase:
		"plan":
			if dx:
				game.place(s.selected, posmod(s.stops[s.selected] + dx, 6))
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
				var at = choices.find(s.choice[s.ids[s.selected]])
				for i in range(1,4):
					if game.choose(s.selected,choices[posmod(at+i*dx,3)]):
						break
			if edge.has("use"):
				game.start_duel()
		"duel":
			for action in ["left","right","act"]:
				edge[action] = Input.is_action_pressed(action) or edge.has(action)
			game.tick(edge)
		"won","lost":
			if edge.has("use"):
				game.retry()
			elif edge.has("act"):
				game.plan()

func _draw():
	var f = preload("res://assets/fonts/AlegreyaSans-Medium.ttf")
	var text = "%s    Stitch %d    Ink %d     Lio %d     Orra %d" % [s.phase,s.stitches,s.ink,s.hearts,s.hp]
	draw_string(f,Vector2(40,50),text,0,-1,23)
	for i in 3:
		var id = s.ids[i]
		text = "%s   @%d   G%d   E%d   %s" % [id,s.stops[i],s.mem[id].guard,s.mem[id].explore,s.choice[id]]
		draw_string(f,Vector2(40,90+28*i),text,0,-1,22,Color.GOLD if s.selected == i else Color.WHITE)
	if s.phase == "duel":
		draw_rect(Rect2(48,620,1184,20),Color.TAN)
		for x in [240,840]:
			draw_rect(Rect2(x,528,200,12),Color.TAN)
		draw_rect(Rect2(2*s.x-16,2*s.y-64,32,64),Color.MEDIUM_SPRING_GREEN)
		draw_rect(Rect2(1068,432,64,188),Color.ORANGE if game.score().open else Color.SLATE_GRAY)
		for p in s.shots:
			draw_circle(2*Vector2(p.x,p.y),8,Color.WHITE if p.kind=="mark" else Color.TOMATO)
		text = "J throw    E call    Q/R cycle    Space jump    Shift dash    pinned %d" % s.pinned
	else:
		text = "Q/R choose   Arrows move / learn   E go   J resolve / replan   Space step   " +str(game.preview())
	draw_string(f,Vector2(40,680),text,0,-1,22)
	if paused:
		draw_string(f,Vector2(500,300),"Paused",0,-1,72)
	if timeline:
		draw_rect(Rect2(840,10,418,256),Color("061f32ed"))
		draw_string(f,Vector2(860,42),"Tick %d   ·   Beat %d" % [s.t,game.score().beat],0,-1,22)
		var line = 0
		for item in s.events.slice(-8):
			draw_string(f,Vector2(860,70+23*line),"%d   %s   %s" % [item.tick,item.kind,item.id],0,-1,18)
			line += 1
