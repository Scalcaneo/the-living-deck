extends SceneTree
## Offline art production. Runtime always draws the editable actors directly.
## Run with a display driver so the renderer actually produces the plates.

const Actors = preload("res://art/actors.gd")
const Motion = Actors.Motion
const Press = Actors.Press
const Spec = preload("res://tests/cast.gd")
const LETTER = preload("res://assets/fonts/AlegreyaSans-Medium.ttf")
const DIR := "res://production/cast/"
const PAPER := Actors.CHALK
const DEEP := Actors.CLOTH
const SEPIA := Actors.AUBURN
const EXPORT := {
	"lio": {"pivot": Vector2i(138,222), "cell": Vector2i(276,240), "grid": Vector2i(10,8)},
	"orra": {"pivot": Vector2i(306,540), "cell": Vector2i(552,564), "grid": Vector2i(6,6)},
}
const SCALE := 3
const MARGIN := 4
var viewport := SubViewport.new()
var paper := Node2D.new()
var actor := Actors.new()
var failed := false
var pages := []
var previous: Image
var review := []
var previous_clip := ""
var masks := {}
var last_pivot := Vector2i.ZERO
const POSES := {
	"lio_idle":[1], "lio_dash":[1,2,3,5,6], "lio_act":[1,4,8],
	"lio_reunion":[1,4,8,12,16], "lio_hurt":[1],
	"orra_delay":[7], "orra_breath":[12], "orra_crease":[14],
	"orra_slam":[1], "orra_defeat":[1,8,16,25],
}


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("A display driver is required. Use tests/cast.gd for headless checks.")
		quit(1)
		return
	root.add_child(viewport)
	viewport.transparent_bg = true
	viewport.add_child(paper)
	_generate.call_deferred()


func _generate() -> void:
	for id in EXPORT:
		var settings: Dictionary = EXPORT[id]
		var frames := _keys(id)
		var limit: int = settings.grid.x * settings.grid.y
		for index in range(0,frames.size(),limit):
			var cells := frames.slice(index,index + limit)
			var filename := "%s_%02d.png" % [id,1 + floori(index / float(limit))]
			var size: Vector2i = settings.cell * settings.grid
			var pixels := await _capture(filename,size,_atlas.bind(id,cells))
			_measure(pixels,id,cells)
			pages.append({"file":filename,"actor":id,"columns":settings.grid.x,
				"cell_px":[settings.cell.x,settings.cell.y],"frames":cells})
		var sheet := Vector2i(1920,1080) if id == "lio" else Vector2i(2280,2028)
		await _capture(id + "_contact.png",sheet,_contact.bind(id,frames,sheet))
	await _capture("inspection.png",Vector2i(1600,960),_inspection)
	await _capture("onion.png",Vector2i(1520,820),_onion)
	await _capture("silhouette.png",Vector2i(640,360),_silhouette)
	_write_manifest()
	print("Rendered %d actor atlas pages. %d large silhouette changes for review." % [pages.size(),review.size()])
	print("Actor atlas borders, contacts, timing and hand sockets: ", "FAIL" if failed else "OK")
	quit(int(failed))


func _write_manifest() -> void:
	var file := FileAccess.open(DIR + "manifest.json", FileAccess.WRITE)
	var manifest := {
		"version": 1, "hz": 60, "pixels_per_unit": SCALE, "margin_px": MARGIN,
		"light_direction": "upper left", "source_layers":Spec.FILES,
		"units": "Sockets are relative to planted pivot in game coordinates. Rectangles are pixel bounds.",
		"reference_score": {
			"cycle":[0,540], "orra_open":[300,480], "crease":246, "pins":[60,87,114], "delayed":156,
			"lio_hurtbox":[-8,-32,16,32], "orra_hurtbox":[-16,-94,32,94],
			"caution":"Reference exposures only. Simulation and assists own events and collisions.",
		},
		"pages":pages, "review":review,
	}
	# One exposure per line makes inspection and small revisions practical.
	var encoded := JSON.stringify(manifest).replace('{"beat":','\n{"beat":').replace('{"actor":','\n{"actor":')
	_check(JSON.parse_string(encoded) != null, "Manifest is not valid JSON")
	file.store_string(encoded + "\n")


