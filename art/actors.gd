extends "res://art/cast/ink.gd"
## Original jointed paper actors. No drawing triggers or delays a rule.

const Press := preload("res://art/cast/press.gd")
const Motion := preload("res://art/cast/lio_keys.gd")
const OCHRE := Color("f4bd54")
const COPPER := Color("d8834a")
const SKIN := Color("edaa69")
const SHADE := Color("b45b40")


var _director := Press.new()


func orra(c: CanvasItem, foot: Vector2, size: float, time: float, pose := "idle", progress := 0.0) -> void:
	_director.draw(c,foot,size,time,pose,progress)


func palm(beat: float) -> Vector2:
	var key := Motion.sample("reunion",clampf(beat - 1.0,0.0,15.0))
	return Vector2(key[13], key[14])


func lio(c: CanvasItem, foot: Vector2, size: float, time: float, pose := "idle",
		face := 1, beat := 0.0, progress := -1.0, stride_time := -1.0,
		locomotion := "", locomotion_progress := -1.0) -> void:
	if not Motion.CLIPS.has(pose):
		pose = "idle"
	var cursor := Motion.phase(pose,time,beat,progress)
	var i := floori(cursor)
	var key := Motion.sample(pose,cursor)
	var feet := key
	var reach := smoothstep(1.5,3.0,cursor) if pose=="reunion" else 0.0
	if pose=="run":
		key = Motion.run_key(time,progress)
		feet = key
	elif pose=="fall":
		key = Motion.airborne(pose,time,progress)
		feet = key
	elif pose=="act":
		reach = 1.0
		if progress>=0.0:
			# Let the run, jump or landing carry on beneath the throw. Release
			# is immediate. Shoulders gather and recover into that same motion.
			if locomotion in ["rise","fall","land"]:
				feet = Motion.airborne(locomotion,time,locomotion_progress)
			elif stride_time>=0.0:
				feet = Motion.run_key(stride_time)
			else:
				feet = Motion.sample("idle",Motion.phase("idle",time,0,-1))
			reach = smoothstep(0.0,0.12,progress)*(1.0-smoothstep(0.42,0.96,progress))
			Motion.blend(key,feet,1.0-reach)
			if stride_time>=0.0 or locomotion!="":
				key[2] = feet[2]
		elif stride_time>=0.0:
			feet = Motion.run_key(stride_time)
			key[2] = feet[2]
	var hip := Vector2(key[1],key[2])
	var spine := deg_to_rad(key[3])
	var collar := hip + Vector2(0,-17).rotated(spine)
	var arm_l := collar + Vector2(3,3).rotated(spine)
	var arm_r := collar + Vector2(-3,3).rotated(spine) + Vector2(3.5,1)*reach
	var hand_l := Vector2(key[11], key[12])
	var hand_r := Vector2(key[13], key[14])
	var angle: float = key[4]
	var chin := collar + Vector2(1,-1).rotated(spine)
	var eye_closed := (pose == "idle" and i == 5 and int(time * 60) % 168 < 56) \
		or (pose == "hurt" and i < 2) or (pose == "defeat" and i > 2) \
		or (pose == "reunion" and i == 12) or (pose == "relief" and i < 3)
	begin(c, foot, size / 62.0, face)
	_ribbon(collar, Vector2(key[15],key[16]))
	_leg(hip + Vector2(2,0), Vector2(feet[5],feet[6]), feet[7], false)
	_arm(arm_l, hand_l, false, pose, cursor)
	_leg(hip + Vector2(-2,0), Vector2(feet[8],feet[9]), feet[10], true)
	_coat(hip, key[3])
	if pose == "dash":
		_arm(arm_r, hand_r + Vector2(0,5), true, pose, cursor)
		_face(chin, angle, pose, eye_closed, i)
	else:
		_face(chin, angle, pose, eye_closed, i)
		_arm(arm_r, hand_r, true, pose, cursor)
	end()


