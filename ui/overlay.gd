extends "res://ui/pen.gd"
func _draw():
	if h.book=="cover":
		draw_texture_rect(BANK,Rect2(0,220,1280,500),false)
	if h.book=="game" and s.phase=="duel":
		fan()
	elif h.book=="game" and h.fold>0 and s.phase=="plan" and not opts.quiet:
		unfold()
	if h.timeline and h.book=="game":
		debug_draw()
	if h.menu not in ["","cover"]:
		menu_page()
	if h.message:
		slab(Rect2(376,666,528,45),NIGHT,CORAL)
		center(640,695,h.message,22,CORAL,BOLD)

func debug_draw():
	var b = h.game.score()
	if s.phase=="duel":
		draw_rect(Rect2(2*s.x-16,2*s.y-64,32,64),MINT,false,2)
		draw_rect(Rect2(1068,432,64,188),GOLD if b.open else RED,false,2)
		for shot in s.shots:
			var p = Vector2(shot.x,shot.y)*2
			if shot.kind in ["chime","crease"]:
				draw_rect(Rect2(p-Vector2(12,20),Vector2(24,40)),CORAL,false,1)
			else:
				ring(p.x,p.y,6,CORAL)
	slab(Rect2(22,164,306,223),Color("041822ee"),PALE)
	txt(43,193,"t %04d     beat %03d     seed %d" % [s.t,b.beat,s.seed],18,GOLD,BOLD)
	var i = 0
	for item in s.events.slice(-7):
		txt(43,222+23*i,"%04d    %s   %s" % [item.tick,item.kind,item.id],17,CHALK,SANS,267)
		i+=1

func menu_page():
	var rows = h.rows()
	h.clicks.clear()
	draw_rect(SCREEN,Color("031323b5"))
	var tops = {"new":"Open a journal","pause":"Paused","settings":"Settings","controls":"Controls",
		"practice":"Practice","confirm":"Replace this journey?","guide":"Field guide"}
	var extra = {
		"new":"A fresh journal starts with empty memories.",
		"practice":"Practice safely. Your journal stays unchanged.",
		"confirm":"This clears the current route and every learned response.",
		"controls":"Choose an action, then press a key or a controller button.",
		"settings":"Use left and right to adjust. Back saves your settings.",
		"pause":"Your place is held."
	}
	var step = 33 if h.menu in ["settings","controls"] else 47
	var first = 0
	if h.menu=="practice":
		step = 41
		first = clampi(h.cursor-5,0,rows.size()-11)
		extra.practice = "Choose a phase    ·    %d / %d    ·    Your journal stays safe."%[h.cursor+1,rows.size()]
	var height = 210+(11 if h.menu=="practice" else rows.size())*step if h.menu!="guide" else 590
	var top = 360-height*.5
	pane(Rect2(302,top,676,height))
	center(640,top+62,tops[h.menu],48,IVORY,serif,586)
	center(640,top+102,extra.get(h.menu,""),20,PALE,SANS,601)
	if h.menu=="guide":
		var entries = [
			["Plan","Move cards with "+key("left")+" / "+key("right")+". Guard two or more pins."],
			["Armor","Break every seal with the animal on the gold cue."],
			["Move","%s / %s    ·    %s jump    ·    %s dash" % [key("left"),key("right"),key("jump"),key("dash")]],
			["Charcoal","%s fires forward. Every three contacts earn ink." % key("act")],
			["Companions","%s / %s select. %s spends one ink." % [key("prev"),key("next"),key("use")]],
			["Counter","Gold means call now. Clear bullets and regain ink."],
			["Borrow","Stand on the escaped print. %s calls it for free."%key("use")],
			["Pinned","Off the print, rescue the pinned card for two ink."],
			["Powers","Leap over tides, net swarms and shield the crush."],
			["Attack","Dodge red shots. Fire when the core turns green."]]
		for i in entries.size():
			txt(345,top+118+i*39,entries[i][0],20,GOLD,BOLD,113)
			txt(476,top+118+i*39,entries[i][1],19,CHALK,SANS,457)
	if h.menu=="practice":
		line(951,top+123,951,top+566,Color("426071"),3)
		var y0 = top+123+443.0*first/rows.size()
		line(951,y0,951,y0+443.0*11/rows.size(),GOLD,4)
	for i in range(first,mini(rows.size(),first+11) if h.menu=="practice" else rows.size()):
		var y = top+139+(i-first)*step if h.menu!="guide" else top+525
		var rect = Rect2(344,y-step/2+1,592,step-2)
		var selected = i==h.cursor
		var fg = NIGHT if selected else CHALK
		var row = rows[i]
		hit(rect,i)
		if selected:
			slab(rect,GOLD,IVORY,6)
		if row in h.OPTIONS:
			var value = h.prefs[row]
			var label
			match row:
				"slow": label = "75%" if value else "100%"
				"toggle": label = "Toggle" if value else "Hold"
				"effects","ambience","music": label = str(value)+"%"
				_: label = "On" if value else "Off"
			txt(365,y+7,h.OPTIONS[row],21,fg,BOLD,365)
			center(820,y+7,"<   "+label+"   >",20,fg,BOLD,174)
		elif h.menu=="controls" and row in h.keys.NAMES:
			txt(365,y+7,h.keys.NAMES[row],21,fg,BOLD,234)
			if h.mark==row:
				center(766,y+7,"Listening…",21,fg,BOLD)
			else:
				center(685,y+7,h.keys.label(row,false),21,fg,BOLD,162)
				center(850,y+7,h.keys.label(row,true),21,fg,BOLD,126)
		else:
			var title = "Orra  ·  "+row if row in ["First volley","Delayed pin"] else row
			center(640,y+7,title,22,fg,BOLD)
	if h.menu!="guide":
		center(640,top+height-31,"%s   Select       ·       %s   Back" % [key("use"),key("pause")],18,PALE,BOLD,567)

