extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sfx=false
	g.bgm.stop()
	var count=0
	for k in g.NAMES.size():
		if not g.weapon(k): continue
		count+=1
		var result=[]
		for crowd in [false,true]:
			seed(812)
			g.fresh(k,4)
			g.wave=6
			g.begin()
			g.queue.clear()
			g.beetle_times.clear()
			g.inv=30
			if crowd:
				for i in 18:
					g.spawn(1,g.hero+Vector2.from_angle(i*2.4)*(1.5+i*0.27))
			else:
				var boss=g.spawn(7,g.hero+Vector2(1.6,0))
				boss.cd=30
			for i in 60*12:
				if crowd and i%10==0: g.spawn(1,g.hero+Vector2.from_angle(i*0.198)*5.0)
				g.step_battle(1.0/60,Vector2.ZERO)
			assert(g.data.dmg>0,g.NAMES[k])
			result.append(roundi(g.data.dmg/12))
		print(k," ",g.NAMES[k]," ",g.shape(k).size()," ",result[0]," ",result[1])
	print("WEAPON PASS ",count)
	quit()