func _pair(p: Vector2) -> Array:
	return [snappedf(p.x,0.001),snappedf(p.y,0.001)]


func _keys(id: String) -> Array:
	var clips := Motion.CLIPS if id == "lio" else Press.BEATS
	var frames := []
	for pose in clips:
		var tick := 0
		var count: int = clips[pose].size() if id == "lio" else clips[pose]
		for i in count:
			var duration: int
			var tag := ""
			var sockets: Dictionary
			if id == "lio":
				var k: Array = clips[pose][i] if pose != "run" else Motion.run_key(tick / 60.0)
				duration = k[0]
				var near := Vector2(k[13],k[14]) + (Vector2(0,5) if pose == "dash" else Vector2.ZERO)
				sockets = {"far_hand":[k[11],k[12]],"near_hand":_pair(near),
					"far_boot":[k[5],k[6]],"near_boot":[k[8],k[9]],"pelvis":[k[1],k[2]]}
				if pose == "reunion" and i >= 8:
					tag = "palm_contact"
				elif pose == "act" and i == 0:
					tag = "charcoal_release"
				elif pose == "dash":
					tag = "slide"
			else:
				duration = floori((i+1)*Spec.ORRA_TICKS[pose]/float(count)) - tick
				var j := Press.joints(pose,tick/60.0,i/float(count-1))
				sockets = {"far_hand":_pair(j.lower),"near_hand":_pair(j.upper),
					"heron":_pair(j.head),"plate":_pair(j.shift + Vector2(-3,-62))}
				if pose == "delay" and j.split > 0.95:
					tag = "held_pin"
				elif pose == "defeat" and j.latch == 1:
					tag = "unlatched"
				elif pose == "open":
					tag = "plate_open"
			frames.append({"clip":pose,"beat":i+1,"tick":tick,"ticks":duration,"sockets":sockets,"event":tag})
			tick += duration
	return frames


func _capture(filename: String, size: Vector2i, draw: Callable) -> Image:
	viewport.size = size
	paper.draw.connect(draw,CONNECT_ONE_SHOT)
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	paper.queue_redraw()
	await RenderingServer.frame_post_draw
	var pixels := viewport.get_texture().get_image()
	_check(pixels.save_png(DIR + filename) == OK,"Unable to save " + filename)
	return pixels


func _cell(i: int, cols: int) -> Vector2i:
	return Vector2i(i % cols,floori(i / float(cols)))


func _actor(id: String, k: Dictionary, foot: Vector2, height: float) -> void:
	if id == "lio":
		actor.lio(paper,foot,height,k.tick/60.0,k.clip,1,k.beat)
	else:
		var progress: float = (k.beat - 1) / float(Press.BEATS[k.clip] - 1)
		actor.orra(paper,foot,height,k.tick/60.0,k.clip,progress)


func _atlas(id: String, frames: Array) -> void:
	var settings: Dictionary = EXPORT[id]
	for i in frames.size():
		var foot: Vector2i = _cell(i,settings.grid.x) * settings.cell + settings.pivot
		_actor(id,frames[i],foot,(62 if id == "lio" else 160) * SCALE)