func _ribbon(collar: Vector2, tip: Vector2) -> void:
	var length := tip.length()
	at(collar, rad_to_deg(-tip.angle_to(Vector2.LEFT)), length / 24)
	cut([0,-2,[-10,-4,-17,-3,-24,-1],-20,0,-22,3,[-13,1,-9,1,0,3]], MADDER,0.8)
	cut([-3,-1,[-10,-3.6,-17,-2.6,-23,-1],-15,-1.6], SCARLET)
	cut([0,0,-10,-1,-18,3,-14,6,-7,2,0,3], PLUM,0.6)
	ink([-20,-1.7,-18,0,-18,1.3], SUN,0.7)


func _leg(hip: Vector2, sole: Vector2, angle: float, near: bool) -> void:
	var ankle := sole + Vector2(0,-3.5).rotated(deg_to_rad(angle))
	var knee := hinge(hip, ankle, 11, 1)
	knee.y = minf(knee.y,-3.0)
	var leg := ankle - knee
	var thigh := knee - hip
	var cloth := JADE if near else CLOTH
	at()
	taper(knee,ankle,5,4,CAMEL if near else AUBURN,1.2)
	band(ankle - leg * 0.66, ankle - leg * 0.5,5,BRASS if near else CAMEL)
	taper(hip,knee,9.5,6.5,cloth,1.0)
	dot(knee.x,knee.y,3.6,cloth)
	band(knee - leg * 0.02,knee + leg * 0.15,6.5,cloth)
	if near:
		var fold := hip.lerp(knee,0.75)
		var outside := thigh.orthogonal().normalized()
		taper(hip + outside * 3,fold + outside * 2.4,1.7,0.2,CYAN)
		taper(fold - outside * 3.1, knee + outside * 1.3,2.1,0.1,CLOTH)
		taper(knee - outside * 2.7, knee + outside * 1.7 + Vector2(0,1.2),1.0,0.1,CLOTH)
	at(sole, angle)
	cut([-3,-6,2,-6,3,-3.6,6,-2.8,7,-1,6,0,-3,0], AUBURN if near else NAVY,0.9)
	cut([1,-5,2,-5,3,-3.5,6,-2.7,6,-1.6,1,-2.4], CAMEL if near else AUBURN)
	ink([-3,-4.8,2,-4.6], BRASS if near else CAMEL,1)
	ink([-3,-0.5,5,-0.5], OCHRE if near else JADE,0.7)


