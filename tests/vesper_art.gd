extends SceneTree
## Inspect Vesper as an animated drawing and in silhouette at game scale.
## Only the editable rig is shipped. Sheets and measurements are production art.
const V = preload("res://art/cast/vesper.gd")
const Game = preload("res://rules/game.gd")
const FONT = preload("res://assets/fonts/AlegreyaSans-Medium.ttf")
const DIR := "res://production/vesper/"
const TICKS := {"idle":60,"quill":108,"rain":87,"chime":87,"open":138,"hurt":12,"close":42,"defeat":144}
const EVENTS := {"quill":[54,78,102],"rain":[54],"chime":[60],"open":[0],"close":[0]}
const CELL := Vector2i(244,202)
const FEET := Vector2i(140,188)
const SCALE := 3
const COLUMNS := 5
const ROWS := 5
const GUTTER := 4
var keeper := V.new()
var viewport := SubViewport.new()
var board := Node2D.new()
var errors := 0
var worst := 0.0
var peak := ""
var baseline := Image.new()

func _initialize():
	if DisplayServer.get_name()=="headless":
		push_error("Use a live display for the portrait sheets")
		quit(1)
		return
	root.add_child(viewport)
	viewport.transparent_bg=true
	viewport.add_child(board)
	make.call_deferred()

func check(ok:bool,label:String):
	if not ok:
		errors+=1
		if errors<10:
			push_error(label)

func validate_cues():
	var game := Game.new()
	game.s.boss=1
	check(Game.QUILL_ORIGIN==Vector2(550,310)+V.THROAT,"Quill socket no longer aligns with Vesper")
	for extra in [0,30]:
		game.s.longer = extra>0
		var score=game.score()
		for b in score.cycle:
			var p := V.phase(b,extra)
			check(p[1]>=0 and p[1]<=1,"Invalid pose time")
			check((p[0]=="open")== (score.start<=b and b<score.end),"Bell vulnerability mismatch")
			if b in score.pins:
				check(p[0]=="quill" and is_equal_approx(p[1]*108.0,float(b-extra)),"Quill windup mismatch")
			if b==score.drop:
				check(p[0]=="rain" and is_equal_approx(p[1]*87.0,54.0),"Rain anticipation mismatch")
			if b==score.crease:
				check(p[0]=="chime" and is_equal_approx(p[1]*87.0,60.0),"Chime anticipation mismatch")
	# Interruption poses and all normal transitions return to the same joints.
	var order=["quill","rain","chime","open","hurt","open","close","idle","quill"]
	for i in range(1,order.size()):
		var a:=V.joints(order[i-1],.713,1.0)
		var b:=V.joints(order[i],.713,0.0)
		for part in a:
			check(is_same_approx(a[part],b[part]),"%s to %s %s seam"%[order[i-1],order[i],part])

func is_same_approx(a,b)->bool:
	if a is Vector2: return a.is_equal_approx(b)
	return is_equal_approx(a,b)

