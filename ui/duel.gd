extends "res://ui/journal.gd"

const CUE = Color("fd765c")
const SPARK = Color("fff7bb")
const EYE = Vector2(1060,464)
const Owl = preload("res://art/cast/vesper.gd")
var owl = Owl.new()
var timing:Dictionary
var age = {}
var last_borrow = ""
var feet:Vector2

func battlefield():
	timing = h.game.score()
	feet = h.motion.position(Vector2(s.x,s.y))*2
	age.clear()
	for e in s.events.slice(-32):
		age[e.kind] = maxf(0.0,world_time-e.tick)
		if e.kind=="borrow": last_borrow = e.id
	draw_texture_rect(ROOKERY if s.boss else ARENA,SCREEN,false)
	if opts.contrast:
		draw_rect(SCREEN,Color("00152880"))
	else:
		if not s.boss: water(606,411,52,178)
		motes()
	stage()
	if s.boss:
		bell_keeper()
	else:
		director()
	warning()
	tracks()
	illustrator()
	if s.phase=="duel":
		for shot in s.shots: projectile(shot)
		effects()
		status()
	else:
		outcome()

func stage():
	for x in [340,940]:
		# One folded signature at each ledge. Keep its top edge at y=528.
		var base = [Vector2(x-100,528),Vector2(x+100,528),
			Vector2(x+72,553),Vector2(x+8,553),Vector2(x,559),
			Vector2(x-8,553),Vector2(x-72,553)]
		cut(base,Color("b78153"))
		for d in [-1,1]:
			cut([Vector2(x+d*98,528),Vector2(x+d*68,550),Vector2(x,542),
				Vector2(x,528)],Color("e3c585"))
			cut([Vector2(x+d*98,528),Vector2(x+d*68,550),
				Vector2(x+d*51,528)],Color("f9e4ad"))
			line(x+d*70,549,x+d*47,530,Color("aa764a"),1.4)
			for dy in [0,4]:
				line(x+d*57,535+dy,x+d*9,535+dy,Color("a47850"))
			line(x+d*23,558,x+d*63,558,Color(INK,.42),2)
		path(base,NIGHT,2.5)
		lozenge(x,543,14,13,INK)
		lozenge(x,543,9,8,GOLD)
		lozenge(x,543,5,5,Color("ad5842"))
		line(x-100,532,x+100,532,NIGHT,3)
		line(x-100,527,x+100,527,IVORY,5)
	draw_rect(Rect2(0,620,1280,100),NIGHT)
	draw_rect(Rect2(0,622,1280,9),Color("ad805a"))
	line(0,621,1280,621,IVORY,4)
	line(0,626,1280,626,GOLD,2)
	line(0,632,1280,632,Color("845338"),2)
	for i in 16:
		var x = 40+i*80
		line(x-24,629,x+7,629,Color("ead09e"))
		for d in [-1,1]:
			line(x+16+d*6,624,x+16-d*6,632,NIGHT,3)
			line(x+17+d*6,624,x+17-d*6,632,Color("77b4a7"),1.6)
	for d in [1,-1]:
		var pos = Vector2(10 if d>0 else 1270,622)
		for i in 7:
			leaf(pos,pos+Vector2(d*(10+sin(i)*41),-44-11*i),5,Color("134752"))
		sprout(pos,pos+Vector2(d*18,-130),Color("92a970"))

func bell_keeper():
	var extra = 30 if s.longer else 0
	var sample = Owl.phase(timing.beat,extra)
	var smooth = Owl.phase(timing.beat-h.motion.time_back,extra)
	var pose = sample[0]
	var progress = smooth[1] if smooth[0]==pose else sample[1]
	if s.phase=="won":
		pose = "defeat"
		progress = page_time/144.0
	elif s.phase=="lost":
		pose = "idle"
	elif timing.open:
		draw_circle(Vector2(1100,505),111,Color(MINT,.12),true,-1,true)
		ring(1100,505,112,Color(MINT,.75),2)
		if age.get("damage",100)<12:
			pose = "hurt"
			progress = age.damage/12.0
	owl.draw(self,Vector2(1100,620),340,world_time/60.0,pose,clampf(progress,0,1))

