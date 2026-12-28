extends RefCounted
## Contact sheets for the small duel cards. The cover still uses the live rigs.
const CELL := 160
const SIZE := 132
const FOOT := Vector2(80,143)
const COLS := 8
const FRAMES := 48
const POSES := ["base","guard","explore"]
const IDS := ["sedge","purl","knell"]

static func region(pose:String, frame:int) -> Rect2:
	var i := frame + FRAMES * maxi(0,POSES.find(pose))
	return Rect2(Vector2(i%COLS, floori(i/float(COLS))) * CELL, Vector2.ONE*CELL)

static func file(index:int) -> String:
	return "res://assets/portraits/"+IDS[index]+".webp"