func make():
	validate_cues()
	var sheet := []
	var all := []
	for pose in V.POSES:
		var events:Array=EVENTS.get(pose,[])
		var start=0
		var duration:int=TICKS[pose]
		for tick in duration:
			var f := {"pose":pose,"tick":tick,"t":tick/60.0,"progress":tick/float(duration)}
			all.append(f)
			if tick%6==0 or tick in events:
				if tick: sheet[-1].hold=tick-start
				start=tick
				sheet.append(f.duplicate())
				if tick in events: sheet[-1].cue=pose
		sheet[-1].hold=duration-start
	var files=[]
	for i in range(0,sheet.size(),ROWS*COLUMNS):
		var list=sheet.slice(i,i+ROWS*COLUMNS)
		var name="vesper_%02d.png"%(files.size()+1)
		var size=CELL*Vector2i(COLUMNS,ROWS)*SCALE
		var img:Image=await render(size,plates.bind(list,COLUMNS,SCALE))
		check(img.save_png(DIR+name)==OK,"Cannot write "+name)
		for index in list.size():
			var f:Dictionary=list[index]
			var tile:Image=img.get_region(Rect2i(origin(index,COLUMNS)*SCALE,CELL*SCALE))
			var rect=tile.get_used_rect()
			check(Rect2i(Vector2i.ZERO,tile.get_size()).grow(-GUTTER).encloses(rect),"Atlas clipping %s %d"%[f.pose,f.tick])
			check(f.hold>0,"Zero hold")
			var j:=V.joints(f.pose,f.t,f.progress)
			f.bell=[snappedf(j.bell.x,.001),snappedf(j.bell.y,.001)]
			f.rect=[rect.position.x,rect.position.y,rect.size.x,rect.size.y]
			f.erase("t")
			f.erase("progress")
		files.append({"file":name,"frames":list})
	var manifest={"version":1,"hz":60,"pixels_per_unit":SCALE,"gutter_px":GUTTER,"columns":COLUMNS,
		"cell":[CELL.x*SCALE,CELL.y*SCALE],"pivot":[FEET.x*SCALE,FEET.y*SCALE],
		"origin":"Bell and quill measured in game units from planted talons","quill":[V.THROAT.x,V.THROAT.y],
		"source":"art/cast/vesper.gd","light":"upper left","pages":files}
	var file:=FileAccess.open(DIR+"manifest.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(manifest).replace('{"bell":','\n{"bell":')+"\n")
	file.close()
	for i in range(0,all.size(),72):
		var list=all.slice(i,i+72)
		var img:Image=await render(CELL*Vector2i(9,8),plates.bind(list,9,1))
		inspect(img,list)
	var proof:Image=await render(Vector2i(1728,2048),contact)
	check(proof.save_png(DIR+"contact.png")==OK,"Contact sheet could not be written")
	print("Vesper • %d rendered ticks, %d atlas cells, peak silhouette change %.1f%% (%s), %d failures" %
		[all.size(),sheet.size(),worst*100,peak,errors])
	quit(int(errors>0))

func origin(i:int,cols:int)->Vector2i:
	return Vector2i(i%cols,floori(i/float(cols)))*CELL

func render(size:Vector2i,paint:Callable)->Image:
	viewport.size=size
	board.draw.connect(paint,CONNECT_ONE_SHOT)
	board.queue_redraw()
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	return viewport.get_texture().get_image()

func plates(list:Array,cols:int,scale:int):
	for i in list.size():
		var f:Dictionary=list[i]
		var p=(origin(i,cols)+FEET)*scale
		keeper.draw(board,Vector2(p),170*scale,f.t,f.pose,f.progress)

func inspect(img:Image,list:Array):
	for i in list.size():
		var f:Dictionary=list[i]
		var tile:=img.get_region(Rect2i(origin(i,9),CELL))
		var rect:=tile.get_used_rect()
		var label="%s %d"%[f.pose,f.tick]
		check(rect.end.y<=FEET.y+2,"Pierces floor at "+label+" "+str(rect))
		check(rect.end.x<=FEET.x+90,"Exceeds right edge at "+label+" "+str(rect))
		for x in [-18,18]:
			check(tile.get_pixelv(FEET+Vector2i(x-4,-2)).a>.5,"Floating talon at "+label)
		var socket:Vector2=V.joints(f.pose,f.t,f.progress).bell
		check(Rect2(-16,-94,32,94).has_point(socket),"Bell leaves collision area at "+label)
		if f.tick>0:
			var changed:=0
			var area:=0
			for y in range(0,CELL.y,2):
				for x in range(0,CELL.x,2):
					var a:=tile.get_pixel(x,y).a>.5
					var b:=baseline.get_pixel(x,y).a>.5
					changed+=int(a!=b)
					area+=int(a or b)
			var delta:=changed/float(maxi(area,1))
			if delta>worst:
				worst=delta
				peak=label
			check(delta<.16,"Silhouette pop at "+label)
		baseline=tile

func contact():
	var ticks=[[0,12,24,36,48,59],[0,42,54,78,102,107],[0,20,38,54,66,86],
		[0,28,49,60,72,86],[0,28,54,78,106,137],[0,2,4,6,8,11],[0,8,16,24,32,41],
		[0,21,49,77,110,143]]
	for row in V.POSES.size():
		var pose:String=V.POSES[row]
		for col in 6:
			var tick:int=ticks[row][col]
			var start:=Vector2(col*288,row*256)
			var p:=start+Vector2(163,213)
			var lit:bool=tick in EVENTS.get(pose,[])
			board.draw_rect(Rect2(start,Vector2(288,256)),V.SLATE if lit else V.CLOTH)
			board.draw_line(start+Vector2(9,214),start+Vector2(279,214),V.BRASS,1.1,true)
			keeper.draw(board,p,190,tick/60.0,pose,tick/float(TICKS[pose]))
			var label="%s    %03d"%[pose.capitalize(),tick]
			board.draw_string(FONT,start+Vector2(0,242),label,HORIZONTAL_ALIGNMENT_CENTER,288,20,V.SUN if lit else V.CHALK)