func _arm(shoulder: Vector2, hand: Vector2, near: bool, pose: String, cursor: float) -> void:
	# Roll the elbow through the depth plane as the wrist swings beneath
	# the shoulder. Flipping the bend side in a single tick snaps the sleeve.
	var turn := smoothstep(-6.0,6.0,hand.x - shoulder.x)
	var elbow := hinge(shoulder,hand,10.7,1).lerp(hinge(shoulder,hand,10.7,-1),turn)
	if pose=="reunion" and near:
		var offered := hand.lerp(shoulder,0.48) + Vector2(-1.5,3.2)
		elbow = elbow.lerp(offered,smoothstep(1.5,3.0,cursor))
	var arm := elbow.direction_to(hand)
	var rolled := elbow + arm * 3
	var hand_angle := -8.0
	var sleeve := SNOW if near else PALE
	var flesh := SKIN if near else COPPER
	var relaxed := pose == "reunion" or pose == "relief" or pose == "idle"
	if not relaxed:
		hand_angle = rad_to_deg(arm.angle())
	var open := relaxed or pose == "fall" or pose == "dash" or pose == "defeat"
	var grip := near and pose == "act"
	if grip:
		hand_angle = Motion.Curves.sample([0,4,11,21,0,-23,-53,-64],cursor)
	at()
	taper(shoulder,elbow,7.8,6.6,sleeve,1.0)
	dot(shoulder.x,shoulder.y,3.9,sleeve,0.5)
	band(shoulder,shoulder.lerp(elbow,0.45),7.2,sleeve)
	dot(elbow.x,elbow.y,3.4,PALE if near else JADE,0.35)
	taper(elbow,hand,4.4,2.8,flesh,1.0)
	band(elbow - arm * 0.5, rolled,5.8,sleeve,0.5)
	band(rolled - arm * 1.0, rolled,5.5,CYAN if near else JADE)
	taper(elbow.lerp(shoulder,0.55),elbow - arm * 1.7,0.4,2,PALE if near else CYAN)
	if near:
		dot(shoulder.x - 0.7,shoulder.y,1.6,JADE,0.3)
		ink([shoulder.x - 1.3,shoulder.y + 0.6,shoulder.x,shoulder.y - 0.8],SUN,0.6)
		band(hand - arm * 3.1,hand - arm * 2,3.75,AUBURN,0.3)
	at(hand, hand_angle)
	if grip:
		cut([-5,-0.8,6,-0.8,8,0,6,0.8,-5,0.8], CLOTH,0.55)
		ink([4,-0.6,4,0.6], SUN,1.8)
		ink([6,-0.5,7.7,0], CHALK,0.8)
	if open:
		var thumb := -2.0
		if near and pose == "reunion":
			thumb = Motion.Curves.sample([-1.1,-1.1,-0.8,-0.6,-1.5,-1.7,-1.8,-1.9,
				-2.1,-2.4,-2.2,-1.9,-1.8,-2.1,-2.4,-2.1],cursor)
		cut([-2,-1.5,[-1.5,thumb-1,-1.1,thumb-0.4,-0.8,thumb],0,-0.6,2,-0.4,4,-1.4,[5,-1.7,5,0,3,0.8],[0.8,2.5,-1,1.3,-2,1.4]],flesh,0.6)
		ink([-0.5,0.7,1.5,0.6,3.5,-0.4],SHADE,0.4)
	else:
		cut([-2,-1.7,0.6,-2.3,2.2,-1.3,2.2,0.8,1,2,-1.4,2,-2.2,1],flesh,0.55)
		ink([-0.8,-1.3,0.6,-0.1,1.7,-0.1],SHADE,0.6)


func _coat(hip: Vector2, tilt: float) -> void:
	at(hip,tilt)
	# Split tails and a stitched rain vest.
	cut([-6,-17,2,-19,6,-14,7,-4,9,2,5,3,1,1,-3,4,-12,3,-8,-5],OCHRE,1.05)
	cut([-8,-9,-3,-12,3,-8,0,-4,-1,1,-9,2],COPPER)
	cut([0,-16,5,-13,5,-5,2,-7],SUN)
	ink([-9,1,-4,2,-1,0],SNOW,0.8)
	ink([3,-13,4,-5,6,1],AUBURN,0.65)
	dot(4,-8,0.7,SUN,0.25)
	ink([-7,-3,0,-2,7,-3],AUBURN,2.4)
	ink([-7,-3.7,0,-2.7,7,-3.7],BRASS,0.6)
	cut([1,-3.5,4,-4,4,-1.5,1,-1],SUN,0.4)
	# Cross-body strap terminates at the brass clasp of the atlas.
	ink([4,-17,-8,-3],NAVY,3.5)
	ink([4,-17,-8,-3],AUBURN,2.4)
	ink([3,-17,-9,-3],BRASS,0.55)
	cut([-12,-9,-2,-7,-3,4,-14,2],AUBURN,0.9)
	cut([-12,-7,-2.6,-5,-3,2,-13,1],SNOW,0.4)
	ink([-11,-5,-3,-3.5],BRASS,0.6)
	cut([-13,-7,-3.5,-5.5,-4,3,-14,1.5],JADE,0.8)
	ink([-12,-5.5,-5,-4.4,-5.6,1,-12.6,0,-12,-5.5],CYAN,0.6)
	cut([-10,-4,-8,-2,-10,0,-11,-2],SUN)
	dot(-4,-1,0.85,BRASS,0.25)
	# The madder tie moves separately from the long tail.
	cut([-7,-19,2,-18,7,-19,6,-15,1,-12,-7,-15],MADDER,0.85)
	cut([-6,-18,1,-17,6,-18,3,-15],SCARLET)
	ink([-4,-15,1,-14,5,-16],PLUM,0.7)


