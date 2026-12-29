extends SceneTree

var g
func _initialize():
	call_deferred("run")

func run():
	g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sfx=false
	g.bgm.stop()
	seed(245)
	var counts=[0,0,0,4,7,10,15,20,26,34]
	var all_dmg=[]
	var all_boss=[]
	for d in 3:
		var scheduled=[]
		var damage=[]
		for w in 10:
			g.fresh(0,0,d)
			g.wave=w
			g.begin()
			var expected=roundi(counts[w]*g.DIFFS[d].cnt)
			var total=0
			for n in g.swarm_counts(0): total+=n
			assert(g.queue.size()==total)
			assert(g.queue.filter(func(k):return k in g.ELITES).size()==expected)
			assert(g.elite_times.size()==expected)
			assert(g.bosses.size()==((2 if d==2 else 1) if w in [4,7,9] else 0))
			for k in g.elite_kinds(): assert(k in g.queue)
			for tick in g.TIME[w]*60:
				g.elapsed+=1.0/60
				g.groups(1.0/60)
			assert(g.elite_times.is_empty())
			assert(g.data.elite_spawned==expected)
			assert(g.enemies.filter(func(e):return e.k in g.ELITES).size()==expected)
			assert(g.enemies.size()<=g.enemy_limit())
			scheduled.append(g.data.elite_spawned)
			damage.append(g.enemy_dmg(1))
			var pre_dmg=roundi(g.ENEMY_DAMAGE[w]*g.DIFFS[d].dmg)+g.LATE_DAMAGE[d][w]
			var pre_acid=g.ACID_DAMAGE[w]+roundi(g.LATE_DAMAGE[d][w]*0.5)
			assert(g.enemy_dmg(1)<pre_dmg)
			assert(g.acid_damage()<pre_acid)
		all_dmg.append(damage)
		all_boss.append(g.enemy_dmg(7))
		print(d," crowded elite spawns ",scheduled," base damage ",damage," final boss ",g.enemy_dmg(7))
	for w in range(5,10):
		assert(all_dmg[0][w]<all_dmg[1][w] and all_dmg[1][w]<all_dmg[2][w])
	assert(all_boss[0]<all_boss[1] and all_boss[1]<all_boss[2])
	g.fresh(0,4)
	g.wave=6
	g.begin()
	g.inv=100
	for k in g.ELITES:
		g.enemies.clear()
		g.hazards.clear()
		g.bomb_zones.clear()
		var e=g.spawn(k,g.hero+Vector2(5,0))
		assert(e.maxh==140*g.ELITES[k].hp and g.bosses.is_empty())
		e.cd=0
		g.update_mobs(1.0/60)
		assert(e.warning>0)
		e.cold=0.4
		var time=e.warning
		for tick in 12: g.update_mobs(1.0/60)
		assert(e.warning==time)
		e.cold=0
		for tick in 50: g.update_mobs(1.0/60)
		match k:
			14: assert(e.dash>0)
			15: assert(g.hazards.size()==7)
			16: assert(g.hazards.size()==10)
			17: assert(g.bomb_zones.size()==2)
		g.damage(e,g.weapons[0],1e6)
		assert(g.crate_queue.is_empty() and g.data.elite==0)
		print(g.ELITES[k].title," health ",e.maxh," attack OK")
	assert(g.data.elite_kills==4 and g.data.kills==4)
	g.fresh(0,0)
	g.wave=9
	g.begin()
	var ram=g.spawn(14,g.hero+Vector2(6,0))
	g.elapsed=70
	assert(ram.maxh==6000 and g.spawn(14,g.hero+Vector2(4,0)).maxh==9360)
	g.damage(ram,g.weapons[0],1e6)
	g.step_battle(1.0/60,Vector2.ZERO)
	assert(g.state=="field" and g.boss.h==52000)
	g.boss.h=0
	g.step_battle(1.0/60,Vector2.ZERO)
	assert(g.state=="end" and g.result=="击破巨兽")
	print("SWARM ELITES PASS")
	quit()
