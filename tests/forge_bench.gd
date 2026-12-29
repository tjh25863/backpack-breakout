extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.sfx=false
	g.bgm.stop()
	var builds=[[16,17,42,18,22,21],[39,41,59,58,64,60],[61,61,49,54,42,57],[19,20,22,40,23,38]]
	if g.PRODUCT.size()>22: builds+=[[77,78,79,80,81,82],[65,66,67,68,69,70],[71,72,73,74,81,82],[83,84,75,76,70,71],[85,86,87,88,89,90],[88,89,90,91,92,94]]
	for build in builds:
		var scores=[]
		for wv in [6,8]:
			seed(774+wv)
			g.fresh(0,0)
			g.wave=wv
			g.items=[]
			for i in 6: g.items.append(g.create(29,Vector2i(4*(i%2),3*(i/2))))
			for i in build.size(): g.items.append(g.create(build[i],Vector2i(4*(i%2),3*(i/2))))
			assert(g.valid()=="")
			g.upgrade_totals=[24,42,25,15,15,0,3]
			g.begin()
			for i in 60*24:
				g.hp=1000
				g.step_battle(1.0/60,Vector2.from_angle(i*0.014))
			scores.append("W%d kills %d/%d DPS %d heat %d charge %d"%[wv+1,g.data.kills,g.data.spawned,roundi(g.data.dmg/24.0),g.heat,g.empower])
		print(build," ",scores)
	print("BENCH PASS")
	quit()