func director():
	var tick = timing.beat
	var b = maxf(0.0,tick-h.motion.time_back)
	var pins = timing.pins
	var pose = "idle"
	var p = 0.0
	if s.phase=="won":
		pose = "defeat"
		p = page_time/144.0
	elif s.phase=="duel":
		if tick<pins[0]:
			pose = "breath"
			p = float(b)/pins[0]
		elif timing.aim:
			pose = "delay"
			p = (b-pins[2]+42.0)/42
		elif tick<pins[2]+(24 if timing.delayed else 23) and tick<timing.crouch:
			pose = "delayed_fire" if tick>=pins[2] and timing.delayed else "fire"
			var shot = pins[2] if tick>=pins[2] else (pins[1] if tick>=pins[1] else pins[0])
			p = (b-shot)/(23.0 if shot==pins[2] else 27.0)
		elif tick<timing.crouch and not timing.delayed:
			pose = "recover"
			p = (b-pins[2]-23.0)/(timing.crouch-pins[2]-23.0)
		elif tick>=timing.crouch and tick<timing.crease:
			pose = "crease"
			p = (b-timing.crouch)/float(timing.crease-timing.crouch)
		elif tick>=timing.crease and tick<timing.start:
			pose = "slam"
			p = (b-timing.crease)/54.0
		elif timing.open:
			pose = "open"
			p = (b-timing.start)/180.0
			if age.get("damage",100)<12:
				pose = "hurt"
				p = age.damage/12.0
		elif tick>=timing.end:
			pose = "close"
			p = (b-timing.end)/60.0
	if timing.open and s.phase=="duel":
		draw_circle(Vector2(1100,495),101,Color(GOLD,.12),true,-1,true)
		ring(1100,495,103,Color(IVORY,.64),2)
	actors.orra(self,Vector2(1100,620),320,world_time/60.0,pose,clampf(p,0,1))

func illustrator():
	var pose = "idle"
	var stride = -1.0
	var progress = -1.0
	var t = world_time/60.0
	if s.phase=="lost":
		pose = "defeat"
		progress = minf(1,page_time/43.0)
	elif s.phase=="won":
		pose = "relief"
		progress = minf(1,page_time/65.0)
	elif s.dash:
		pose = "dash"
		progress = maxf(0.0,1-(s.dash+h.motion.time_back)/9.0)
		if not opts.quiet:
			for i in 5:
				var y = feet.y-15-i*13
				line(feet.x,y,feet.x-s.facing*(95-i*10),y-4,Color(MINT,.68),2)
	elif age.get("hit",100)<14:
		pose = "hurt"
		progress = age.hit/14.0
	elif not s.grounded:
		pose = "rise" if s.vy<0 else "fall"
		progress = clampf(1+s.vy/370.0 if s.vy<0 else s.vy/270.0,0,1)
	elif age.get("land",100)<9 and not s.vx:
		pose = "land"
		progress = age.land/9.0
	elif s.vx:
		pose = "run"
	var locomotion = pose
	var leg_progress = progress
	if s.act_cd>0 and s.phase=="duel" and pose not in ["dash","hurt"]:
		pose = "act"
		progress = maxf(0.0,1-(s.act_cd+h.motion.time_back)/24.0)
		if s.grounded and s.vx:
			stride = t
	if s.grounded:
		line(feet.x-24,feet.y,feet.x+24,feet.y,NIGHT,4)
	actors.lio(self,feet,124,t,pose,s.facing,0,progress,stride,locomotion,leg_progress)
	if s.phase!="duel":
		return
	var pivot = feet-Vector2(0,32)
	if s.invuln:
		draw_arc(pivot,48,-PI/2,-PI/2+TAU*s.invuln/72,36,IVORY,2,true)
	if s.barrier:
		var shield = Vector2(s.bx,s.by-16)*2
		draw_circle(shield,52,Color(FERN,.19))
		ring(shield.x,shield.y,52,FERN,4)
		for d in [-1,1]: sprout(shield-Vector2(0,50),shield+Vector2(d*44,12),IVORY)
	if s.shield:
		for i in s.blocks:
			var outline = PackedVector2Array()
			for j in 9: outline.append(pivot+Vector2.from_angle(PI*j/4)*(62+10*i))
			path(outline,MINT,4)
	if s.net:
		for i in range(13):
			var d = Vector2.from_angle(i*PI/6+world_time*.009)
			draw_line(pivot+d*144,pivot+d*176,Color(MINT,.8),1.6,true)
			draw_circle(pivot+d*176,4.5,IVORY)
		for j in 2:
			ring(pivot.x,pivot.y,176-32*j,Color(MINT,.75),3-j)
	if s.launch or s.net or s.shield:
		var i = 1 if s.net else (2 if s.shield else 0)
		var id = s.ids[i]
		var place = feet+Vector2(-70*s.facing,-64 if i==1 else 0)
		place.x = clampf(place.x,38,1242)
		beasts.draw(self,id,place,80,t,"act",s.facing)
	if s.double_jump:
		center(feet.x,feet.y-139,key("jump")+"  Leap",19,IVORY,BOLD,136)

