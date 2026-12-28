extends SceneTree
## Rasterize the desktop icon from the same ink layers used in the field.
func _init():
	run.call_deferred()

func run():
	var surface = SubViewport.new()
	surface.transparent_bg = true
	surface.size = Vector2i(256,256)
	root.add_child(surface)
	var card = Node2D.new()
	surface.add_child(card)
	card.draw.connect(func():
		card.draw_circle(Vector2(128,128),124,Color("0f2a3f"),true,-1,true)
		card.draw_circle(Vector2(128,128),117,Color("efc475"),true,-1,true)
		card.draw_circle(Vector2(128,128),112,Color("0f2a3f"),true,-1,true)
		card.draw_circle(Vector2(128,128),105,Color("a0c49b"),true,-1,true)
		card.draw_circle(Vector2(128,128),90,Color("f9de9f"),true,-1,true)
		var actor = preload("res://art/animals.gd").new()
		actor.draw(card,"sedge",Vector2(126,214),193,0.0))
	surface.render_target_update_mode=SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var error = surface.get_texture().get_image().save_png("res://assets/field.png")
	quit(error)
