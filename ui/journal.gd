extends "res://ui/pen.gd"

const BASE = ["Leap high, even in the air.","Catch nearby pins for one second.","Block one hit for 1.2 seconds."]
const TEACH = [
	["Leave a barrier that stops one pin.","Press Jump again within one second."],
	["The first catch heals one heart.","Send each caught pin back at Orra."],
	["Block a second hit in the same ward.","Slide 72 units in the facing direction."]]
const NAMES = [["Reed wall","Double leap"],["Mend","Return stitch"],["Twin shell","Skitter"]]
const TRACKS = ["base","guard","explore"]
const REUNION = [Vector2(.4,.17),Vector2(.16,.1),Vector2(.43,.11)]

const Orbit = preload("res://ui/motion.gd").Orbit
var arrivals := [Orbit.new(),Orbit.new(),Orbit.new()]
var nest_route := Orbit.new()

func controls():
	draw_rect(Rect2(0,642,1280,78),Color("061725f9"))
	line(0,642,1280,642,Color("ac8b55"))
	command(1103,681,"pause","Pause",160)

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

func prologue():
	var time = page_time/60.0
	var t = 1.0 if opts.quiet else smoothstep(.4,2.3,time)
	draw_rect(SCREEN,Color("0519278b"))
	var rect = Rect2(123,84,1034,548)
	slab(rect.grow(8),INK,GOLD)
	slab(rect,Color("f2e4be"),IVORY)
	for i in 29:
		line(142,111+i*17,1138,111+i*17,Color("92653815"))
	bookplate()
	# The turned edge exposes a second illustrated leaf.
	var corner = 104+107*t
	var lip = 5+9*sin(PI*t)
	cut([Vector2(1157-corner,632),Vector2(1157,632-corner),Vector2(1157,632)],INK)
	beasts.draw(self,"purl",Vector2(1091,608),95,clock,"act")
	var flap = [Vector2(1157-corner,632),Vector2(1157,632-corner),Vector2(1157-corner+14,632-corner+12)]
	cut(flap,Color("c5aa77"))
	line(1157-corner,632,1157,632-corner,Color("60472e"),lip)
	cut([flap[0]-Vector2(lip,0),flap[1]-Vector2(0,lip),flap[2]],Color("edd092"))
	for i in 9:
		var p = Vector2(187+i*82,470-sin(i*.74)*42+(1 if i%2 else -1)*10)
		var alpha = clampf(time*7-i,0,1) if not opts.quiet else 1
		print_track("sedge",p,39,Color(INK,alpha*.66),1.23+i*.13)
		if i==5:
			ring(p.x,p.y,37+sin(clock*4)*3,Color("b46c39"),2)
			ring(p.x,p.y,42,Color("b46c39"),1)
			actors.lio(self,p+Vector2(0,15),129,clock)
	beasts.draw(self,"sedge",Vector2(979-corner*.38,565-corner*.22),187,clock,"act")
	txt(200,165,"L I O ’ S    F I E L D    J O U R N A L",18,Color("963f37"),BOLD)
	txt(196,248,"The first wet print",74,INK,serif)
	txt(200,302,"Three summers without rain. Tonight, a damp track crossed my page.",28,INK,ITALIC,879)
	txt(200,344,"Sedge lifted the corner. Something fluttered underneath.",28,INK,ITALIC,820)
	txt(200,567,"When a card is pinned, stand on its print to borrow its gift.",22,INK,BOLD,617)
	command(382,630,"use","Borrow Sedge’s leap",292,true)
	badge(1150,44,key("pause"))
	txt(1234,51,"Pause",19,IVORY,BOLD,70,1)
	hit(Rect2(1150,19,123,55),"pause")

func nest(p):
	var x=p.x
	var y=p.y
	for d in [-1,1]:
		sprout(p+Vector2(0,-8),p+Vector2(d*46,-34),FERN)
	for i in 3:
		var q = p+Vector2(-13+i*13,-18-6*(i%2))
		draw_circle(q,10,IVORY,true,-1,true)
		draw_circle(q+Vector2(-3,-2),2,Color("bd9256"))
	cut([Vector2(x-42,y-13),Vector2(x+42,y-13),Vector2(x+24,y+8),Vector2(x-24,y+8)],GOLD)
	cut([Vector2(x-42,y-13),Vector2(x-4,y-2),Vector2(x-24,y+8)],Color("bb744d"))
	cut([Vector2(x+42,y-13),Vector2(x-24,y+8),Vector2(x+24,y+8)],IVORY)

func station(angle):
	return Vector2(405+284*cos(angle),363+178*sin(angle))