func projectile(shot):
	var point = (Vector2(shot.x,shot.y)-Vector2(shot.vx,shot.vy)*h.motion.time_back/60.0)*2
	var dir = Vector2(shot.vx,shot.vy).normalized()
	match shot.kind:
		"chime":
			var x = point.x
			cut([Vector2(x-17,620),Vector2(x,579),Vector2(x+42,620)],Color("a14242"))
			for i in 3:
				draw_arc(Vector2(x+17+i*14,620),39-i*5,PI*1.07,PI*1.57,17,
					SPARK if i==0 else CUE,4,true)
			glint(x,599,10,IVORY)
		"feather","quill":
			var stem = point-dir*39
			draw_line(point+dir*7,stem,NIGHT,11,true)
			leaf(point+dir*5,stem,9,CUE)
			for i in 3:
				var p = stem+dir*(7+i*8)
				for side in [-1,1]:
					draw_line(p,p-dir*8+dir.orthogonal()*7*side,GOLD,2,true)
			draw_line(point+dir*7,stem-dir*6,IVORY,3,true)
			draw_circle(point,4,SPARK,true,-1,true)
		"crease":
			var x = point.x
			var fold = [Vector2(x-18,620),Vector2(x+2,578),Vector2(x+53,620)]
			cut(fold,RED)
			cut([fold[0],fold[1],Vector2(x+12,620)],IVORY)
			path(fold,SPARK,3)
			lozenge(x+22,604,6,11,GOLD)
			line(x+22,620,x+79,620,CUE,4)
		"mark":
			draw_line(point-dir*25,point,Color(IVORY,.7),3,true)
			if not opts.quiet:
				for j in 3:
					var tail = point-dir*(21+7*j)
					tail.y += sin(world_time*.31+j*1.64)*3
					draw_circle(tail,2.3-.5*j,Color(IVORY,.63-j*.15),true,-1,true)
			draw_circle(point,7,IVORY,true,-1,true)
			draw_circle(point,4.8,NIGHT,true,-1,true)
		_:
			var c = MINT if shot.kind=="return" else CUE
			var head = point-dir*16
			draw_line(point-dir*47,head,Color(c,.55),3,true)
			draw_line(point+dir*8,head,NIGHT,7,true)
			draw_line(point+dir*8,head,IVORY,3,true)
			draw_circle(head,10,NIGHT,true,-1,true)
			draw_circle(head,8,c,true,-1,true)
			draw_circle(head-Vector2(2,2),3.2,Color.WHITE,true,-1,true)
			if shot.kind=="delayed": ring(head.x,head.y,14,GOLD,2)

