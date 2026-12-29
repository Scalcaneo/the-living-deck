extends "res://ui/journal.gd"

const CUE = Color("fd765c")
const SPARK = Color("fff7bb")
const BOLT = preload("res://assets/marsh/bolt.svg")
const HAZARDS = ["Pins","Quills","Bouncing pearls","Magma jets","Silk curtains","Splitting glass","Reversing bolts"]
const GLASS = Color("ff92da")
var keepers = preload("res://art/cast/bestiary.gd").new()
var timing:Dictionary
var age = {}
var feet:Vector2

func guardian():
	var extra = 30 if s.longer else 0
	var t = timing.beat-h.motion.time_back
	var pose = "idle"
	var f = 0.0
	if s.phase=="won":
		pose = "defeat"
		f = page_time/144.0
	elif s.phase=="duel" and timing.open:
		pose = "open"
		f = (t-timing.start)/(timing.end-timing.start)
		draw_circle(Vector2(1100,510),92,Color(MINT,.16),true,-1,true)
		ring(1100,510,93,Color(MINT,.72),2.4)
		if age.get("damage",100)<12:
			pose = "hurt"
			f = age.damage/12.0
	elif s.phase=="duel":
		for i in Tour.PATTERNS[s.boss][int(s.delayed)].size():
			var due = Tour.BEATS[s.boss][i]+extra*(1+i)
			var lead = timing.width
			if t>=due-lead and t<due:
				pose = "charge"
				f = 1-(due-t)/lead
			elif t>=due and t<due+24:
				pose = "strike"
				f = (t-due)/24
	keepers.draw(self,s.boss,Vector2(1100,620),340,world_time/60.0,pose,clampf(f,0,1))

func danger_bead(point,dir,shot):
	# The ivory center is the contact. Colored tails indicate travel direction.
	var kind = shot.kind
	if kind in ["bolt","thunder"]:
		# The traveling spark rotates around its collision center. Batch the
		# six ink layers of each spark into a single supersampled drawing.
		draw_set_transform(point,dir.angle())
		draw_texture_rect(BOLT,Rect2(-48,-18,72,36),false)
		if kind=="bolt" and shot.age>=22 and shot.age<33:
			ring(0,0,16,GOLD,2)
			path([Vector2(20,-6),Vector2(14,0),Vector2(20,6)],IVORY,3)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		return
	var col = GLASS if kind in ["silk","spindle","glass","facet"] else CUE
	var tip = point-dir*28
	draw_line(tip,point,Color(col,.63),4,true)
	if kind in ["silk","spindle"]:
		draw_line(point-dir*38,point+dir*5,NIGHT,10,true)
		draw_line(point-dir*36,point+dir*4,col,6,true)
		draw_line(point-dir*21,point+dir*2,SPARK,2,true)
		ring(point.x-dir.x*27,point.y-dir.y*27,5,IVORY,2)
	elif kind in ["facet","glass"]:
		var length = 17 if kind=="glass" else 11
		lozenge(point.x,point.y,length+2,13,NIGHT)
		lozenge(point.x,point.y,length,11,col)
		lozenge(point.x,point.y,length*.49,7,SPARK)
		return
	elif kind in ["magma","cinder","coal"]:
		leaf(point-dir*42,point,8,RED)
		draw_line(point-dir*24,point,GOLD,5,true)
	draw_circle(point,10,NIGHT,true,-1,true)
	draw_circle(point,8,col,true,-1,true)
	draw_circle(point,4,SPARK,true,-1,true)
	if kind in ["pearl","bubble"]:
		var radius = 12 if kind=="pearl" else 15
		ring(point.x,point.y,radius,IVORY,1.8)
		draw_circle(point+Vector2(-6,-6),2.4,Color.WHITE,true,-1,true)

func launch_cues():
	# Preview the same clock and lanes the simulation will actually emit.
	var late = int(s.delayed)
	var extra = 30 if s.longer else 0
	var lead = 24+int(extra/2)
	for dt in range(1,lead+1):
		var beat = timing.beat+dt
		if beat>=timing.end-16: break
		var t = Tour.barrage_tick(s.boss,beat,extra)
		if t<0: continue
		var f = 1.0-float(dt)/lead
		if s.boss==4 and t%(67-late*9)==26:
			var loom = Tour.shuttle(t,late,int(s.t/timing.cycle))
			var x = 21 if loom.west else 1259
			var y = loom.gap*2
			line(x,218,x,y-72,CORAL,4)
			line(x,y+72,x,617,CORAL,4)
			for side in [-1,1]:
				line(x-12,y+side*69,x+12,y+side*69,MINT,4)
			var d = 1 if loom.west else -1
			for k in 3:
				var mid = x+d*(8+k*15)
				path([Vector2(mid,y-11),Vector2(mid+9*d,y),Vector2(mid,y+11)],MINT,3)
		elif s.boss==4 and t%77==46:
			for x in [316,964]:
				ring(x,210,19-10*f,GLASS,3)
				glint(x,210,10,IVORY)
		elif (s.boss==5 and t%84==40) or (s.boss==6 and late and t%101==61) or (s.boss==3 and late and t%84==27):
			var y = {3:284,5:354,6:252}[s.boss]
			draw_arc(Vector2(8,y),44-23*f,-PI/2,PI/2,16,CORAL,3,true)
			glint(18,y,13,SPARK)
		elif s.boss==3 and t%80==32:
			for j in 5:
				var x = 924-45*j
				path([Vector2(x+10,588),Vector2(x,599),Vector2(x+10,610)],CORAL,3)
		elif s.boss==2 and t%(36-late*6)==19:
			ring(1030,440,33-24*f,GOLD,2.5)

