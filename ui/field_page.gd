extends "res://ui/pen.gd"

const Page = preload("res://rules/lesson.gd")
const SEPIA = Color("963f37")
const PAPER = Color("f2e4be")

func bookplate():
	# Saddle stitching and the dry, offset impression of a heron stamp.
	var sepia = Color("92553d")
	for side in [0,1]:
		line(161+side*4,89,161+side*4,627,Color(sepia,.24))
	for i in 7:
		var y = 126+i*76
		draw_circle(Vector2(160,y),5,sepia,true,-1,true)
		line(123,y-5,160,y+1,Color("735239"),7)
		line(123,y-7,160,y-1,Color("d39b5a"),4)
		line(124,y-8,157,y-3,IVORY,1)
	var p = Vector2(1028,188)
	draw_set_transform(p,-.19)
	ring(0,0,70,Color(sepia,.67),2)
	ring(0,0,65,Color(sepia,.48),1)
	for i in 32:
		var d = Vector2.from_angle(TAU*i/32.0)
		draw_line(d*58,d*(54 if i%4==0 else 56),Color(sepia,.52),1.5,true)
	var rust = Color("a05238")
	path([Vector2(-40,-9),Vector2(-3,-21),Vector2(9,-16),Vector2(-3,3),
		Vector2(1,15),Vector2(24,25)],rust,3)
	cut([Vector2(-39,-9),Vector2(-5,-22),Vector2(8,-16),Vector2(-11,-14)],rust)
	draw_circle(Vector2(-5,-18),2,IVORY,true,-1,true)
	for j in 3:
		var toe = Vector2(6+j*5,20+j*2)
		leaf(toe,Vector2(29+j*6,-36+j*16),4,Color(rust,.86-j*.15))
	for i in 3: line(-30+i*8,30+i*4,25-i*4,30+i*4,sepia,1.4)
	glint(-22,5,5,sepia)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func lesson_cards(state):
	# Leave room below the cards for Lio to finish jumping the fold.
	var y = 282 if state.lesson==Page.SHIELD else 312
	for i in 3:
		var x = 442+i*198
		var selected = state.selected==i
		var tile = Rect2(x-87,y-21,174,42)
		slab(tile,INK if selected else PAPER,SEPIA)
		var col = IVORY if selected else INK
		print_track(state.ids[i],Vector2(x-54,y),25,col)
		center(x+15,y+8,state.ids[i].capitalize(),23,col,BOLD)
		hit(tile,"pick"+str(i))

func shield_wave(state,feet):
	var gold = h.exercise.on_gold()
	beasts.draw(self,"knell",Vector2(1030,539),156,clock,"guard" if gold else "idle",-1)
	ink(996,351,37,INK)
	txt(1021,355,"1 ink",23,INK,BOLD)
	for shot in state.shots:
		var x = (shot.x-shot.vx*h.motion.time_back/60.0)*2
		var y = shot.y*2-75
		var head = x-sign(shot.vx)*36
		line(x,y,head,y,INK,4)
		draw_circle(Vector2(head,y),9,RED,true,-1,true)
		ring(head,y,9,INK,2)
	if not gold:
		return
	# Match the golden wedges closing on Lio in a real crushing wave.
	var left = 1.0-(state.since-Page.WINDUP)/float(Page.SIGNAL_TICKS)
	for side in [-1,1]:
		var x = feet.x+side*(32+minf(feet.x-178,130)*left)
		for j in 5:
			var v = Vector2(x,feet.y-57+22*(j-2))
			var edge = [v+Vector2(side*10,-11),v,v+Vector2(side*10,11)]
			path(edge,NIGHT,9)
			path(edge,GOLD,5)

