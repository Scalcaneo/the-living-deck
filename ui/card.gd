extends "res://ui/pen.gd"

var index = 0
var pose = "idle"
var focused = false

func _ready():
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func show_at(i,x,y,width,degrees,state="idle",chosen=false):
	index = i
	position = Vector2(x,y)
	rotation_degrees = degrees
	scale = Vector2.ONE * (width/220.0)
	pose = state
	focused = chosen
	show()
	queue_redraw()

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
	var size = [173,186,186][index]
	var floor_y = [70,47,64][index]
	draw_set_transform(Vector2(0,65),0,Vector2(1,.12))
	draw_circle(Vector2.ZERO,72,Color("1127336c"),true,-1,true)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	beasts.draw(self,id,Vector2(0,floor_y),size,clock,pose,-1 if index==2 else 1)
	center(0,124,id.capitalize(),41,IVORY,serif,131)