func seal_attack():
	if s.phase!="duel":
		return
	if s.boss>=2:
		launch_cues()
	if s.boss==5:
		for y in range(240,609,44):
			lozenge(640,y,4,12,Color(MINT,.7))
		line(640,227,640,619,Color(MINT,.52),2)
	if age.get("counter",99)<20 and not opts.quiet:
		var f = age.counter/20.0
		ring(feet.x,feet.y-34,58+214*f,Color(MINT,.9*(1-f)),3)
		for i in 9:
			var p = feet+Vector2(0,-34)+Vector2.from_angle(TAU*i/9)*(62+144*f)
			glint(p.x,p.y,9*(1-f),Color(IVORY,1-f))
	if not timing.ready:
		return
	var amount = 1.0-(timing.due-timing.beat)/float(timing.width)
	var pos = feet-Vector2(0,32)
	match timing.animal:
		0:
			# A rising golden tide follows the lower edge of the arena.
			var y = 619-96*amount
			draw_rect(Rect2(0,y,1280,620-y),Color(GOLD,.28))
			for i in 28:
				var x = i*48
				draw_arc(Vector2(x,y),24,PI,TAU,11,GOLD,3,true)
				path([Vector2(x-7,y-34),Vector2(x,y-42),Vector2(x+7,y-34)],SPARK,2)
		1:
			for i in 10:
				var ray = Vector2.from_angle(TAU*i/10+clock*.8)
				var p = pos+ray*(40+126*(1-amount))
				if p.y<611 and p.y>225:
					draw_line(p,p+ray*18,NIGHT,7,true)
					draw_line(p,p+ray*18,GOLD,3,true)
					lozenge(p.x,p.y,8,10,NIGHT)
					lozenge(p.x,p.y,6,8,GOLD)
					draw_circle(p,3,IVORY,true,-1,true)
		2:
			for sign_x in [-1,1]:
				var x = pos.x+sign_x*(29+174*(1-amount))
				var y = minf(554,pos.y)
				for j in 5:
					var v = Vector2(x,y+24*(j-2))
					var edge = [v+Vector2(sign_x*11,-12),v,v+Vector2(sign_x*11,12)]
					path(edge,NIGHT,9)
					path(edge,GOLD,5)
				line(x+16*sign_x,y-60,x+16*sign_x,y+60,SPARK,2)

func deck_cue():
	var animal = timing.animal
	var text = ""
	var col = PALE
	var fill = NIGHT
	var meter = 0.0
	var chain = Tour.PATTERNS[s.boss][int(s.delayed)]
	var span = (chain.size()-1)*37
	var ok = s.seals==timing.need
	var success = age.get("counter",200)<24
	if animal>=0 and (timing.ready or not success):
		var name = s.ids[animal].capitalize()
		var on_track = h.game.can_borrow() and s.pinned==animal
		var cost = 2 if s.pinned==animal and not s.borrowed else 1
		var turn = posmod(animal-s.selected,3)
		var label = Tour.IMPACT[animal]
		if timing.ready:
			col = NIGHT
			fill = GOLD
			meter = float(timing.due-timing.beat+1)/timing.width
		if on_track:
			text = key("use")+"   Borrow "+name+" now" if timing.ready else "Stay on the print   ·   "+name
		elif s.ink<cost:
			text = key("act")+"  Hit armor for ink" if cost==1 else "Find the gold print or earn 2 ink"
		elif turn:
			text = key("next" if turn==1 else "prev")+"  Select "+name
			text += "    "+key("use")+"  Call!" if timing.ready else "   ·   "+label
		elif timing.ready:
			text = key("use")+"   "+Tour.CALL[animal]+" now   ·   "+name
		else:
			text = label+"   ·   Call "+name+" on gold"
	elif success:
		text = ("Armor broken" if ok else "Countered")+"   ·   +1 ink"
		col = MINT
	elif not ok:
		text = "Seal missed   ·   Try again next wave"
		col = CORAL
	elif timing.open:
		if (s.x<550)!=(s.facing>0):
			text = key("right" if s.x<550 else "left")+"   Turn then fire with "+key("act")
		else:
			text = key("act")+"   Fire at the green core"
		col = MINT
		meter = float(timing.end-timing.beat)/(timing.end-timing.start)
	elif timing.beat>=timing.end:
		return
	else:
		text = "Armor broken   ·   Get ready to fire"
		col = MINT
	var x0 = 421-span*.5
	slab(Rect2(x0,184,438+span,49),fill,GOLD if timing.ready else col)
	for i in chain.size():
		var spot = Vector2(x0+30+i*37,208)
		var slot = (i+(int(s.t/timing.cycle) if s.boss>=5 else 0))%chain.size()
		var done = s.seals&(1<<slot)
		var id = chain[slot]
		draw_circle(spot,16,MINT if done else INK,true,-1,true)
		ring(spot.x,spot.y,16,IVORY if timing.get("slot",-1)==slot else PALE,1.5)
		if done:
			path([spot+Vector2(-8,0),spot+Vector2(-2,6),spot+Vector2(9,-6)],INK,3.5)
		else:
			print_track(s.ids[id],spot,23,GOLD if animal==id else PALE)
	center(x0+span+239,216,text,22,col,BOLD,362)
	if meter>0:
		line(x0+9,229,x0+9+(420+span)*meter,229,RED if timing.ready else MINT,4)
