extends Node2D

const Tour = preload("res://rules/gauntlet.gd")
const DUSK = preload("res://assets/marsh/dusk.webp")
const ARENA = preload("res://assets/marsh/arena.webp")
const ROOKERY = preload("res://assets/marsh/rookery.webp")
const PLACES = [ARENA,ROOKERY,preload("res://assets/marsh/brine.webp"),
	preload("res://assets/marsh/flint.webp"),preload("res://assets/marsh/loom.webp"),
	preload("res://assets/marsh/prism.webp"),preload("res://assets/marsh/tempest.webp")]
const BANK = preload("res://assets/marsh/bank.webp")
const ABILITIES = ["Vault","Silk net","Ward"]
const PLATES = [preload("res://assets/marsh/ground0.webp"),preload("res://assets/marsh/ground1.webp"),preload("res://assets/marsh/ground2.webp")]
const INK = Color("102e45")
const NIGHT = Color("071e2e")
const GOLD = Color("f2c776")
const IVORY = Color("fff1c9")
const CHALK = Color("ebf2da")
const FERN = Color("9cc579")
const MINT = Color("98dfc6")
const RED = Color("cd5356")
const CORAL = Color("ff9174")
const PALE = Color("b0cacc")
const SCREEN = Rect2(0,0,1280,720)
const SANS = preload("res://assets/fonts/AlegreyaSans-Medium.ttf")
const BOLD = preload("res://assets/fonts/AlegreyaSans-Bold.ttf")
const ITALIC = preload("res://assets/fonts/EBGaramond-Italic.ttf")
var serif = FontVariation.new()
var h
var s:Dictionary:
	get: return h.s
var opts:
	get: return h.prefs
var page_time:float:
	get: return maxf(0.0,h.leaf_tick-h.motion.time_back)
var world_time:float:
	get: return maxf(0.0,s.t-h.motion.time_back) if s.phase in ["duel","route"] else float(s.t)
var clock:float:
	get: return maxf(0.0,h.elapsed-h.motion.time_back)/60.0 if not opts.quiet else 0.0
var beasts = preload("res://art/animals.gd").new()
var actors = preload("res://art/actors.gd").new()

func _init():
	serif.base_font = preload("res://assets/fonts/CormorantGaramond.ttf")
	serif.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("weight"):680}

