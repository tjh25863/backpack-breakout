extends SceneTree

func _initialize():
	var rules=load("res://src/rules.gd").new()
	draw_sheet(rules,range(65,77),"branches")
	draw_sheet(rules,range(77,85),"masterwork")
	draw_sheet(rules,range(85,88),"relics",3,512,420)
	draw_sheet(rules,range(88,96),"fusion")
	draw_sheet(rules,range(96,112),"charms")
	draw_sheet(rules,range(112,120),"duals")
	draw_sheet(rules,range(120,128),"satchel")
	rules.free()
	quit()

func draw_sheet(rules,ids,file,cols=4,unit=384,span=312):
	var guide=Image.create(unit*cols,unit*(ids.size()/cols),false,Image.FORMAT_RGB8)
	guide.fill(Color("f2f1ed"))
	for i in ids.size():
		var k=ids[i]
		var b=rules.bounds(k)
		var u=span/max(b.x,b.y)
		var p=Vector2i(i%cols*unit+unit/2,i/cols*unit+unit/2)-b*u/2
		for cell in rules.shape(k):
			guide.fill_rect(Rect2i(p+cell*u,Vector2i(u,u)),Color("284356"))
	guide.save_png("res://tests/"+file+"_guide.png")
