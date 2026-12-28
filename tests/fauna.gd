extends SceneTree
## Render and inspect the editable plate sources under a real display driver.
## Rebuilds the 3× contact atlas, silhouette chart and numbered reunion sheets.

const Actors = preload("res://art/actors.gd")
const Animals = preload("res://art/animals.gd")
const DIR := "res://production/fauna/"
const IDS := ["sedge", "purl", "knell"]
const CLIPS := ["idle", "guard", "explore", "act", "reunion"]
const PALM_OFFSET := {"sedge":Vector2(0.4,0.17),"purl":Vector2(0.16,0.10),"knell":Vector2(0.43,0.11)}
const ATLAS_COLS := 8
const CELL := 144
const FOOT := Vector2(72,130)
const SIZE := 120
const PAPER := Color("#ebf2da")
const INK := Color("#102e45")
const FONT := preload("res://assets/fonts/AlegreyaSans-Medium.ttf")

var port := SubViewport.new()
var board := Node2D.new()
var animals := Animals.new()
var actors := Actors.new()
var failed := false

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.add_child(port)
	port.transparent_bg = true
	port.add_child(board)
	var frames := []
	for id in IDS:
		for clip in CLIPS:
			for i in (16 if clip == "reunion" else 1):
				frames.append({"id":id, "clip":clip, "beat":i+1, "ticks":5})
	var atlas := await _capture("atlas",Vector2i(ATLAS_COLS,8)*CELL,_plates.bind(frames))
	_validate(atlas,frames)
	await _capture("silhouettes", Vector2i(640,360), _silhouettes)
	for id in IDS:
		await _capture(id,Vector2i(1280,720),_meeting.bind(id))
		await _subframes(id)
	print("Fauna atlas: ", frames.size(), " poses rendered. ", "FAIL" if failed else "OK")
	quit(1 if failed else 0)

func _capture(label: String, size: Vector2i, callback: Callable) -> Image:
	port.size = size
	board.draw.connect(callback,CONNECT_ONE_SHOT)
	board.queue_redraw()
	port.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var plate := port.get_texture().get_image()
	_check(plate.save_png(DIR+label+".png") == OK,"cannot write "+label)
	return plate

func _subframes(id: String) -> void:
	# Compare every rendered tick of approach, contact and release. Use the
	# six-tick camp rhythm rather than the five-tick thumbnail sheet.
	var poses := []
	for tick in 91:
		poses.append({"id":id, "clip":"reunion", "beat":1.0+tick/6.0})
	port.size = Vector2i(ATLAS_COLS,12)*CELL
	board.draw.connect(_plates.bind(poses,6.0),CONNECT_ONE_SHOT)
	board.queue_redraw()
	port.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var image := port.get_texture().get_image()
	var previous: Image
	var peak := 0.0
	for tick in poses.size():
		var cell := image.get_region(Rect2i(_origin(tick),Vector2i.ONE*CELL))
		var safe := Rect2i(4,4,CELL-8,CELL-8)
		_check(safe.encloses(cell.get_used_rect()),"%s tick %d clips the margin"%[id,tick])
		if tick>=66:
			var palm := Vector2i(FOOT - Vector2(PALM_OFFSET[id])*SIZE)
			var touching := cell.get_region(Rect2i(palm-Vector2i(4,4),Vector2i(9,9)))
			_check(touching.get_used_rect().has_area(),"%s misses palm at tick %d"%[id,tick])
		if tick:
			var difference := _delta(cell,previous)
			peak = maxf(peak,difference)
			_check(difference < 0.12,"%s silhouette jumped at tick %d"%[id,tick])
		previous = cell
	print("%s largest single-tick silhouette change at camp: %.1f%%"%[id,peak*100])

func _delta(frame: Image, previous: Image) -> float:
	var difference := 0
	var area := 0
	for y in CELL:
		for x in CELL:
			var a := frame.get_pixel(x,y).a>0.5
			var b := previous.get_pixel(x,y).a>0.5
			area += int(a or b)
			difference += int(a!=b)
	return difference/float(maxi(area,1))

func _origin(i: int) -> Vector2i:
	return Vector2i(i%ATLAS_COLS, floori(i/float(ATLAS_COLS)))*CELL

func _plates(frames: Array, ticks_per_beat := 5.0) -> void:
	for i in frames.size():
		var key: Dictionary = frames[i]
		var at := Vector2(_origin(i))+FOOT
		animals.draw(board,key.id,at,SIZE,key.beat*ticks_per_beat/60.0,key.clip,-1 if key.clip=="reunion" else 1,key.beat)