func warning():
	if s.phase!="duel":
		return
	var t = timing.beat
	if timing.rain:
		var progress = (t-timing.warn)/float(timing.drop-timing.warn)
		for lane in timing.lanes:
			var x = lane*2
			var base = Color(CUE,.19 if not opts.contrast else .32)
			draw_rect(Rect2(x-22,181,44,439),base)
			for side in [-1,1]:
				draw_dashed_line(Vector2(x+22*side,187),Vector2(x+22*side,616),
					CORAL,2.5,11,true,true)
			# A shrinking stroke and a descending chevron count down the release.
			var y = 207 if opts.quiet else 199+progress*111
			path([Vector2(x-14,y-13),Vector2(x,y+3),Vector2(x+14,y-13)],NIGHT,9)
			path([Vector2(x-14,y-13),Vector2(x,y+3),Vector2(x+14,y-13)],SPARK,4)
			line(x-22,615,x+22,615,RED,8)
			line(x-21,615,x-21+42*progress,615,IVORY,4)
	if s.boss and t<timing.pins[2]:
		for i in 3:
			if t>=timing.pins[i]: continue
			var point = timing.targets[i]*2
			draw_dashed_line(Vector2(1050,404),point,Color(CORAL,.8),2.4,12,true,true)
			ring(point.x,point.y,17,NIGHT,6)
			ring(point.x,point.y,17,CUE,3)
			glint(point.x,point.y,8,SPARK)
	elif t<timing.pins[2]:
		var q = timing.target*2
		if timing.aim:
			draw_line(EYE,q,Color(NIGHT,.85),7,true)
			draw_dashed_line(EYE,q,SPARK,3,14,true,true)
		elif t<timing.pins[0]:
			draw_dashed_line(EYE,q,Color(CORAL,.82),2,9,true,true)
		ring(q.x,q.y,23,NIGHT,5)
		ring(q.x,q.y,23,CUE,3)
		for i in 4:
			var d = Vector2.from_angle(i*PI/2)
			draw_line(q+d*14,q+d*31,SPARK,2,true)
	elif t>=timing.crouch and t<timing.crease:
		for i in 14:
			var x = 50+i*76
			path([Vector2(x+11,598),Vector2(x,606),Vector2(x+11,614)],CORAL,3)
		line(40,617,1072,617,RED,4)

func tracks():
	var free = s.pinned>=0 and not s.borrowed
	for track_x in h.game.tracks():
		var x = 2*track_x
		var escaped = free and x==s.print_x*2
		var id = s.ids[s.pinned if escaped else s.selected]
		var c = SPARK if escaped else (Color("64928e") if free else MINT)
		var p = Vector2(x,492)
		var size = (34 if not escaped else 48)+sin(clock*3)*1.5
		draw_circle(p,39,Color(c,.14))
		draw_circle(p,29,Color(NIGHT,.85))
		ring(x,492,31,c,2)
		if free and not escaped:
			ink(x,496,26,c)
		else:
			print_track(id,p,size,c)
		for d in [-1,1]:
			glint(x+d*41,492,5,c)
			line(x+d*64,519,x+d*64,529,c,2)
		line(x-64,526,x+64,526,c,3)
		if escaped:
			var phase = 0.5+0.5*sin(clock*3.0)
			ring(x,492,42+phase*6,Color(SPARK,.86-phase*.4),2)
			for side in [-1,1]:
				sprout(p+Vector2(side*34,36),p+Vector2(side*60,-26),GOLD)
			var dest = Vector2(x,473)
			var start = Vector2(640+(s.pinned-1)*108,133)
			if not opts.quiet:
				for i in range(8):
					var dt=world_time-s.pin_at-i*6
					if dt<0 or dt>=65: continue
					var point = start.lerp(dest,(i+1)/9.0)+Vector2(13*(-1 if i%2 else 1),0)
					print_track(id,point,30,Color(SPARK,1-dt/65.0),PI-.47*sign(x-640))
			if abs(s.x-s.print_x)>32:
				slab(Rect2(x-83,403,166,42),NIGHT,GOLD)
				center(x,431,key("right" if x>feet.x else "left")+"   To the print",21,IVORY,BOLD,147)
			else:
				slab(Rect2(x-100,299,200,43),GOLD,IVORY)
				center(x,327,key("use")+"   Borrow free",21,NIGHT,BOLD,181)
	for e in s.events.slice(-10):
		if timing.rain: break
		if e.kind=="borrow" and s.t-e.tick<67:
			slab(Rect2(465,188,350,42),NIGHT,MINT)
			center(640,216,e.id.capitalize()+" answered   ·   No ink spent",21,MINT,BOLD,324)
		elif e.kind=="unpin" and s.t-e.tick<65:
			slab(Rect2(481,183,318,42),NIGHT,GOLD)
			center(640,211,e.id.capitalize()+" is back",22,IVORY,BOLD)

