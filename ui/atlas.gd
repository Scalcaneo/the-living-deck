extends "res://ui/duel.gd"

var cards = []
var hud
var raised := Vector3.ZERO
var last_duel := -1.0

func _ready():
	for i in 3:
		var card = preload("res://ui/card.gd").new()
		card.h = h
		add_child(card)
		cards.append(card)
	hud = preload("res://ui/overlay.gd").new()
	hud.h = h
	add_child(hud)
	refresh()

func refresh():
	var playing = h.book=="game" and s.phase=="duel"
	if not playing:
		last_duel = -1.0
		for card in cards:
			card.z_index = 0
			card.modulate = Color.WHITE
			if h.book!="cover":
				card.hide()
	if h.book=="cover":
		cards[0].show_at(1,643,411+4*sin(clock),227,-18+sin(clock)*1.1)
		cards[1].show_at(2,1083,412+5*cos(clock),227,18+cos(clock)*1.2)
		cards[2].show_at(0,865,330+6*sin(clock+.8),248,-2+sin(clock)*.7)
	elif playing:
		# Input and foreground order change immediately. The paper catches up
		# over eight ticks, reversing from its present height on rapid cycling.
		var snap = opts.quiet or last_duel<0 or last_duel>world_time+1.5
		var delta = 1.0 if snap else maxf(0.0,world_time-last_duel)/8.0
		last_duel = world_time
		for i in 3:
			var chosen = s.selected==i
			raised[i] = move_toward(raised[i],float(chosen),delta)
			var rise = smoothstep(0.0,1.0,raised[i])
			cards[i].show_at(i,640+108*(i-1),77+15*rise,85+17*rise,(i-1)*9,s.choice[s.ids[i]],chosen)
			cards[i].z_index = 2 if chosen else 1
			cards[i].modulate = Color("bcc5c7").lerp(Color.WHITE,rise)
	hud.z_index = 3
	queue_redraw()
	hud.queue_redraw()

func _draw():
	h.clicks.clear()
	if h.book=="game" and s.phase in ["duel","lost","won"]:
		battlefield()
		return
	draw_texture_rect(DUSK,SCREEN,false)
	motes()
	if h.book=="cover":
		water(858,529,174,205)
		title()
	else:
		if h.book=="intro":
			prologue()
		elif s.phase in ["plan","route","torn"]:
			migration()
		elif s.phase=="camp":
			camp()

func title():
	var x = 290
	for d in [-1,1]:
		sprout(Vector2(x+d*53,103),Vector2(x+d*128,92))
		glint(x+d*149,89,5)
	center(x,112,"T H E",33,GOLD,serif)
	center(x,216,"Living",143,IVORY,serif)
	center(x-3,323,"Deck",140,IVORY,serif)
	divider(x,360,166)
	if h.menu!="cover":
		return
	var items = h.rows()
	for i in items.size():
		var y = 407+i*51
		var rect = Rect2(x-142,y-24,284,48)
		var selected = h.cursor==i
		hit(rect,i)
		if selected:
			slab(rect,GOLD,IVORY,11)
			path(bevel(rect.grow(-4),9),Color("a87838"))
			for d in [-1,1]:
				glint(x+d*117,y,7,INK)
				lozenge(x+d*156,y,4,7,GOLD)
		center(x,y+9,items[i],28,NIGHT if selected else IVORY,BOLD if selected else SANS,197)
