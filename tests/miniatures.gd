extends SceneTree
## Sample the original rigs at double resolution, preserving the feet and the
## transparent margins for filtering. Pass -- --bake to replace the sheets.
const Sheet = preload("res://art/miniature.gd")
const SCALE := 2
var port := SubViewport.new()
var board := Node2D.new()
var rigs := preload("res://art/animals.gd").new()

func _initialize():
	run.call_deferred()

func run():
	root.add_child(port)
	port.transparent_bg = true
	port.add_child(board)
	port.size = Vector2i(Sheet.COLS, Sheet.POSES.size()*Sheet.FRAMES/Sheet.COLS)*Sheet.CELL*SCALE
	for index in Sheet.IDS.size():
		board.draw.connect(portraits.bind(index),CONNECT_ONE_SHOT)
		board.queue_redraw()
		port.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		var sheet := port.get_texture().get_image()
		sheet.resize(port.size.x/SCALE,port.size.y/SCALE,Image.INTERPOLATE_BILINEAR)
		var inset := Rect2i(2,2,Sheet.CELL-4,Sheet.CELL-4)
		for pose in Sheet.POSES:
			for n in Sheet.FRAMES:
				var cell := sheet.get_region(Rect2i(Sheet.region(pose,n)))
				var used := cell.get_used_rect()
				if not inset.encloses(used) or used.size.x<60:
					push_error("Clipped or missing %s %s %d %s"%[Sheet.IDS[index],pose,n,used])
					quit(1)
					return
		var file := Sheet.file(index)
		if "--bake" in OS.get_cmdline_user_args():
			if sheet.save_webp(file)!=OK:
				push_error("Cannot save "+file)
				quit(1)
				return
		elif not FileAccess.file_exists(file) or Image.load_from_file(file).get_size()!=sheet.get_size():
			push_error("Missing or stale dimensions for "+file)
			quit(1)
			return
		print(Sheet.IDS[index]," • 144 miniature poses inside the safe border")
	quit()

func portraits(index:int):
	for pose in Sheet.POSES:
		for n in Sheet.FRAMES:
			var foot := Sheet.region(pose,n).position+Sheet.FOOT
			# A single complete blink falls inside each pass, clear of the turn.
			var t:float = n/24.0+[1.85,2.85,1.05][index]
			rigs.draw(board,Sheet.IDS[index],foot*SCALE,Sheet.SIZE*SCALE,
				t,pose,-1 if index==2 else 1)