func pin_icon(p,c):
	draw_line(p-Vector2(7,-8),p+Vector2(6,-7),c,2,true)
	draw_circle(p+Vector2(5,-6),5,c,true,-1,true)
	draw_circle(p+Vector2(4,-7),1.6,NIGHT)

func portrait(index,p):
	var id = s.ids[index]
	beasts.draw(self,id,p+Vector2(0,[37,33,25][index]),87,clock,s.choice[id],
		-1 if s.stops[index] in [2,3,4] else 1)

func migration():
	var plan = s.phase=="plan"
	var stats = h.game.forecast_route() if plan else s
	draw_rect(SCREEN,Color("0419278e"))
	txt(48,71,"The Folding Marsh",55,IVORY,serif)
	txt(51,108,"Block pins at odd stops. Gather ink at even stops.",23,CHALK,SANS,706)
	for i in 156:
		var a = PI + TAU*i/156
		var p = station(a)
		if i%26==13:
			var d = (station(a+.03)-p).normalized()
			path([p-d*5+d.orthogonal()*7,p+d*4,p-d*5-d.orthogonal()*7],IVORY,2.6)
		else:
			draw_line(p,station(a+.024),Color(GOLD,.89),2.6,true)
	var trail_time = float(s.t) if h.stepping or s.phase=="torn" else world_time
	var now = h.elapsed-h.motion.time_back
	var step = nest_route.follow(trail_time/240.0,now,plan or opts.quiet or not h.stepping)
	var current_pos = station(PI+TAU*step/6.0)
	var moving = []
	var placement = []
	for i in 3:
		var to = s.stops[i]
		var pos = arrivals[i].follow(to,now,not plan or opts.quiet)
		var angle = PI+TAU*pos/6.0
		var lift = sin(arrivals[i].progress*PI)
		var side = 33.0 if i==s.selected else -24.0
		placement.append(station(angle)+Vector2.from_angle(angle)*side*lift)
		if lift>.0001: moving.append(i)
	for i in 6:
		var p = station(PI+TAU*i/6)
		var index = s.stops.find(i)
		var danger = i%2==1
		var selected = plan and index==s.selected
		var border = CORAL if danger else MINT
		if selected:
			ring(p.x,p.y,66+sin(clock*3)*2,GOLD,2.5)
			for j in [1,-1]:
				glint(p.x+j*66,p.y,8,IVORY)
		draw_circle(p,57,Color("091e2e"),true,-1,true)
		ring(p.x,p.y,58,GOLD if selected else border,3 if selected else 1.5)
		ring(p.x,p.y,52,Color(border,.44))
		if index>=0:
			if index not in moving:
				portrait(index,p)
		elif danger:
			pin_icon(p+Vector2(0,-14),CORAL)
			center(p.x,p.y+19,"−1 stitch",17,CORAL,BOLD,78)
		else:
			ink(p.x,p.y-6,28,MINT)
			center(p.x,p.y+24,"Forage",16,MINT,BOLD,74)
		slab(Rect2(p.x-33,p.y+41,66,31),NIGHT,border,7)
		center(p.x-12,p.y+63,i,20,IVORY,BOLD)
		if danger: pin_icon(p+Vector2(11,57),CORAL)
		else: ink(p.x+12,p.y+59,18)
		if plan: hit(Rect2(p-Vector2(60,60),Vector2(120,127)),"place"+str(i))
	for i in moving:
		if i!=s.selected: portrait(i,placement[i])
	if s.selected in moving: portrait(s.selected,placement[s.selected])
	if not plan:
		nest(current_pos+Vector2(0,-49))
		ring(current_pos.x,current_pos.y,64,IVORY,3)
	else:
		nest(Vector2(405,292))
	var title = "After two laps" if plan else "Lap %d of 2" % s.lap
	if not stats.stitches:
		title = "Nest at risk" if plan else "Nest torn"
	center(405,346,title,35,IVORY,serif)
	divider(405,366,206)
	center(345,412,str(stats.stitches)+"/4",37,GOLD,BOLD)
	center(345,437,"Stitches",19,CHALK)
	ink(430,401,29)
	center(472,412,str(stats.ink)+"/5",37,MINT,BOLD)
	center(467,437,"Ink",19,CHALK)
	pane(Rect2(796,61,438,540))
	center(1015,118,"Station your cards" if plan else ("On the move" if stats.stitches else "Journey ended"),37,IVORY,serif,379)
	for i in 3:
		var id=s.ids[i]
		var p = s.stops[i]
		var selected = i==s.selected and plan
		var bg = Color("193d50") if not selected else Color("335355")
		var rect = Rect2(825,151+110*i,380,94)
		var y = rect.position.y
		slab(rect,bg,GOLD if selected else Color("527079"))
		if selected:
			path(bevel(rect.grow(-4),5),Color(GOLD,.52))
		beasts.draw(self,id,Vector2(876,y+[84,78,71][i]),78,clock,s.choice[id])
		txt(933,y+40,id.capitalize(),32,IVORY,serif)
		txt(934,y+69,station_label(i,stats,plan),18,GOLD if p%2 else MINT,BOLD,161)
		center(1150,y+58,p,32,IVORY,BOLD)
		if plan:
			hit(rect,"select"+str(i))
		if selected:
			for d in [-1,1]:
				var x = 1150+d*30
				path([Vector2(x-d*6,y+41),Vector2(x,y+48),Vector2(x-d*6,y+55)],GOLD,2)
				hit(Rect2(x-18,y+8,36,78),"left" if d<0 else "right")
	if s.phase=="torn":
		center(1015,523,"The nest came apart.",26,CORAL,BOLD)
		center(1015,557,"Try guarding two pin stops.",21,IVORY)
	elif plan:
		center(1015,521,"The nest will tear." if not stats.stitches else "Guard two or more pin stops.",22,CORAL if not stats.stitches else CHALK,BOLD,377)
		center(1015,556,"Foraging gives you more ink for the duel.",20,PALE,SANS,377)
	else:
		var msg = "The nest drifts on."
		if s.stops.has(s.stop):
			msg = s.ids[s.stops.find(s.stop)].capitalize()+(" stops a pin." if s.stop%2 else " gathers ink.")
		elif s.stop%2:
			msg = "A pin tears one stitch."
		center(1015,522,msg,24,IVORY,BOLD,372)
		center(1015,556,"Step mode" if h.stepping else "Stop %d   ·   Lap %d of 2" % [s.stop,s.lap],19,GOLD,BOLD)
	controls()
	if s.phase=="torn":
		command(51,681,"use","Replan",184,true)
		return
	command(40,681,"use","Set out" if plan else ("Play" if h.stepping else "Hold"),165,true)
	command(223,681,"act","Resolve",157)
	command(386,681,"jump","Step",164)
	if plan:
		txt(590,689,key("prev")+" / "+key("next")+"   Card      ·      "+key("left")+" / "+key("right")+"   Move",22,IVORY,BOLD,468)