func effects():
	for e in s.events.slice(-17):
		var ticks = world_time-e.tick
		if ticks<0 or ticks>=24: continue
		var p = Vector2(e.x,e.y)*2
		var k = ticks/24.0
		if e.kind in ["damage","dust","catch","block","hit","heal"]:
			var c = {"damage":GOLD,"dust":PALE,"catch":MINT,"block":MINT,"hit":CUE,"heal":FERN}[e.kind]
			if e.kind in ["hit","heal"]: p.y-=62
			if not opts.quiet and not opts.steady:
				for i in range(8):
					var d = Vector2.from_angle(i*2.4+e.tick)
					draw_line(p+d*(5+27*k),p+d*(11+34*k),Color(c,1-k),3,true)
			if e.kind in ["damage","heal"]:
				center(p.x,p.y-35-30*k,"+1" if e.kind=="heal" else "−1",26,IVORY,BOLD)
		if e.kind in ["borrow","use"] and not opts.quiet:
			var pattern = {"sedge":[0,5,13],"purl":[0,4,8,12],"knell":[0,10]}[e.id]
			for tap in pattern:
				var d = ticks-tap
				if d>=0 and d<10:
					draw_arc(p-Vector2(0,34),22+d*4,PI,PI*2,22,Color(SPARK,1-d*.1),2,true)

func heart(x,y,live):
	var col = Color("ff806a") if live else Color("294357")
	var shadow = Color("b04248") if live else Color("1c3145")
	for d in [-1,1]:
		draw_circle(Vector2(x+d*8,y-6),10.7,shadow,true,-1,true)
	for d in [-1,1]:
		draw_circle(Vector2(x+d*8,y-7),10,col,true,-1,true)
	cut([Vector2(x-17,y-1),Vector2(x+17,y-1),Vector2(x,y+19)],shadow)
	cut([Vector2(x-17,y-3),Vector2(x+17,y-3),Vector2(x,y+15)],col)
	if live:
		line(x-13,y-7,x-8,y-12,IVORY,2.6)
		line(x+13,y,x+4,y+10,Color("d55550"),2)

func plates():
	var x = 903
	var count = 18 if s.boss else 15
	var split = 9 if s.boss else 7
	var width = 330.0/count
	slab(Rect2(x-5,76,338,23),NIGHT,Color("c8a470"),5)
	for i in count:
		var filled = i<s.hp
		var shade = Color("bb5050") if filled else Color("243f4c")
		var u = x+i*width
		draw_rect(Rect2(u,80,width-2,15),shade)
		cut([Vector2(u,80),Vector2(u+width-2,80),Vector2(u+width-7,91),Vector2(u,94)],
			CUE if filled else Color("314e5c"))
		if filled: line(u+1,81,u+width-5,81,Color("ffb690"),1.4)
	lozenge(x+split*width-1,87,7,13,NIGHT)
	lozenge(x+split*width-1,87,4,8,GOLD if s.hp>split else MINT)