func _contact(id: String, frames: Array, size: Vector2i) -> void:
	var columns := 10 if id == "lio" else 12
	var rows := ceili(frames.size()/float(columns))
	var cell := Vector2(size) / Vector2(columns,rows)
	paper.draw_rect(Rect2(Vector2.ZERO,Vector2(size)),PAPER)
	for i in frames.size():
		var key: Dictionary = frames[i]
		var origin := Vector2(_cell(i,columns)) * cell
		var pivot := origin + Vector2(cell.x * (0.48 if id == "lio" else 0.58),cell.y-6)
		paper.draw_rect(Rect2(origin+Vector2.ONE,cell-Vector2(2,2)),Color("f8f5d7") if i%2 else Color("f1edce"))
		var label := "%02d  %s   ·   %dt" % [key.beat,key.clip,key.ticks]
		paper.draw_string(LETTER,origin+Vector2(8,17),label,0,-1,15,SEPIA if key.beat==1 else DEEP)
		_actor(id,key,pivot,100 if id == "lio" else 115)


func _check(condition: bool, details: String) -> void:
	if not condition:
		push_error(details)
		failed = true


func _measure(atlas: Image, id: String, frames: Array) -> void:
	var settings: Dictionary = EXPORT[id]
	var pivot: Vector2i = settings.pivot
	var size: Vector2i = settings.cell
	var safe := Rect2i(Vector2i.ONE * MARGIN,size - Vector2i.ONE * MARGIN * 2)
	for i in frames.size():
		var origin: Vector2i = _cell(i,settings.grid.x) * size
		var frame := atlas.get_region(Rect2i(origin,size))
		var bounds := frame.get_used_rect()
		var k: Dictionary = frames[i]
		var key: String = id + "_" + k.clip
		var label := "%s pose %d" % [key,k.beat]
		_check(bounds.has_area() and safe.encloses(bounds),"%s overran gutter %s" % [label,bounds])
		_check(k.ticks > 0 and k.beat > 0, "Invalid exposure " + label)
		if id == "orra":
			_check(bounds.end.y <= pivot.y + SCALE, "Press clipping through floor " + label)
		for socket in ["far_hand","near_hand"]:
			var local: Array = k.sockets[socket]
			var point := pivot + Vector2i(Vector2(local[0],local[1]) * SCALE)
			var square := Rect2i(point - Vector2i(3,3),Vector2i(7,7))
			_check(safe.encloses(square) and frame.get_region(square).get_used_rect().has_area(),
				"Detached " + socket + " in " + label)
		k["rect_px"] = [origin.x,origin.y,size.x,size.y]
		k["pivot_px"] = [pivot.x,pivot.y]
		if key == previous_clip:
			_check(pivot.distance_to(last_pivot) <= SCALE, "Pivot change in " + label)
		last_pivot = pivot
		if k.beat in POSES.get(key,[]):
			masks[key+str(k.beat)] = ImageTexture.create_from_image(frame)
		var small: Image = frame.duplicate()
		small.resize(size.x/SCALE,size.y/SCALE,Image.INTERPOLATE_BILINEAR)
		if key == previous_clip:
			var union := 0
			var changes := 0
			for y in small.get_height():
				for x in small.get_width():
					var a := small.get_pixel(x,y).a >= 0.5
					var b := previous.get_pixel(x,y).a >= 0.5
					union += int(a or b)
					changes += int(a != b)
			var delta := changes / float(maxi(1,union))
			if delta > 0.5:
				review.append({"key":label,"silhouette_delta":snappedf(delta,0.001)})
				print("Review ", label, " silhouette delta ",snappedf(delta,0.001))
		previous = small
		previous_clip = key


func _caption(text: String, x: float, y: float) -> void:
	paper.draw_string(LETTER,Vector2(x,y),text,0,-1,24,DEEP)