func _face(chin: Vector2, tilt: float, pose: String, closed: bool, i: int) -> void:
	at(chin,tilt)
	cut([-5,-6,1,-5,2,1,-3,2],SHADE,0.55)
	# Airy dark curls, interrupted contour at the ear.
	cut([-7,-15,3,-14,6,-11,3,-4,0,-1,[-2,0,-4,0,-6,-1],-6,0,[-8,0,-9,-1,-10,-1],-9,-3,[-10,-2,-12,-3,-12,-4],[-10,-4,-9,-5,-9,-6],-10,-10],CLOTH,0.9)
	ink([-10,-4,-7,-6,-8,-3,-6,-4],JADE,0.7)
	cut([-4,-11,3,-14,6,-11,6,-8,8,-5.3,6.2,-4.9,[6,-1,5.7,0,0,-1.4],-3,-4],SKIN,0.85)
	cut([-4,-8,0,-9,2,-4,5,-2,3,-1.2,-1,-2,-3,-4],COPPER)
	cut([-6,-13,5,-13,7,-10,3,-10,2,-8,-1,-9,-2,-5,-4,-6,-6,-4],NAVY)
	dot(-3.2,-5.6,1.9,COPPER,0.45)
	ink([-4,-5.9,-3,-6,-2.6,-5.1],AUBURN,0.6)
	dot(-3.4,-3.8,0.65,SUN,0.25)
	ink([-1,-6.6,1,-6.7],NAVY,0.75)
	dot(3.65,-6.6,2.2,Color("ffdc90"),0.55)
	dot(3.65,-6.6,1.75,SKIN)
	if closed:
		ink([2.7,-6.4,3.8,-6,4.9,-6.4],NAVY,0.6)
	else:
		var gaze := 0.4 if pose in ["fall","land","reunion"] else 0.0
		dot(4.35,-6.55 + gaze,0.95,NAVY)
		dot(4.1,-6.95 + gaze,0.32,CHALK)
	ink([2.3,-6.2,3,-8],Color(1,1,0.95,0.7),0.55)
	var intent := pose in ["act","dash","run"]
	ink([1.9,-9.9 if intent else -9.2,3.7,-9.35,5.3,-8.95 if intent else -9.55],NAVY,0.85)
	if pose in ["hurt","fall"] or (pose == "defeat" and i < 4):
		dot(4.9,-3.2,0.74,AUBURN)
	elif pose == "relief" or (pose == "reunion" and i >= 10):
		ink([3.2,-3.7,4.3,-3,5.4,-3.3],AUBURN,0.65)
	else:
		ink([4,-3.3,5.6,-3.4],AUBURN,0.6)
	# Wide ochre rain hat. A marsh reed is pinned to its band.
	cut([-12,-10,-8,-13,-7,-18,[-6,-20,-4,-20,-1,-20],[2,-20,4,-20,5,-18],7,-13,[9,-12.5,11,-12,12,-10],[7,-10,0,-11,-10,-9]],OCHRE,0.9)
	cut([-8,-14,-7,-18,-3,-20,0,-19,-4,-16,-3,-14],SUN)
	cut([1,-19,4,-18,6,-14,3,-14],COPPER)
	cut([-8,-15,[-3,-16,0,-15.7,6,-15],7,-12,[-1,-13,-4,-12.8,-9,-12]],JADE,0.65)
	ink([-6,-15,-3,-15.6,3,-15],CYAN,0.6)
	ink([-10.7,-10.2,[-6,-12.4,0,-12.8,9,-11.5]],SNOW,0.7)
	for hatch in 4:
		ink([-4+hatch,-16.2,-2+hatch,-17.6],CAMEL,0.24)
	cut([-6,-13,-14,-19,-10,-19,-7,-17],FERN,0.5)
	dot(-6,-13.65,1.4,MADDER,0.5)
	dot(-6.2,-14,0.56,SUN)