func combat_hint():
	var t = timing.beat
	var text = "Bell closed" if s.boss else "Plate closed"
	var col = PALE
	var wave = false
	var falling = false
	for shot in s.shots:
		if shot.kind in ["chime","crease"] and shot.x>s.x-14 and shot.x-s.x<158:
			wave = true
		if shot.kind in ["feather","drop"]:
			falling = true
	if timing.open:
		text = "Bell open" if s.boss else "Plate open"
		col = MINT
		var right = s.x<550
		if right != (s.facing>0):
			text += "   ·   "+key("right" if right else "left")+"  Turn"
		else:
			text += "   ·   "+key("act")+"  Fire"
		var portion = (timing.end-t)/float(timing.end-timing.start)
		line(900,144,1232,144,Color("223e4e"),4)
		line(900,144,900+332*portion,144,MINT,4)
	elif timing.aim or t<timing.pins[2]+15:
		text = "Quills" if s.boss else ("Held pin" if timing.aim else "Pins")
		text += "   ·   Leave the target"
		col = CORAL
	if timing.rain or falling:
		text = "Move out of the stripes" if timing.rain else "Dodge falling feathers" if s.boss else "Dodge falling pins"
		if timing.open: text += "   ·   "+key("act")+"  Fire"
		col = CORAL
	var perched = s.grounded and s.y<300
	if perched and not timing.open and not (falling or timing.rain) and (wave or t>=timing.crouch and t<timing.crease):
		text = "Above the wave   ·   Safe"
		col = MINT
	elif not perched and (wave or (t>=timing.crouch and t<timing.crease)):
		text = ("Bell wave" if s.boss else "Floor crease")+"   ·   "+key("jump")+"  Jump"
		col = CORAL
	txt(1234,134,text,23,col,BOLD,354,2)
	# Teach in the lane the player is watching. Withdraw the reminder once
	# the player demonstrates the response. Never cover the actor or a target.
	var hint = ""
	if s.x>550 and timing.open and s.facing>0:
		hint = key("left")+"   Face left to fire"
	elif s.t<timing.pins[0] and absf(s.x-timing.target.x)<23:
		hint = key("left")+" / "+key("right")+"   Leave the red target"
	elif timing.open and s.hits==0:
		hint = (key("right")+"   Face right" if s.facing<0 else
			("Tap " if opts.toggle else "Hold ")+key("act")+"   Hit the glowing "+("bell" if s.boss else "plate"))
	elif not timing.open and age.get("dust",200)<25 and s.hits==0 and t>=timing.pins[2] and t<timing.crouch:
		hint = "Wait for the "+("bell" if s.boss else "plate")+" to glow green"
	elif wave and s.grounded and s.y>300:
		hint = key("jump")+"   Jump the "+("wave" if s.boss else "fold")
	if hint and not timing.rain and age.get("borrow",200)>67 and age.get("unpin",200)>65:
		slab(Rect2(453,189,374,42),NIGHT,col)
		center(640,217,hint,22,IVORY,BOLD,346)