func prologue():
	var state = h.exercise.s
	var step = state.lesson
	var on_print = h.exercise.can_borrow()
	var feet = h.motion.position(Vector2(state.x,state.y))*2-Vector2(0,75)
	draw_rect(SCREEN,Color("0519278b"))
	var rect = Rect2(123,84,1034,548)
	slab(rect.grow(8),INK,GOLD)
	slab(rect,PAPER,IVORY)
	for i in 29:
		line(142,111+i*17,1138,111+i*17,Color("92653815"))
	bookplate()
	var titles = ["The first wet print","The folded corner","Crack the brass seal","A thread of silk","The rising fold","The way is clear","Knell’s counter"]
	var notes = ["Three dry summers. Tonight a damp track crosses my page.",
		"Sedge lifts the page. A moth slips out from underneath.",
		"Three charcoal hits fill one drop of ink.",
		"A drop of ink calls a friend. Purl can catch that pin.",
		"The paper is buckling. Let the fold pass beneath your boots.",
		"Sedge and Purl found the path. Knell is waiting by the canal.",
		"Knell brings a drop of ink. Call him when the signal turns gold."]
	if step==Page.READY and state.seals:
		notes[step] = "Match every gold call to break the armor. Then fire at the core."
	txt(201,138,"L I O ’ S    F I E L D    J O U R N A L",17,SEPIA,BOLD)
	txt(197,202,titles[step],65,INK,serif,688)
	txt(201,245,notes[step],27,INK,ITALIC,729)
	for i in 5:
		var active = [0,0,1,2,3,4,4][step]
		var x = 640+i*52
		lozenge(x,132,9,11,INK)
		lozenge(x,132,6,7,SEPIA if i<=active else PAPER)
		if i<4: line(x+13,132,x+39,132,Color(INK,.54),1.5)
	# The visible crease and the floor of the lesson are the same height.
	line(197,546,1111,546,Color("b78854"),5)
	line(197,543,1111,543,INK,2)
	var action = "use"
	var instruction = ""
	match step:
		Page.WALK,Page.LEAP:
			var lifted = (1.0 if opts.quiet else smoothstep(0.0,25.0,state.since)) if step==Page.LEAP else 0.0
			var corner = 108+125*lifted
			var lip = 5+9*sin(PI*lifted)
			var fold = [Vector2(1157-corner,632),Vector2(1157,632-corner),Vector2(1157,632)]
			cut(fold,INK)
			line(fold[0].x,632,1157,fold[1].y,Color("60472e"),lip)
			cut([fold[0]-Vector2(lip,0),fold[1]-Vector2(0,lip),Vector2(1171-corner,644-corner)],Color("edd092"))
			beasts.draw(self,"purl",Vector2(1116-66*lifted,618-216*lifted),69+72*lifted,clock,"act",-1)
			beasts.draw(self,"sedge",Vector2(974-42*lifted,541-16*lifted),178,clock,"act",-1)
			for i in 6:
				var p = Vector2(315+i*53,531+(i%2)*16)
				var alpha = 1.0 if opts.quiet else clampf(page_time*.09-i*.48,0,1)
				print_track("sedge",p,26,Color(INK,alpha*.58),1.5)
			draw_circle(Vector2(640,523),38,NIGHT,true,-1,true)
			ring(640,523,41+sin(clock*4)*2,SEPIA,3)
			print_track("sedge",Vector2(640,523),42,GOLD)
			if step==Page.LEAP:
				action = ""
				instruction = "A golden print lets you borrow a gift for free."
			elif on_print:
				instruction = "Borrow Sedge’s leap for free"
			else:
				action = "right" if state.x<Page.PRINT_X else "left"
				instruction = "Walk to the golden footprint"
				var d = signf(640-feet.x)
				for i in 2:
					var x = 640-d*(65+i*17+3*sin(clock*4))
					path([Vector2(x-8*d,477),Vector2(x,486),Vector2(x-8*d,495)],SEPIA,3)
		Page.THROW:
			var at = Vector2(Page.POST*2,497)
			draw_circle(at,47,INK,true,-1,true)
			ring(at.x,497,40,GOLD,3)
			ring(at.x,497,32,MINT,3)
			glint(at.x,497,22,IVORY)
			for i in 3:
				draw_circle(Vector2(at.x-27+27*i,424),10,INK,true,-1,true)
				if state.hits>i: lozenge(at.x-27+27*i,424,7,8,MINT)
			center(at.x,394,str(state.hits)+" / 3",24,INK,BOLD)
			for shot in state.shots:
				var x = (shot.x-shot.vx*h.motion.time_back/60.0)*2
				line(x-18*sign(shot.vx),497,x,497,Color(INK,.6),2)
				draw_circle(Vector2(x,497),6,INK,true,-1,true)
			if state.facing<0:
				action = "right"
				instruction = "Face the glowing seal"
			else:
				action = "act"
				instruction = "Toggle charcoal fire" if opts.toggle else "Hold to throw charcoal"
		Page.NET:
			var at = feet+Vector2(130,-38)
			line(at.x+24,339,at.x+24,at.y-13,Color(INK,.45),1.5)
			line(at.x-19,at.y+7,at.x+24,at.y-13,INK,5)
			draw_circle(at+Vector2(24,-13),13,RED,true,-1,true)
			beasts.draw(self,"purl",Vector2(1030,519),164,clock,"act",-1)
			ink(996,351,37,INK)
			txt(1021,355,"+1 ink",23,INK,BOLD)
			lesson_cards(state)
			if state.selected!=1:
				action = "next" if state.selected==0 else "prev"
				instruction = "Select Purl’s card"
			else:
				instruction = "Spend one ink to catch the pin"
		Page.JUMP:
			beasts.draw(self,"purl",Vector2(1030,410),128,clock,"idle",-1)
			if state.net:
				ring(feet.x,feet.y-32,state.net*2.6,Color("347678"),3)
			var x = 1026 if state.shots.is_empty() else 2*state.shots[0].x
			var fold = [Vector2(x-19,543),Vector2(x,499),Vector2(x+54,543)]
			cut(fold,RED)
			cut([fold[0],fold[1],Vector2(x+10,543)],IVORY)
			path(fold,INK,3)
			for i in 3:
				line(x+49+i*12,536-i*7,x+67+i*15,536-i*7,SEPIA,2)
			action = "jump"
			instruction = "Jump now!" if x-feet.x<127 else ("Try again when the fold is close" if state.misses else "Jump over the red fold")
		Page.SHIELD:
			lesson_cards(state)
			shield_wave(state,feet)
			if state.selected!=2:
				action = "next" if state.selected==1 else "prev"
				instruction = "Select Knell’s card"
			elif h.exercise.on_gold():
				instruction = "Shield now   ·   Knell"
			else:
				action = ""
				if state.events.slice(-5).any(func(e):return e.kind=="early" and state.t-e.tick<=Page.WINDUP):
					instruction = "Too early   ·   Wait for gold"
				elif state.misses:
					instruction = "Try again   ·   Call on gold"
				else:
					instruction = "Crushing wave   ·   Call Knell on gold"
		Page.READY:
			if state.seals:
				slab(Rect2(365,286,550,49),INK,SEPIA)
				center(640,318,"Knell cleared the shots   ·   +1 ink returned",24,MINT,BOLD,510)
				if state.shield:
					draw_circle(feet-Vector2(0,52),66,Color(MINT,.32),true,-1,true)
					ring(feet.x,feet.y-52,66,INK,3)
					ring(feet.x,feet.y-52,62,GOLD,3)
			beasts.draw(self,"knell",Vector2(928,544),142,clock,"guard" if state.shield else "idle",-1)
			beasts.draw(self,"purl",Vector2(1055,386),128,clock,"idle",-1)
			instruction = "Back to practice" if h.lesson_only else "Open the marsh map"
	var pose = "idle"
	var progress = -1.0
	if not state.grounded:
		pose = "rise" if state.vy<0 else "fall"
		progress = clampf(1+state.vy/410.0 if state.vy<0 else state.vy/290.0,0,1)
	elif state.act_cd:
		pose = "act"
		progress = 1-state.act_cd/24.0
	elif state.vx:
		pose = "run"
	actors.lio(self,feet,122,page_time/60,pose,state.facing,0,progress)
	if step==Page.SHIELD and state.selected==2:
		var gold = h.exercise.on_gold()
		var signal_box = Rect2(402,572,476,48)
		slab(signal_box,GOLD if gold else NIGHT,INK)
		draw_circle(Vector2(430,596),17,INK,true,-1,true)
		print_track("knell",Vector2(430,596),26,GOLD)
		var label = key("use")+"   "+instruction if gold else instruction
		center(655,604,label,22,NIGHT if gold else PALE,BOLD,399)
		if gold:
			var remaining = 1.0-(state.since-Page.WINDUP)/float(Page.SIGNAL_TICKS)
			line(411,616,411+458*remaining,616,RED,4)
		hit(signal_box,"use")
	elif action:
		command(402,596,action,instruction,476,true)
	else:
		center(640,602,instruction,24,SEPIA,BOLD)
	if step!=Page.READY: command(124,677,"dash","Skip lesson",222)
	command(989,677,"pause","Pause",166)
