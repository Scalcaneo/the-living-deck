extends "res://ui/pen.gd"

const Sheet = preload("res://art/miniature.gd")
const PORTRAITS = [preload("res://assets/portraits/sedge.webp"),
	preload("res://assets/portraits/purl.webp"),preload("res://assets/portraits/knell.webp")]
var frame := -1
var index = 0
var pose = "idle"
var focused = false

func _ready():
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func show_at(i,x,y,width,degrees,state="idle",chosen=false):
	var miniature = h.book!="cover"
	var next = -1
	if miniature:
		var period = 2*(Sheet.FRAMES-1)
		var cursor = int(clock*24+i*13)%period
		next = mini(cursor,period-cursor)
	var redraw = not miniature or frame!=next or pose!=state or index!=i or chosen!=focused
	frame = next
	index = i
	position = Vector2(x,y)
	rotation_degrees = degrees
	scale = Vector2.ONE * (width/220.0)
	pose = state
	focused = chosen
	show()
	if redraw: queue_redraw()

func _draw():
	var id = s.ids[index]
	var rect = Rect2(-110,-155,220,310)
	for i in 6:
		var shadow = rect.grow(2*i)
		shadow.position += Vector2(-3,10)
		cut(bevel(shadow,12).slice(0,-1),Color("020d1b24"))
	slab(rect.grow(3),NIGHT,GOLD if focused else NIGHT,10)
	slab(rect,Color("edd5a1"),IVORY,9)
	slab(rect.grow(-5),INK,Color("ac7f48"),6)
	draw_texture_rect(PLATES[index],rect.grow(-11),false)
	# A dark lintel frames the print, a parchment label carries the name.
	var lintel = [Vector2(-98,-144),Vector2(98,-144),Vector2(98,-116),Vector2(76,-135),Vector2(25,-135),Vector2(0,-113),Vector2(-25,-135),Vector2(-76,-135),Vector2(-98,-116)]
	cut(lintel,INK)
	path(lintel.slice(2),GOLD,1.6)
	var ledge = [Vector2(-99,69),Vector2(-83,87),Vector2(-36,87),Vector2(-23,80),Vector2(23,80),Vector2(36,87),Vector2(83,87),Vector2(99,69),Vector2(99,144),Vector2(-99,144)]
	cut(ledge,INK)
	path(ledge.slice(0,8),GOLD,1.6)
	path(bevel(rect.grow(-10),4),GOLD,2)
	for sign_dir in [-1,1]:
		var x = 91 * sign_dir
		lozenge(x,-136,4.5,5,GOLD)
		glint(x,133,4.5,GOLD)
		sprout(Vector2(x,133),Vector2(x-sign_dir*15,107),GOLD)
		line(x,-111,x,-92,GOLD)
		glint(x,-87,5,IVORY)
		lozenge(x,75,3,6,IVORY)
	draw_circle(Vector2(0,-127),20,INK,true,-1,true)
	ring(0,-127,17,GOLD,1.5)
	print_track(id,Vector2(0,-127),24,GOLD)
	if frame<0 and not opts.quiet:
		# A short glimmer travels along each gilt rule in turn.
		var k = fposmod(clock*.134+index*.32,1.0)
		if k>.0001 and k<.31:
			var f = k/.31
			var y = lerpf(-129,129,f)
			var sheen = sin(PI*f)
			for d in [1,-1]:
				var x = 100*d
				line(x,y-14,x,y+14,Color(IVORY,.66*sheen),2)
				glint(x,y,5.5*sheen,Color(IVORY,.88*sheen))
	var size = [173,186,186][index]
	var floor_y = [70,47,64][index]
	draw_set_transform(Vector2(0,65),0,Vector2(1,.12))
	draw_circle(Vector2.ZERO,72,Color("1127336c"),true,-1,true)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	var foot = Vector2(0,floor_y)
	if frame<0:
		beasts.draw(self,id,foot,size,clock,pose,-1 if index==2 else 1)
	else:
		var ratio = size/float(Sheet.SIZE)
		var tile = Rect2(foot-Sheet.FOOT*ratio,Vector2.ONE*Sheet.CELL*ratio)
		draw_texture_rect_region(PORTRAITS[index],tile,Sheet.region(pose,frame))
	center(0,124,id.capitalize(),41,IVORY,serif,131)