func status():
	draw_rect(Rect2(0,640,1280,80),NIGHT)
	txt(42,55,"Lio",41,IVORY,serif)
	for i in 4: heart(130+43*i,42,s.hearts>i)
	for i in 5: ink(53+i*38,99,32,MINT if i<s.ink else Color("32556a"))
	txt(248,104,"Ink",22,MINT,BOLD)
	if s.practice:
		txt(42,151,"Practice   ·   Phase %d"%(1+(s.practice-1)%2),20,GOLD,BOLD)
	elif s.challenge:
		txt(42,151,"No memory",20,GOLD,BOLD)
	else:
		var line_y = 149
		for event in s.events.slice(-18):
			if event.kind=="imprint" and s.t-event.tick<105:
				var what = event.id.capitalize()+"   +1 "+event.track.capitalize()
				txt(42,line_y,what,21,MINT,BOLD,304)
				line_y += 28
	txt(1234,55,"Vesper" if s.boss else "Director Orra",41,IVORY,serif,350,2)
	plates()
	combat_hint()
	for i in 3:
		pip(306+i*18,94,i<s.hits%3,MINT)
	if age.get("damage",100)<49 and s.hits>0 and s.hits%3==0:
		txt(300,127,"+1 ink" if s.ink<5 else "Full",17,MINT,BOLD)
	if opts.captions:
		var caption = ""
		for e in s.events.slice(-10):
			if s.t-e.tick>=60: continue
			match e.kind:
				"borrow","use": caption = {"purl":"Silk whispers","knell":"Shell clicks","sedge":"Heels drum"}[e.id]
				"hit": caption = e.id+" hit"
				"dust": caption = "Charcoal scatters"
				"catch": caption = "Silk catches a pin"
				"block": caption = "Attack blocked"
				"heal": caption = "Heart restored"
				"damage": caption = "Porcelain cracks"
				"pin_card": caption = "Paper tears"
				"quill","feather": caption = "Feathers whistle"
				"chime": caption = "The bell tolls"
				"drop": caption = "Pins fall"
				"crease": caption = "Paper buckles"
				"pin","delayed": caption = "Pin whistles"
		if caption:
			txt(1234,165,caption,20,CHALK,ITALIC,310,2)
	var id = s.ids[s.selected]
	var call = ["High leap","Catch pins","Block hits"][s.selected]+"   ·   1 ink"
	if s.pinned>=0 and not s.borrowed:
		if h.game.can_borrow():
			call = "Borrow "+s.ids[s.pinned].capitalize()+"   ·   Free"
		elif s.pinned==s.selected:
			call = "Pinned   ·   Find the gold print"
	elif age.get("borrow",300)<112:
		call = "Borrowed "+last_borrow.capitalize()+"   ·   Free"
	elif s.pinned==s.selected:
		call = "Pinned   ·   "+key("next")+"  Switch"
	elif s.cd[s.selected]:
		call = id.capitalize()+"   ·   %.1f s"%(s.cd[s.selected]/60.0)
	elif s.ink==0:
		call = "No ink   ·   "+str(3-s.hits%3)+" hits to refill"
	command(25,675,"use",call,311,h.game.can_borrow())
	command(341,675,"act","Fire" if timing.open else "Charcoal",179,h.autofire or timing.open)
	command(529,675,"jump","Jump",175)
	command(712,675,"dash","Dash",171)
	if s.dash_cd:
		line(736,700,736+112*(1-s.dash_cd/48.0),700,GOLD,3)
	txt(921,682,key("prev")+" / "+key("next")+"   Cards",21,IVORY,BOLD,175)
	command(1110,675,"pause","Pause",153)

func outcome():
	var victory = s.phase=="won"
	var header = "The page tears"
	var story = "Final hit    ·    "+s.last_hit
	var hint = "Move away from the target before the pins arrive."
	if victory:
		header = "The bells take flight" if s.boss else "The press falls silent"
		story = "Vesper bows. Every bell answers with a pair of wings." if s.boss else "Orra unfastens the heron. The first tracks were their own."
		hint = "The lost migration routes run beneath the catalogue numbers." if s.boss else "A second trail climbs to the Rookery. Your companions come too."
	elif s.last_hit in ["Bell wave","Floor crease"]:
		hint = key("jump")+"   Jump as the wave nears you, or land on a ledge."
	elif s.last_hit in ["Feather rain","Falling pin"]:
		hint = "Step between the striped lanes before the markers drop."
	elif s.last_hit=="Bronze quill":
		hint = "Change height after the fan locks on, or call Purl to catch it."
	pane(Rect2(260,82,737,291))
	center(628,155,header,58,IVORY,serif,671)
	center(628,203,story,26,GOLD,ITALIC,676)
	center(628,246,hint,22,CHALK,SANS,674)
	divider(628,277,423)
	if s.practice:
		center(628,326,"Practice complete   ·   Your journal is unchanged.",21,IVORY,BOLD,658)
	else:
		var gains = []
		for e in s.events:
			if e.kind=="memory":
				gains.append(e.id.capitalize()+" +1 "+e.get("track","memory").capitalize())
		var msg = "No memory challenge" if s.challenge else "Memories kept"
		if gains:
			msg = "   ·   ".join(gains)
		center(628,326,msg,21,IVORY,BOLD,664)
	command(262,677,"use","Try again" if s.practice else (("Camp" if s.boss else "To the Rookery") if victory else "Retry at camp"),258,true)
	command(560,677,"act","Title" if s.practice else "Plan another route",298)
	command(891,677,"pause","Pause",210)
