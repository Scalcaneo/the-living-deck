extends SceneTree
## Validate actor exposure sheets. In headless mode, test
## timing, hand/foot sockets, joints and controller motion without rasterizing.

const Actors = preload("res://art/actors.gd")
const Motion = Actors.Motion
const Press = Actors.Press
const Game = preload("res://rules/game.gd")
const FILES = [
	"art/actors.gd", "art/cast/curves.gd", "art/cast/lio_keys.gd", "art/cast/ink.gd", "art/cast/press.gd",
]
const LIO_COUNTS = {
	"idle": 8, "run": 10, "rise": 4, "fall": 3, "land": 5, "dash": 6,
	"act": 8, "hurt": 4, "defeat": 10, "relief": 5, "reunion": 16,
}
const ORRA_TICKS = {
	"idle":60, "breath":60, "fire":27, "delay":42, "delayed_fire":23, "recover":43,
	"crease":66, "slam":54, "open":180, "hurt":12, "close":60, "defeat":144,
}
const TOLERANCE := 1.0

var actors := Actors.new()
var failed := false


func _initialize() -> void:
	for path in FILES:
		check(ResourceLoader.exists("res://" + path), "Missing layer " + path)
	check([Actors.CLOTH,Actors.CHALK,Actors.MADDER,Actors.FERN] == [
		Color("102e45"),Color("ebf2da"),Color("cd5356"),Color("9cc579")
	], "Changed atlas palette")
	_verify_lio()
	_verify_curves()
	_verify_orra()
	_verify_transitions()
	_verify_footwork()
	print("Actor keys, palette, grip sockets and moving foot plants: ", "FAIL" if failed else "OK")
	quit(int(failed))


func check(valid: bool, message: String) -> void:
	if not valid:
		failed = true
		push_error(message)


func _verify_lio() -> void:
	check(Motion.CLIPS.keys() == LIO_COUNTS.keys(), "Unexpected clip roster")
	for clip in LIO_COUNTS:
		var rows: Array = Motion.CLIPS[clip]
		check(rows.size() == LIO_COUNTS[clip], "Missing drawings for " + clip)
		var tick := 0
		var contacts := {}
		for index in rows.size():
			var row: Array = rows[index]
			var label := "%s #%d" % [clip,index+1]
			check(row.size() == 17 and row[0] > 0, "Malformed exposure " + label)
			check(Motion.frame(clip,tick / 60.0,index + 1,-1) == index,"Skipped key " + label)
			var far := Vector2(row[11],row[12])
			var near := Vector2(row[13],row[14])
			check(far.is_finite() and near.is_finite(), "Bad hand " + label)
			if clip == "reunion":
				check(actors.palm(index+1) == near,"Missing grip " + label)
				if index >= 8:
					check(near.distance_to(actors.palm(12)) < 1.5, "Contact lost " + label)
			if clip in ["idle","act","relief"] or (clip == "reunion" and index >= 3):
				for col in [5,8]:
					var foot := Vector2(row[col],row[col+1])
					var drift := foot.distance_to(contacts.get(col,foot))
					check(drift <= TOLERANCE, "Foot drift in " + label)
					contacts[col] = foot
			tick += row[0]
		if clip in ["act","dash","run"]:
			var expected := {"act":24,"dash":9,"run":26}
			check(tick == expected[clip], "Exposure/controller mismatch " + clip)
		if clip in ["idle","run"]:
			for cycle in 1000:
				var start := cycle * tick / 60.0
				check(Motion.phase(clip,start,0,-1.0)==0.0,"Late loop reset " + clip)


