extends SceneTree
## Render an atlas of the five new keepers, then verify silhouettes, sockets
## and arena margins at full simulation cadence. Use -- --bake for proof files.
const Cast = preload("res://art/cast/bestiary.gd")
const POSES := ["idle","charge","strike","open","hurt","defeat"]
const DURATIONS := [72,39,24,114,12,144]
const DIR := "res://production/bestiary/"
const CELL := Vector2i(264,228)
const FEET := Vector2i(154,214)
const SMALL := 1
const PRINT := 2
const GUTTER := 4
const FONT := preload("res://assets/fonts/AlegreyaSans-Medium.ttf")
const SAMPLE := [.57,.96,.41,.45,.32,.94]
var cast := Cast.new()
var viewport := SubViewport.new()
var board := Node2D.new()
var failures := 0
var cells := 0
var bake := false

func _initialize():
	if DisplayServer.get_name()=="headless":
		push_error("A display is required for the bestiary atlas.")
		quit(1)
		return
	bake = "--bake" in OS.get_cmdline_user_args()
	root.add_child(viewport)
	viewport.transparent_bg = true
	viewport.add_child(board)
	run.call_deferred()


func check(ok:bool, error:String):
	if ok: return
	if failures<15: push_error(error)
	failures += 1


func run():
	if bake:
		DirAccess.make_dir_recursive_absolute(DIR)
	var atlas := []
	for i in Cast.NAMES.size():
		atlas.append(await inspect(i+2))
	if bake:
		var manifest := {"hz":60,"scale":PRINT,"cell":[CELL.x*PRINT,CELL.y*PRINT],
			"origin":[FEET.x*PRINT,FEET.y*PRINT],"gutter":GUTTER,"columns":4,
			"anchor":"floor center","weak_spot":[0,-55],"light":"upper left",
			"source":"art/cast/bestiary.gd","atlases":atlas}
		var file = FileAccess.open(DIR+"manifest.json",FileAccess.WRITE)
		file.store_string(JSON.stringify(manifest,"  ")+"\n")
		file.close()
		var proof := await render(Vector2i(6,5)*CELL,contact)
		check(proof.save_png(DIR+"contact.png")==OK,"Could not save lineup")
	print("Bestiary • %d simulated poses, 120 inspection cells, %d failures" % [cells,failures])
	quit(int(failures>0))


func inspect(boss:int) -> Dictionary:
	var label:String = Cast.NAMES[boss-2]
	var captures := []
	var film := []
	var t := 0
	for i in POSES.size():
		var start := 0
		var n:int = DURATIONS[i]
		for j in n:
			var f := {"pose":POSES[i],"tick":j,"time":t/60.0,"progress":j/float(n)}
			film.append(f)
			if j in [0,roundi(n*.25),roundi(n*.5),n-1]:
				if j: captures[-1].hold = j-start
				start = j
				captures.append(f.duplicate())
			t += 1
		captures[-1].hold = n-start
	var peak := 0.0
	var peak_at := ""
	var total := Rect2i()
	var prev:Image
	for i in range(0,film.size(),48):
		var batch := film.slice(i,i+48)
		var image := await render(CELL*Vector2i(8,6),sheet.bind(batch,boss,8,SMALL))
		for j in batch.size():
			var f:Dictionary = batch[j]
			var tile := image.get_region(Rect2i(pos(j,8),CELL))
			var rect := tile.get_used_rect()
			total = rect if total.size==Vector2i.ZERO else total.merge(rect)
			var id := "%s %s %d" % [label,f.pose,f.tick]
			check(rect.end.y<=FEET.y+2,id+" crosses floor "+str(rect))
			check(rect.end.x<=FEET.x+90,id+" cuts right edge "+str(rect))
			check(rect.position.x>=GUTTER and rect.position.y>=GUTTER,id+" clips atlas "+str(rect))
			check(rect.size.y>94 and rect.size.x>93,id+" missing silhouette")
			var center := tile.get_pixelv(FEET-Vector2i(0,55))
			check(center.a>.9,id+" missing breastplate")
			if f.pose in ["open","hurt"]:
				check(center.g>.75 and center.b>.5,id+" aim point not lit")
			if boss in [3,4]:
				var foot := Vector2i(56 if boss==3 else 37,-3)
				check(tile.get_pixelv(FEET+foot).a>.5,id+" lost foot contact")
			if f.tick>0:
				var delta := difference(tile,prev)
				if delta>peak:
					peak=delta
					peak_at=id
				check(delta<.16,id+" large silhouette change "+str(delta))
			prev = tile
			cells += 1
	print("%s area %s, peak %.1f%% at %s" % [label,total,peak*100,peak_at])
	var img := await render(CELL*Vector2i(4,6)*PRINT,sheet.bind(captures,boss,4,PRINT))
	for i in captures.size():
		var tile := img.get_region(Rect2i(pos(i,4)*PRINT,CELL*PRINT))
		var r := tile.get_used_rect()
		var f:Dictionary = captures[i]
		check(Rect2i(Vector2i.ZERO,CELL*PRINT).grow(-GUTTER).encloses(r),label+" sheet clip "+str(i))
		check(f.hold>0,label+" missing exposure "+str(i))
		f.bounds = [r.position.x,r.position.y,r.size.x,r.size.y]
		if f.tick==0 and f.pose in ["strike","hurt","open","defeat"]: f.cue=f.pose
	var filename := label.to_lower()+".png"
	if bake: check(img.save_png(DIR+filename)==OK,"Could not save "+filename)
	return {"file":filename,"index":boss,"name":label,"frames":captures}


func difference(tile:Image,prev:Image) -> float:
	var changed := 0
	var area := 0
	for y in range(0,CELL.y,3):
		for x in range(0,CELL.x,3):
			var a := tile.get_pixel(x,y).a>.5
			var b := prev.get_pixel(x,y).a>.5
			changed += int(a!=b)
			area += int(a or b)
	return changed/float(maxi(1,area))


func pos(i:int,cols:int) -> Vector2i:
	return Vector2i(i%cols,floori(i/float(cols)))*CELL


func render(size:Vector2i,callback:Callable) -> Image:
	viewport.size=size
	board.draw.connect(callback,CONNECT_ONE_SHOT)
	board.queue_redraw()
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	return viewport.get_texture().get_image()


func sheet(frames:Array,boss:int,cols:int,mult:int):
	for i in frames.size():
		var f:Dictionary = frames[i]
		cast.draw(board,boss,Vector2(pos(i,cols)+FEET)*mult,170*mult,f.time,f.pose,f.progress)


func contact():
	for i in Cast.NAMES.size():
		for j in POSES.size():
			var p := Vector2(CELL*Vector2i(j,i))
			var feet := p+Vector2(149,193)
			board.draw_rect(Rect2(p,Vector2(CELL)),Color("1c3d51") if j%2 else Color("102e45"))
			board.draw_line(p+Vector2(8,194),p+Vector2(256,194),Color("e3a64b"),1,true)
			cast.draw(board,i+2,feet,155,i+j*.61,POSES[j],SAMPLE[j])
			board.draw_string(FONT,p+Vector2(0,216),"%02d   %s   /   %s" % [i+3,Cast.NAMES[i],POSES[j]],
				HORIZONTAL_ALIGNMENT_CENTER,CELL.x,17,Color("ebf2da"))
