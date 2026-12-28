extends SceneTree
## Regenerate preproduction studies independently of the live rigs' atlases.

const Studies = preload("res://tests/cast_models.gd")
const DIR := "res://production/models/"


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Use a display driver for these reference sheets.")
		quit(1)
		return
	_paint.call_deferred()


func _paint() -> void:
	var viewport := SubViewport.new()
	var board := Node2D.new()
	var studies := Studies.new()
	root.add_child(viewport)
	viewport.add_child(board)
	viewport.size = Vector2i(1920,1120)
	for id in ["lio","orra","companions"]:
		board.draw.connect(studies.draw.bind(board,id),CONNECT_ONE_SHOT)
		board.queue_redraw()
		viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw
		var image := viewport.get_texture().get_image()
		if image.save_png(DIR + id + ".png") != OK:
			push_error("Cannot write study for " + id)
			quit(1)
			return
		print("Drawn ", id, " at ", image.get_size())
	quit()
