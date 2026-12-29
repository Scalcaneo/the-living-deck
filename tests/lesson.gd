extends SceneTree
const Page = preload("res://rules/lesson.gd")

func _init():
	var page = Page.new()
	page.begin()
	for i in 100: page.play({"use":true})
	assert(page.s.lesson==Page.WALK and not page.s.borrowed)
	for i in 75: page.play({"right":true})
	assert(page.can_borrow())
	page.play({"use":true})
	assert(page.s.launch and page.s.borrowed and page.s.vy<0 and page.s.ink==0)
	var save = var_to_bytes(page.s)
	var back = Page.new()
	back.s = bytes_to_var(save)
	for i in 65:
		page.play({})
		back.play({})
	assert(page.s==back.s and page.s.lesson==Page.THROW)
	for i in 121: page.play({"act":true})
	assert(page.s.hits==3 and page.s.ink==1 and page.s.lesson==Page.NET)
	page.play({"use":true})
	assert(page.s.ink==1)
	page.play({"next":true})
	page.play({"next":true,"use":true})
	assert(page.s.ink==1 and page.s.selected==2)
	page.play({"prev":true})
	page.play({"use":true})
	assert(page.s.net>0 and page.s.ink==0 and page.s.lesson==Page.JUMP)
	for i in 135: page.play({})
	assert(page.s.misses==1 and page.s.hearts==4)
	for i in 200:
		var close = not page.s.shots.is_empty() and page.s.shots[0].x-page.s.x<52
		page.play({"jump":close})
		if page.s.lesson==Page.READY: break
	assert(page.s.lesson==Page.READY and page.play({"use":true}))
	print("PASS • walk, free leap, reload in flight, three marks, catch and retry a missed jump")
	quit()