func _verify_curves() -> void:
	# Check the exact keys and their interior samples, including nonuniform
	# exposures and the seam between the last and first stride.
	for name in LIO_COUNTS:
		var keys: Array = Motion.CLIPS[name]
		var loop: bool = name in ["idle","run"]
		for i in keys.size():
			var a: Array = keys[i]
			var b: Array = keys[(i+1)%keys.size()] if loop or i+1<keys.size() else a
			check(Motion.sample(name,i)==a,"Changed authored pose "+name)
			var middle := Motion.sample(name,i+0.5)
			for j in range(1,a.size()):
				check(middle[j]>=minf(a[j],b[j]) and middle[j]<=maxf(a[j],b[j]),"Overshoot "+name)
				if a[j]!=b[j]:
					check(middle[j]!=a[j] and middle[j]!=b[j],"Stepped control "+name)
	for i in range(1,16):
		var lo := actors.palm(i)
		var hi := actors.palm(i+1)
		var wrist := actors.palm(i+0.5)
		check(wrist.distance_to(lo)<=lo.distance_to(hi),"Wrist drift between draws")
	var apex := Motion.airborne("fall",0,0)
	for j in range(1,17):
		check(is_equal_approx(apex[j],Motion.CLIPS.rise.back()[j]),"Apex snap")
	for foot in 2:
		for half_tick in range(6,21):
			var step := half_tick*0.5
			var sample := Motion.run_key((foot*13+step)/60.0)
			var index := 5+foot*3
			check(is_equal_approx(sample[index]+145*(step-3)/60.0,8.0),"Drift during contact")
			check(sample[index+1]==0 and sample[index+2]==0,"Foot rolls during plant")


func _verify_orra() -> void:
	check(Press.BEATS.keys() == ORRA_TICKS.keys(), "Missing score keys")
	for clip in ORRA_TICKS:
		var count: int = Press.BEATS[clip]
		check(count > 0 and ORRA_TICKS[clip] >= count,"Invalid duration " + clip)
		for i in count:
			var t := i / float(count - 1)
			var key := Press.joints(clip,t * ORRA_TICKS[clip] / 60.0,t)
			for socket in ["head","upper","lower","shift"]:
				check(key[socket].is_finite(), "Invalid press socket " + socket)
			if clip == "open":
				check(key.open == 1.0, "Chest closed inside the opening")
			if clip == "delay" and t > 0.33:
				check(key.split > 0.95,"Missing held finger")
			if clip == "defeat" and t == 1:
				check(key.latch == 1 and key.open == 1,"Press still fastened")


func _verify_transitions() -> void:
	# Compare at one shared breath phase to isolate differences at the seam.
	var links := [
		["idle","breath"],["breath","fire"],["fire","fire"],["fire","delay"],
		["delay","delayed_fire"],["fire","recover"],["recover","crease"],
		["delayed_fire","crease"],["crease","slam"],["slam","open"],
		["open","hurt"],["hurt","open"],["open","close"],["close","idle"],
		["open","defeat"],
	]
	for pair in links:
		var end := Press.joints(pair[0],1.4,1.0)
		var start := Press.joints(pair[1],1.4,0.0)
		for field in ["shift","head","lower","upper"]:
			check(end[field].is_equal_approx(start[field]),"%s / %s moves %s"%[pair[0],pair[1],field])
		for field in ["wing","dip","tilt","jaw","fan","aperture","fingers","split"]:
			check(is_equal_approx(end[field],start[field]),"%s / %s changes %s"%[pair[0],pair[1],field])
	# Opening the shell is physical. Its green cue must match the exact
	# damage window, including a possible interruption by a hit.
	for pose in ORRA_TICKS:
		var duration: int = ORRA_TICKS[pose]
		var previous := Press.joints(pose,0,0)
		for tick in range(1,duration+1):
			var key := Press.joints(pose,tick/60.0,tick/float(duration))
			for channel in ["head","shift","lower","upper"]:
				check(previous[channel].distance_to(key[channel])<10.0,pose+" jumps at "+str(tick))
			if pose!="defeat":
				check(key.open==float(pose in ["open","hurt"]),pose+" incorrect armor cue")
			previous = key


func _verify_footwork() -> void:
	# Every tick in a tagged run contact, compare with the FIRST world-space
	# plant. Include both facings and all floor/ledge surfaces. Dash is a slide.
	var peak := 0.0
	for face in [-1,1]:
		for x in [170.0,320.0,470.0]:
			var game := Game.new()
			game.practice()
			game.s.x = x - face * 32
			game.s.y = 310 if x == 320 else 264
			var planted := Vector2.ZERO
			for tick in 26:
				game.tick({"right":face==1,"left":face==-1,"act":true})
				var key := Motion.run_key(tick / 60.0)
				if tick % 13 not in range(3,10):
					continue
				var col := 5 if tick < 13 else 8
				var boot := Vector2(game.s.x + face * key[col],game.s.y + key[col+1])
				if tick % 13 == 3:
					planted = boot
				peak = maxf(peak,boot.distance_to(planted))
				check(game.s.grounded and peak <= TOLERANCE, "Sliding boot at tick %s" % tick)
	print("Peak planted boot drift (logical units): %.5f" % peak)
