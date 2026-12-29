extends SceneTree
func _initialize():
	var img=Image.create(1536,1536,false,Image.FORMAT_RGB8)
	img.fill(Color("f2f1ed"))
	var rows=["11","11/11","1111","111/100","1111/1110/1110","1111/1111/1111","111/010","101/111","110/011"]
	for i in 9:
		var a=rows[i].split("/")
		var u=432/max(a.size(),a[0].length())
		var p=Vector2i(i%3*512+256,i/3*512+256)-Vector2i(a[0].length()*u,a.size()*u)/2
		for y in a.size():
			for x in a[y].length():
				if a[y][x]=="1": img.fill_rect(Rect2i(p+Vector2i(x,y)*u,Vector2i(u,u)),Color("284356"))
	img.save_png("res://tests/bags.png")
	quit()
