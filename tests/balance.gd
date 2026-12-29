extends SceneTree

func _initialize():
	call_deferred("run")

func steer(g,old):
	var best=-INF
	var move=old
	for i in 8:
		var d=Vector2.from_angle(i*PI/4)
		var p=g.bound(g.hero+d*1.6,0.4)
		var q=g.bound(g.hero+d*3.1,0.4)
		var score=old.dot(d)*0.55-0.02*q.distance_squared_to(Vector2(12,8))+q.distance_to(g.hero)*0.55
		for e in g.enemies:
			if e.p.distance_squared_to(g.hero)>49: continue
			var a=e.p
			if e.warning>0 and not e.ring:
				a=Geometry2D.get_closest_point_to_segment(q,e.p,e.p+e.aim*6)
			var r=a.distance_to(p)-e.r
			score-=max(0.0,2.2-r)*2.0+max(0.0,2.7-a.distance_to(q))
			if r<1.0: score-=6
		for a in g.hazards:
			if (a.p+a.v*0.35).distance_to(p)<1.0: score-=10
		for bz in g.bomb_zones:
			if bz.p.distance_to(p)<bz.r+0.4: score-=14
		for ap in g.acid_pools:
			if ap.p.distance_to(p)<ap.r+0.3: score-=8
		for a in g.drops:
			if a.p.distance_to(p)<1.8: score+=3.5 if a.get("crate",false) else (2.5 if a.med else 0.38)
		if score>best:
			best=score
			move=d
	return move

func run():
	var g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.sfx=false
	g.bgm.stop()
	var adaptive="steer" in OS.get_cmdline_user_args()
	for seed_id in range(6 if adaptive else 12):
		seed(131+seed_id)
		g.fresh(g.START_WEAPONS[seed_id%g.START_WEAPONS.size()],seed_id%g.HEROES.size())
		var hp=[]
		var kills=[]
		var bpeaks=[]
		for wave in 10:
			g.begin()
			var way=0
			var move=Vector2.RIGHT
			var points=[Vector2(19,8),Vector2(15,13),Vector2(5,11),Vector2(6,4),Vector2(15,3)]
			for i in 60*g.TIME[wave]+2:
				if g.state!="field": break
				var dir=points[way]-g.hero
				if dir.length()<0.25: way=(way+1)%points.size()
				if adaptive:
					if i%10==0: move=steer(g,move)
					dir=move
				g.step_battle(1.0/60,dir)
			hp.append(g.hp)
			kills.append(g.data.kills)
			bpeaks.append(g.data.bullet_peak)
			if g.state=="end": break
			while g.state in ["crate","upgrade"]:
				if g.state=="crate": g.action(["crate_take"])
				elif g.state=="upgrade":
					var pick=0 if 0 in g.options else (g.Upgrade.ARMOR if g.Upgrade.ARMOR in g.options else g.options[0])
					g.action(["up",pick])
			var order=[1,2,3,4,0] if wave<2 else [0,1,3,4,2]
			for j in order:
				var a=g.offers[j]
				if a and g.gold>=a.price:
					g.quick(j)
					assert(g.valid()=="")
		print(seed_id," ",g.HEROES[g.hero_id].name,"+",g.NAMES[g.start]," -> ",g.result," W",g.wave+1," hp=",hp," bullets=",bpeaks)
	print("DONE")
	quit()