func fan():
	var warning_state = h.game.score()
	badge(429,83,key("prev"),IVORY,NIGHT,1)
	badge(851,83,key("next"),IVORY,NIGHT,1)
	hit(Rect2(390,41,77,87),"prev")
	hit(Rect2(814,41,77,87),"next")
	for i in 3:
		var x = 640+108*(i-1)
		var y = get_parent().cards[i].position.y
		hit(Rect2(x-46,y-61,92,122),"select"+str(i))
		if i==warning_state.animal:
			var cue = GOLD if warning_state.ready else MINT
			var pos = get_parent().cards[i].position
			var radius = 53 if s.selected==i else 47
			for side in [-1,1]:
				var off = Vector2(side*radius,0)
				path([pos+off+Vector2(-side*5,-12),pos+off, pos+off+Vector2(-side*5,12)],NIGHT,8)
				path([pos+off+Vector2(-side*5,-12),pos+off, pos+off+Vector2(-side*5,12)],cue,4)
		if s.pinned==i and not s.borrowed:
			draw_line(Vector2(x-14,y-2),Vector2(x+18,y-48),NIGHT,9,true)
			line(x-14,y-2,x+18,y-48,IVORY,4)
			draw_circle(Vector2(x+18,y-48),19,NIGHT,true,-1,true)
			draw_circle(Vector2(x+18,y-48),16,RED,true,-1,true)
			draw_circle(Vector2(x+12,y-54),5,IVORY,true,-1,true)
			slab(Rect2(x-56,y-2,112,33),Color("973544"),CORAL,5)
			center(x,y+21,"Pin  %.1fs"%(s.pin_left/60.0),18,Color.WHITE,BOLD,100)
		elif s.cd[i]>0:
			slab(Rect2(x-34,y-20,68,35),NIGHT,GOLD)
			center(x,y+5,"%.1fs"%(s.cd[i]/60.0),19,IVORY,BOLD,58)
		if s.selected==i:
			lozenge(x,y+81,5,5,IVORY)

func unfold():
	var k = clampf(1-(h.fold+h.motion.time_back)/23.0,0,1)
	var x = 1280*(1-smoothstep(.0,1.0,k))
	var width = 4+56*sin(PI*k)
	draw_rect(Rect2(0,0,x,720),Color("eedeb3"))
	cut([Vector2(x,0),Vector2(x+width,0),Vector2(x,720),Vector2(x-width*.4,720)],Color("cfac76"))
	line(x,0,x-width*.4,720,IVORY,3+sin(PI*k)*11)
	actors.lio(self,Vector2(600+350*k,493-345*sin(PI*k)),129,clock,"rise" if k<.5 else "fall",1,0,fmod(k*2,1))