func station_label(i, stats, plan):
	var id = s.ids[i]
	var guards = s.stops[i]%2==1
	if plan:
		var visits = stats.visits[i]
		if not guards:
			return "Forage   +%d ink"%visits
		var marks = mini(visits,2-s.mem[id].guard)
		if not marks or s.challenge:
			return "Guard   ·   Pin"
		return "Guard   +%d mark"%marks+("s" if marks!=1 else "")
	var visits = 0
	for e in stats.events:
		if e.id==id and e.kind in ["guard","forage"]:
			visits+=1
	if not visits:
		return "Waiting" if stats.stitches else "Unvisited"
	if not guards:
		return "Gathered %d ink"%visits
	return "Blocked %d pin"%visits+("s" if visits!=1 else "")

func camp():
	water(545,435,82,110)
	draw_rect(SCREEN,Color("091c2d6b"))
	var index = s.selected
	var id = s.ids[index]
	var track = s.choice[id]
	var show_response = h.preview>=0
	var active = h.preview if show_response else TRACKS.find(track)
	txt(50,75,"Reedbank camp",56,IVORY,serif)
	txt(52,110,"Your companions keep their original gifts on this journey." if s.challenge else "Take your time. Change a learned response whenever you return.",21,CHALK,SANS,633)
	for i in 3:
		var selected = i==index
		var x = 153+189*i
		var rect = Rect2(x-87,156,174,50)
		slab(rect,GOLD if selected else NIGHT,GOLD)
		print_track(s.ids[i],Vector2(x-56,181),23,INK if selected else GOLD)
		center(x+14,189,s.ids[i].capitalize(),24,INK if selected else IVORY,BOLD,110)
		hit(rect,"select"+str(i))
	var floor_y=526
	draw_rect(Rect2(0,floor_y,705,118),Color("0b2839"))
	for i in 41:
		var x = i*17
		leaf(Vector2(x,floor_y+2),Vector2(x+16*sin(i),floor_y-26-22*cos(i*3.456)),4,Color("20555a"))
	line(0,floor_y,705,floor_y,Color("9fc49a"),3)
	if show_response:
		lesson(index,active)
	else:
		var beat = clampf(1.0+page_time/6,1,16)
		if opts.quiet: beat=16
		var foot = Vector2(215,floor_y)
		var palm = foot+actors.palm(12)*5.1
		actors.lio(self,foot,62*5.1,clock,"reunion",1,beat)
		var size = [211,219,213][index]
		var anchor = palm+REUNION[index]*size
		if index!=1:
			# The field press serves as a step up to Lio's open hand.
			var bottom = anchor.y-3
			var x = anchor.x-103
			var thickness = (floor_y-bottom)/3.0
			for j in 3:
				var y = bottom+j*thickness
				var dx = (j-1)*6
				slab(Rect2(x+dx,y,237,thickness),[IVORY,GOLD,Color("d8c895")][j],INK,4)
				line(x+dx+2,y+2,x+dx+235,y+2,Color("924c38"),3)
				for k in 4:
					line(x+dx+5,y+6+k*3,x+dx+222,y+6+k*3,Color("8b5d3a63"))
			for j in 2:
				var l = x+25+j*177
				draw_rect(Rect2(l,bottom,10,floor_y-bottom),Color("8a5235"))
				line(l+5,bottom,l+5,floor_y,Color("d49c67"),2)
		beasts.draw(self,id,anchor,size,clock,"reunion",-1,beat)
	center(350,570,["She tests my wrist with her whiskers.","One stitch for every empty cocoon.","He presses a little brass key into my hand."][index],26,IVORY,ITALIC,628)
	center(350,610,"This journey uses base actions only." if s.challenge else "Call a companion on a glowing track to earn Explore.",20,PALE,SANS,632)
	pane(Rect2(687,47,557,565))
	txt(726,105,"Companion memory" if not s.challenge else "No memory challenge",35,IVORY,serif,362)
	ink(1141,94,28)
	txt(1163,103,str(s.ink)+"/5",25,MINT,BOLD)
	txt(727,141,"Only base actions are active. Browse the other poses." if s.challenge else "Choose a response with "+key("left")+" / "+key("right")+". Two marks unlock it.",20,PALE,SANS,477)
	for j in 3:
		var kind=TRACKS[j]
		var learned = j==0 or s.mem[id][kind]>=2
		var y = 169+106*j
		var box = Rect2(718,y,495,92)
		var equipped = kind==track
		slab(box,Color("254954") if j==active else INK,GOLD if j==active else Color("597479"))
		txt(738,y+35,ABILITIES[index] if j==0 else NAMES[index][j-1],25,IVORY,BOLD,198)
		if not learned:
			txt(1190,y+35,"Preview" if j==active else "Locked",17,PALE,BOLD,92,2)
		if equipped:
			txt(1179,y+35,"Chosen",18,GOLD,BOLD,77,2)
			lozenge(1193,y+29,5,6)
		if j:
			txt(1010,y+35,kind.capitalize(),18,MINT,BOLD,72,2)
			for k in 2:
				pip(1028+17*k,y+29,s.mem[id][kind]>k,MINT)
		txt(738,y+69,BASE[index] if j==0 else TEACH[index][j-1],21,CHALK if learned else PALE,SANS,451)
		hit(box,"learn"+str(j))
	divider(965,503,425)
	center(965,541,"Hold "+key("act")+" to throw charcoal when Orra opens." if not opts.toggle else "Toggle "+key("act")+" to fire at Orra’s open plate.",21,IVORY,BOLD,465)
	center(965,572,key("jump")+"  Jump      "+key("dash")+"  Dash      "+key("use")+"  Call for one ink",19,CHALK,SANS,466)
	controls()
	command(40,681,"use","Face Orra",201,true)
	command(273,681,"act","Reunion",171)
	txt(487,689,key("prev")+" / "+key("next")+"   Companion      ·      "+key("left")+" / "+key("right")+"   Response",22,IVORY,BOLD,573)

