extends "res://art/cast/ink.gd"
## Shared timing and riveted paper fasteners for the five upper valleys.
## World units relative to the floor. The aperture is centered in the hit zone.
const MINT := Color("97ffce")
const SEA := Color("197571")
const FOAM := Color("efffbd")
const LACQUER := Color("cf7941")
const SOCKET := Vector2(0,-55)

var seconds: float
var breath: float
var draw_back: float
var strike: float
var expose: float
var flinch: float
var fall: float
var eye_shut: float


func render(c:CanvasItem, foot:Vector2, size:float, time:float, pose:String, progress:float) -> void:
	begin(c,foot,size/170.0,1)
	seconds = time
	var t := clampf(progress,0,1)
	breath = sin(time*2.45)
	draw_back = smoothstep(0,.94,t) if pose=="charge" else 0.0
	if pose=="strike": draw_back = 1-smoothstep(0,.58,t)
	strike = smoothstep(0,.41,t)*(1-smoothstep(.41,.99,t)) if pose=="strike" else 0.0
	flinch = smoothstep(0,.33,t)*(1-smoothstep(.33,1,t)) if pose=="hurt" else 0.0
	expose = float(pose in ["open","hurt"])
	fall = smoothstep(.15,.87,t) if pose=="defeat" else 0.0
	# The center lights on the opening tick. The outer plates finish swinging
	# after that and begin to lower while the last marks are still accepted.
	if pose=="open": expose = .73+.27*smoothstep(0,.07,minf(t,1-t))
	if pose=="defeat": expose = 1-smoothstep(0,.34,t)
	eye_shut = maxf(fall,.8*flinch)
	eye_shut = maxf(eye_shut,1-smoothstep(.008,.095,absf(fposmod(time+1.2,4.4)-.2)))
	paint()
	end()


func paint() -> void:
	pass


func rivet(x:float,y:float,r:float,hub:=LACQUER) -> void:
	dot(x,y,r,BRASS,1.3)
	dot(x,y,r*.72,hub)
	dot(x-r*.35,y-r*.38,r*.27,SUN)


func eye(p:Vector2,angle:float,r:float,light:Color,direction:float=-1) -> void:
	at(p,angle)
	dot(0,0,r,NAVY,1.7)
	dot(0,0,r*.88,light.lerp(SCARLET,draw_back*.65))
	dot(r*.24*direction,0,r*.62,NAVY)
	dot(-r*.32,-r*.39,r*.25,SNOW)
	dot(r*.41,r*.27,r*.1,CHALK)
	# Twin eyelids overlap the iris, with the upper lid leading the blink.
	at(p,angle,r*.1,r*.1)
	if eye_shut>.1:
		var low := -11+12*eye_shut
		var high := 11-10*eye_shut
		cut([-10,-4, -6,-10, 6,-10, 10,-4, 7,low+6, 0,low, -7,low+6],NAVY)
		cut([-10,4,-7,high-6, 0,high, 7,high-6, 10,4, 6,10, -6,10],NAVY)
	if eye_shut>.66: ink([-7,0,-2,2,3,2,7,0],light,1.25)


func seal(p:Vector2,foil:Color,shadow:Color,count:int,insignia:Array) -> void:
	at(p)
	dot(0,0,24.5,NAVY,1.1)
	dot(0,0,22,SEA if expose else shadow,1.7,FOAM if expose else BRASS)
	if expose>0:
		dot(0,0,18.8,MINT)
		dot(0,0,15.6,SEA)
		for i in 8:
			at(p,i*45+seconds*18)
			cut([0,-17,-1.6,-21,0,-25,1.6,-21],FOAM)
		at(p,0,1+.04*breath,1+.04*breath)
		cut(insignia,FOAM,1.1)
	# Each plate pivots from its outer hinge when the catch releases.
	for i in count:
		var angle := i*360.0/count
		var axis := p+Vector2(0,-21).rotated(deg_to_rad(angle))
		var half := sin(PI/count)*22
		at(axis,angle-62*expose,half*.1,1-.79*expose)
		cut([-10,5,-6,0,5,0,10,5,0,21],foil,1.25)
		cut([-9,5,0,9,9,5,0,19],shadow)
		ink([-5,2,3,2,7,4],SUN,1.0)
		dot(0,4,1.5,BRASS)
	if expose<.5:
		at(p)
		rivet(0,0,5.4,MADDER)
