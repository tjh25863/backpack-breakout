extends SceneTree

func _initialize():
	var rules=load("res://src/rules.gd").new()
	var guide=Image.create(1536,1152,false,Image.FORMAT_RGB8)
	guide.fill(Color("f2f1ed"))
	var ids=[46,47,56,57,58,62,63,60,64,49,52,61]
	for i in ids.size():
		var k=ids[i]
		var b=rules.bounds(k)
		var u=312/max(b.x,b.y)
		var p=Vector2i(i%4*384+192,i/4*384+192)-b*u/2
		for cell in rules.shape(k):
			guide.fill_rect(Rect2i(p+cell*u,Vector2i(u,u)),Color("284356"))
	guide.save_png("res://tests/forge_guide.png")
	rules.free()
	quit()
