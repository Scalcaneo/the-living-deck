extends SceneTree

func _init():
	var host = preload("res://main.tscn").instantiate()
	host.process_keys({"right":true})
	assert(host.s.stops == [2,3,5])
	host.process_keys({"jump":true})
	assert(host.s.phase=="route")
	host.process_keys({"jump":true})
	assert(host.s.stop==1)
	host.process_keys({"act":true})
	assert(host.s.phase=="camp" and host.s.ink==3)
	host.process_keys({"down":true,"right":true})
	assert(host.s.choice.purl=="guard")
	host.process_keys({"use":true})
	for i in 480:
		var move = {"act":true,"jump":i==0,"use":i==110}
		if i<46:
			move.left = true
		elif i==46:
			move.right = true
		host.process_keys(move)
	assert(host.s.pinned==1)
	host.process_keys({"pause":true})
	for i in 100:
		host.process_keys({})
	assert(host.s.t==480)
	host.process_keys({"pause":true})
	for i in 540:
		host.process_keys({"next":i==150,"use":i==194,"right":i>=320 and i<332})
	assert(host.s.pinned==-1 and host.s.hp < 15)
	for i in 4000:
		if host.s.phase=="lost":
			break
		host.process_keys({})
	assert(host.s.phase=="lost")
	host.process_keys({"use":true})
	assert(host.s.choice.purl=="guard" and host.s.ink==3)
	print("PASS • step, resolve, learn, shoot, pause, return, lose, camp")
	host.free()
	quit()