func _meeting(id: String) -> void:
	var offset: Vector2 = PALM_OFFSET[id]
	for i in 16:
		var corner := Vector2((i%4)*320, floorf(i/4.0)*180)
		board.draw_rect(Rect2(corner,Vector2(319,179)),PAPER)
		board.draw_string(FONT,corner+Vector2(12,25),"%02d"%(i+1),0,-1,16,INK)
		var foot := corner+Vector2(96,158)
		var palm := foot+actors.palm(12)*2.25
		actors.lio(board,foot,139.5,i/12.0,"reunion",1,i+1)
		animals.draw(board,id,palm+offset*92.0,92,i/12.0,"reunion",-1,i+1)

func _silhouettes() -> void:
	board.draw_rect(Rect2(0,0,640,360),PAPER)
	for i in IDS.size():
		var id: String = IDS[i]
		var x := 110+210*i
		board.draw_string(FONT,Vector2(x-100,36),id.capitalize(),HORIZONTAL_ALIGNMENT_CENTER,200,20,INK)
		animals.draw(board,id,Vector2(x,196),140,0.25,"silhouette")
		animals.draw(board,id,Vector2(x-56,256),32,0.25,"silhouette")
		animals.draw(board,id,Vector2(x,256),32,0.25,"idle",-1)
		animals.print_at(board,id,Vector2(x+54,240),32,INK)
		board.draw_string(FONT,Vector2(x-100,304),"32 px · field marks",HORIZONTAL_ALIGNMENT_CENTER,200,16,INK)

func _check(value: bool, message: String) -> void:
	if not value:
		failed = true
		push_error(message)

func _validate(atlas: Image, frames: Array) -> void:
	var previous: Image
	var max_difference := 0.0
	var planted := {}
	for i in frames.size():
		var key: Dictionary = frames[i]
		var clip: String = key.id+"_"+key.clip
		var region := Rect2i(_origin(i),Vector2i.ONE*CELL)
		var frame := atlas.get_region(region)
		var ink := frame.get_used_rect()
		_check(ink.has_area() and Rect2i(4,4,CELL-8,CELL-8).encloses(ink),"%s frame %d crossed the gutter: %s"%[clip,key.beat,ink])
		_check(key.id in IDS and key.clip in CLIPS and key.beat in range(1,17) and key.ticks>0,"malformed exposure")
		if key.beat>=9:
			var palm := Vector2i(FOOT-Vector2(PALM_OFFSET[key.id])*SIZE)
			key["palm_px"] = [palm.x,palm.y]
			if key.beat>=12:
				var contact := frame.get_region(Rect2i(palm-Vector2i(4,4),Vector2i(9,9)))
				_check(contact.get_used_rect().has_area(),"no paw, thread or key at "+clip+" beat "+str(key.beat))
			if key.id!="purl":
				# At beat nine Knell finishes spreading his legs. Purl hovers.
				# Track the edge of each planted print at the floor in atlas pixels.
				var stamps := []
				for x in range(1,CELL):
					if frame.get_pixel(x,129).a<=0.5 and frame.get_pixel(x-1,129).a>0.5:
						stamps.append(x)
				if key.id=="sedge":
					stamps = stamps.slice(-1)
				if key.beat==9:
					planted[key.id] = stamps
				_check(stamps.size()==(1 if key.id=="sedge" else 4),"missing support: "+clip)
				for j in mini(stamps.size(),planted[key.id].size()):
					_check(absi(stamps[j]-planted[key.id][j])<=3, "foot drift >1 unit in "+clip)
				key["planted"] = true
		if key.beat>1:
			var ratio := _delta(frame,previous)
			max_difference = maxf(ratio,max_difference)
			_check(ratio < 0.5, "inspect large change: %s at %d"%[clip,key.beat])
		previous = frame
		key["cell"] = i
	var manifest := {"version":1, "columns":ATLAS_COLS, "cell_px":CELL, "margin_px":4, "pivot_px":[FOOT.x, FOOT.y], "pixels_per_unit":3, "hz":60, "frames":frames}
	var file := FileAccess.open(DIR+"atlas.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(manifest,"\t")+"\n")
	print("Largest silhouette change between reunion beats: %.1f%%" % [max_difference*100])