func txt(x,y,what,sz,col=CHALK,font=SANS,limit=0,align=0):
	var string = str(what)
	var fs = roundi(sz * (1.18 if opts.large and sz<28 else 1.0))
	if opts.contrast and col in [PALE,CHALK]:
		col = Color.WHITE
	var width = font.get_string_size(string,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	if limit>0 and width>limit:
		fs = floori(fs*limit/width)
		width = font.get_string_size(string,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	draw_string(font,Vector2(round(x-width*align*.5),round(y)),string,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,col)
	return width

func center(x,y,what,sz,col=CHALK,font=SANS,limit=0):
	return txt(x,y,what,sz,col,font,limit,1)

func key(action):
	return h.keys.label(action)

func line(x,y,x2,y2,color=GOLD,w=1.0):
	draw_line(Vector2(x,y),Vector2(x2,y2),color,w,true)

func path(points,col,width=1.0):
	draw_polyline(PackedVector2Array(points),col,width,true)

func cut(points,col):
	draw_colored_polygon(PackedVector2Array(points),col)

func lozenge(x,y,w,l,col=GOLD):
	cut([Vector2(x-w,y),Vector2(x,y-l),Vector2(x+w,y),Vector2(x,y+l)],col)

func glint(x,y,sz,col=GOLD):
	# Fading card glints lose their polygon area at subpixel sizes.
	if sz < .1:
		return
	for i in 2:
		lozenge(x,y,sz*.26 if i else sz,sz*1.31 if i else sz*.22,col)

func ring(x,y,rad,col,width=1.0):
	draw_arc(Vector2(x,y),rad,0,TAU,68,col,width,true)

func leaf(start,tip,w,col):
	var points = []
	for i in 14:
		var a = TAU*i/14
		points.append(start.lerp(tip,0.5-0.5*cos(a))+(tip-start).normalized().orthogonal()*w*sin(a))
	cut(points,col)

func sprout(origin,tip,col=GOLD):
	var v = tip-origin
	var n = v.orthogonal()
	draw_line(origin,tip,col,1.2,true)
	for i in 4:
		var p = origin+v*(.16+i*.18)
		for d in [-1,1]:
			leaf(p,p+v*.18+n*d*(.18-i*.02),v.length()*.035,col)
	leaf(tip-v*.12,tip+v*.13,v.length()*.041,col)

func divider(x,y,width,col=GOLD):
	line(x-width/2,y,x-11,y,col)
	line(x+11,y,x+width/2,y,col)
	glint(x,y,7,col)
	for d in [-1,1]:
		lozenge(x+width/2*d,y,3,3,col)

# Reflected light follows short, horizontal strokes of the painted water.
# The arena keeps these strokes in the channel between the two platforms.
func water(center_x,top,depth,width):
	if opts.quiet or opts.contrast: return
	var t = clock
	for i in 26:
		var z = fmod(i*.618,1.0)
		var wave = t*(1.2+.15*(i%5))+i*2.3
		var x = center_x+width*(.46+.54*z)*sin(i*3.7)+sin(wave*.72)*9
		var y = top+depth*z+sin(wave)*1.4
		var light = .5+.5*sin(wave)
		var size = (4+11*z)*light
		line(x-size,y,x+size,y,Color(IVORY,.34*light),1+z)
		if i%5==0 and light>.62:
			line(x-3,y+3,x+size*.5,y+3,Color(GOLD,(light-.62)*.5))
	for i in 3:
		var q = fmod(t*.21+i*.381,1.0)
		var p = Vector2(center_x+width*.57*sin(i*4+1),top+depth*(.35+i*.24))
		draw_set_transform(p,0,Vector2(1,.13))
		for j in [0,1]:
			var radius = 6+(18+6*j)*q
			draw_arc(Vector2.ZERO,radius,.17+PI*j,PI-.26+PI*j,18,
				Color(IVORY,sin(q*PI)*.32),4,true)
		draw_set_transform_matrix(Transform2D.IDENTITY)

func motes():
	for i in 63:
		var a = i*7.325
		var x = fposmod(i*347.97+sin(clock*.48+a)*18+4*cos(a*.41+clock),1280)
		var y = fposmod(699+i*115.43-clock*(3+fmod(i,6))+4*sin(clock*.68+a),710)
		var w = 1.3+sin(a+clock*1.3)*.68
		if i%7==0:
			glint(x,y,w*2.5,Color(IVORY,.22+w*.32))
		else:
			draw_circle(Vector2(x,y),w*3,Color(GOLD,.07))
			draw_circle(Vector2(x,y),w,Color(GOLD,w*.4),true,-1,true)

func bevel(rect,r=8.0):
	var x = rect.position.x
	var y = rect.position.y
	var u = rect.end.x
	var v = rect.end.y
	return [Vector2(x+r,y),Vector2(u-r,y),Vector2(u,y+r),Vector2(u,v-r),Vector2(u-r,v),Vector2(x+r,v),Vector2(x,v-r),Vector2(x,y+r),Vector2(x+r,y)]

func slab(rect,bg=NIGHT,border=Color("987e53"),r=9.0):
	var polygon = bevel(rect,r)
	cut(polygon.slice(0,-1),bg)
	path(polygon,border,1.35)

func pane(rect):
	slab(rect,Color("092333f7"),Color("bf9d64"),13)
	path(bevel(rect.grow(-5),10),Color("496464"))
	for x in [rect.position.x+11,rect.end.x-11]:
		for y in [rect.position.y+11,rect.end.y-11]:
			lozenge(x,y,3,4)

func hit(rect,action):
	if h.menu=="" or action is int:
		h.clicks.append([rect,action])

func badge(x,y,label,fg=IVORY,bg=INK,side=0):
	var width = max(31,BOLD.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,17 if not opts.large else 20).x+18)
	var x0 = x - width*.5*side
	slab(Rect2(x0,y-15,width,30),bg,Color(fg,.66),4)
	center(x0+width*.5,y+6,label,17,fg,BOLD,width-6)
	return width

func command(x,y,action,caption,wide,main=false):
	var rect = Rect2(x,y-23,wide,46)
	hit(rect,action)
	if main:
		slab(rect,GOLD,IVORY,9)
	var w = badge(x+8,y,key(action),IVORY,NIGHT)
	txt(x+w+18,y+7,caption,21,NIGHT if main else CHALK,BOLD,wide-w-25)

func print_track(id,p,size,c=GOLD,a=0.0):
	beasts.print_at(self,id,p,size,c,a)

func pip(x,y,on,col=GOLD):
	lozenge(x,y,6,7,col if on else Color("678286"))
	if not on:
		lozenge(x,y,4,5,NIGHT)

func ink(x,y,size,col=MINT):
	var p=Vector2(x,y)
	draw_circle(p,size*.36,col,true,-1,true)
	cut([p+Vector2(-.328,-.15)*size,p+Vector2(0,-.76)*size,p+Vector2(.328,-.15)*size],col)
	draw_circle(p+Vector2(-.13,.062)*size,size*.08,NIGHT)