func _inspection() -> void:
	paper.draw_rect(Rect2(0,0,1600,960),PAPER)
	_caption("01   /   Scale & contact     ·     floor, hurtboxes & casting lane",28,40)
	paper.draw_line(Vector2(25,390),Vector2(775,390),DEEP,2)
	var player := Vector2(190,390)
	var orra := Vector2(590,390)
	actor.orra(paper,orra,320,1.0,"open",0.2)
	actor.lio(paper,player,124,0.0,"act")
	for rect in [Rect2(player-Vector2(16,64),Vector2(32,64)),Rect2(orra-Vector2(32,188),Vector2(64,188))]:
		paper.draw_rect(rect,Color("cd53564a"))
		paper.draw_rect(rect,Actors.MADDER,false,2)
	paper.draw_dashed_line(player-Vector2(0,48),orra-Vector2(0,48),Actors.MADDER,2,8)
	_caption("02   /   Acting     ·     recoil, relief, fear & trust",826,40)
	for i in 6:
		var origin := Vector2(920 + i%3 * 246,241 + floori(i/3.0)*190)
		var pose: String = ["act","relief","hurt","defeat","run","reunion"][i]
		actor.lio(paper,origin,167,0.13,pose,-1 if i in [1,4] else 1,14,0.5)
	_caption("03   /   Alignment     ·     crouch, impact & release",28,502)
	actor.orra(paper,Vector2(195,880),317,1.1,"crease",1)
	actor.orra(paper,Vector2(529,880),317,0.1,"slam",0)
	actor.orra(paper,Vector2(851,880),317,2.2,"defeat",1)
	_caption("04   /   Hands     ·     charcoal & offered palm",1090,502)
	actor.lio(paper,Vector2(1150,880),230,0.0,"act")
	actor.lio(paper,Vector2(1390,880),260,0.0,"reunion",1,12)
	paper.draw_circle(Vector2(1390,880) + actor.palm(12) * 260/62.0,14,Actors.MADDER,false,2)


func _layer(name: String, pivot: Vector2, scale: float, alpha := 1.0) -> void:
	var id := "lio" if name.begins_with("lio") else "orra"
	var settings: Dictionary = EXPORT[id]
	var corner := pivot - Vector2(settings.pivot) * scale / SCALE
	var size := Vector2(settings.cell) * scale / SCALE
	paper.draw_texture_rect(masks[name],Rect2(corner,size),false,Color(0,0,0,alpha))


func _silhouette() -> void:
	paper.draw_rect(Rect2(0,0,640,360),Color.WHITE)
	var row := ["lio_idle1","lio_act1","lio_dash3","lio_hurt1","lio_reunion16"]
	for i in row.size():
		_layer(row[i],Vector2(84+i*118,116),1.0)
	var bosses := ["orra_breath12","orra_delay7","orra_slam1","orra_defeat25"]
	for i in bosses.size():
		_layer(bosses[i],Vector2(95+i*154,321),1.0)


func _onion() -> void:
	paper.draw_rect(Rect2(0,0,1520,820),PAPER)
	_caption("Lio    /    Dash    ·    load, slide & recovery",34,49)
	_caption("Lio    /    Throw    ·    reach & rewind",540,49)
	_caption("Lio    /    Reunion    ·    approach & contact",1010,49)
	_caption("Orra    /    Crease    ·    breath, crouch & impact",34,456)
	_caption("Orra    /    Unfasten    ·    two grips & release",770,456)
	for y in [339,772]:
		paper.draw_line(Vector2(34,y),Vector2(1486,y),SEPIA,1)
	for i in 3:
		_layer(["lio_dash1","lio_dash2","lio_dash3"][i],Vector2(150,339),3,0.15+i*0.18)
		_layer(["lio_dash3","lio_dash5","lio_dash6"][i],Vector2(358,339),3,0.15+i*0.18)
		_layer(["lio_act8","lio_act4","lio_act1"][i],Vector2(734,339),4,0.15+i*0.18)
		_layer(["lio_reunion1","lio_reunion4","lio_reunion12"][i],Vector2(1190,339),4,0.15+i*0.18)
		_layer(["orra_breath12","orra_crease14","orra_slam1"][i],Vector2(384,772),1.7,0.15+i*0.18)
	for i in 4:
		_layer(["orra_defeat1","orra_defeat8","orra_defeat16","orra_defeat25"][i],Vector2(1138,772),1.7,0.14+i*0.12)
