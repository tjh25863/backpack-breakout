extends SceneTree
func _initialize():
	var img=Image.create(1536,1536,false,Image.FORMAT_RGB8)
	img.fill(Color("f2f1ed"))
	var rows=["111/010","11","101/111","11/01","111/010/010","111","10/11","111/100","110/011","11","1111","11/11","10/11","11","1111","111/100"]
	var elite="elite" in OS.get_cmdline_user_args()
	if elite: rows=["111/010","111/010","11","101/111","11/01","111/010/010","111","10/11","110/011","11","1111","11/11","111/100","11/11","1111/1110/1110","1111/1111/1111"]
	for i in 16:
		var a=rows[i].split("/")
		var u=304/max(a.size(),a[0].length())
		var p=Vector2i(i%4*384+192,i/4*384+192)-Vector2i(a[0].length()*u,a.size()*u)/2
		for y in a.size():
			for x in a[y].length():
				if a[y][x]=="1": img.fill_rect(Rect2i(p+Vector2i(x,y)*u,Vector2i(u,u)),Color("284356"))
	img.save_png("res://tests/elite_guide.png" if elite else "res://tests/shape_guide.png")
	quit()