func lesson(index,active):
	var id=s.ids[index]
	var pose=TRACKS[active]
	beasts.draw(self,id,Vector2(330,493),245,clock,pose)
	if index==0:
		if active==1:
			draw_arc(Vector2(434,415),75,-1.4,1.4,42,MINT,5,true)
		else:
			for i in range(1+(1 if active==2 else 0)):
				var x=488+48*i
				var y=421-80*i-sin(clock*4.0)*6
				path([Vector2(x-18,y),Vector2(x,y-24),Vector2(x+18,y)],GOLD,6)
				line(x,y-20,x,y+33,GOLD,4)
	elif index==1:
		ring(326,379,139,MINT,2)
		if active==1:
			line(476,371,518,371,CORAL,10)
			line(497,350,497,392,CORAL,10)
		else:
			for i in range(3):
				pin_icon(Vector2(494+(i%2)*33,338+i*49),CORAL)
			if active==2:
				path([Vector2(479,311),Vector2(548,297),Vector2(532,286)],GOLD,4)
	else:
		for k in range(1+(1 if active==1 else 0)):
			draw_arc(Vector2(325,395),143+17*k,-1,1,36,MINT,5,true)
		if active==2:
			for i in 3: line(94,399+i*32,200,399+i*32,GOLD,3)
