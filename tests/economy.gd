extends SceneTree

var g

func _initialize():
	call_deferred("run")

func put(k,x,y):
	var item=g.create(k,g.START_POS+Vector2i(x,y))
	assert(g.fits(item,item.pos,0))
	g.items.append(item)
	return item

func run():
	g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.sfx=false
	g.bgm.stop()
	seed(265)
	g.fresh(0)
	var seen={}
	for i in 300:
		g.roll_upgrades()
		assert(g.options.size()==3 and g.options[0]!=g.options[1] and g.options[1]!=g.options[2] and g.options[0]!=g.options[2])
		for opt in g.options: seen[g.UP_NAMES[opt]]=true
	assert(seen.size()==7 and not seen.has("拾取范围") and seen.has("收获"))
	for tier in 4:
		g.fresh(0)
		g.options=[g.Upgrade.HARVEST]
		g.option_grades=[tier]
		g.apply_upgrade(g.Upgrade.HARVEST)
		assert(g.hero_stats().harvest==[12,20,30,45][tier] and g.hero_stats().pickup==1.5)
		put(34,3,2)
		assert(g.hero_stats().pickup==2.5)
	g.fresh(0)
	g.begin()
	g.gained=15
	g.finish("")
	assert(g.gold==9 and g.gold_credit==700 and g.xp==15)
	g.upgrade_totals[g.Upgrade.HARVEST]=20
	g.begin()
	g.gained=40
	g.finish("")
	assert(g.gold==23 and g.gold_credit==700 and g.last_summary.traded==6)
	g.begin()
	g.gained=1
	g.finish("")
	assert(g.gold==32 and g.gold_credit==20)
	g.fresh(0)
	assert(g.gold_credit==0)
	for w in 9:
		g.begin()
		var before=g.gold
		g.finish("")
		assert(g.gold-before==[8,8,8,7,6,5,4,3,2][w])
	g.begin()
	var final_gold=g.gold
	g.gained=120
	g.finish("坚守成功")
	assert(g.gold==final_gold and not g.last_summary)
	print("7 upgrades, harvest tiers, fractional payout and base income OK")
	g.fresh(0,5)
	var pig=put(50,3,0)
	var clover=put(36,3,1)
	clover.lock=true # Keep the separate harvest and threat effects during settlement.
	assert(g.hero_stats().harvest==12)
	clover.rot=1
	assert(g.hero_stats().harvest==0)
	clover.rot=0
	var watch=put(37,3,2)
	g.wave=7
	g.begin()
	assert(g.wave_stats.bonus_gold==7 and g.wave_stats.extra_enemies==8 and g.wave_stats.extra_health==8)
	var increased=g.queue.size()
	assert(is_equal_approx(g.spawn(1,g.hero).maxh,260*1.08) and g.boss.maxh==11500)
	g.gained=100
	g.data.elite=20
	g.finish("")
	assert(g.last_summary.traded==14 and g.gold==44)
	pig.pos=g.POCKET
	watch.pos=g.POCKET
	g.wave=7
	g.begin()
	assert(g.queue.size()<increased and g.wave_stats.extra_enemies==0 and g.wave_stats.extra_health==0)
	assert(g.wave_stats.harvest==0 and g.wave_stats.bonus_gold==4)
	g.fresh(0)
	put(50,3,0)
	put(104,3,1)
	put(37,0,2)
	put(103,3,2)
	assert(g.hero_stats().extra_enemies==20 and g.hero_stats().extra_health==18)
	assert(g.hero_stats().bonus_gold==8)
	g.fresh(0)
	var lucky=put(95,1,2)
	put(49,0,2)
	assert(g.hero_stats().harvest==0)
	put(49,2,2)
	assert(g.hero_stats().harvest==25 and g.hero_stats().bonus_gold==3)
	print("Risk stacking, pocket removal, rotation and harvest stars OK")
	var singles=0
	for k in g.NAMES.size():
		var coords=[]
		for row in g.star_rows(g.create(k,Vector2i.ZERO),{}):
			assert(row.points.size()>=row.rule[5])
			for p in row.points:
				assert(not p in coords)
				coords.append(p)
		if coords.size()==1: singles+=1
	assert(singles>=10)
	print("Single-slot items ",singles)
	for d in 3:
		for w in 10:
			g.fresh(0,0,d)
			g.wave=w
			g.begin()
			var old=0
			for n in g.COUNT[w]: old+=roundi(n*g.DIFFS[d].cnt)
			if w<5:
				var prior=0
				for n in g.COUNT[w]: prior+=roundi(n*g.DIFFS[d].cnt*0.92)
				assert(g.queue.size()==roundi(prior*0.90))
			elif w==5: assert(g.queue.size()==old)
			else: assert(g.queue.size()>old)
			var enemy=g.spawn(1,g.hero)
			assert(is_equal_approx(enemy.maxh,[5,10,15,26,44,72,140,260,460,750][w]*g.DIFFS[d].hp))
			var n_beetles=[1,1,2,2,2,3,3,2,3,2][w]+(1 if d>0 and w>=2 else 0)
			assert(g.beetle_times.size()==n_beetles)
			if w in [4,7,9]:
				var expected={4:2200,7:11500,9:52000}[w]*[1.0,1.50,1.35][d]
				assert(g.boss.maxh==roundi(expected))
				print("Boss ",d," W",w+1," ",g.boss.maxh)
			if w==9:
				var previous=enemy.maxh
				enemy.h-=3
				for seconds in [15,30,45,60,75]:
					g.elapsed=float(seconds)
					var current=g.spawn(1,g.hero)
					assert(current.maxh>previous and is_equal_approx(current.maxh,(750+6*seconds)*g.DIFFS[d].hp))
					assert(enemy.h==enemy.maxh-3 and g.spawn(12,g.hero).maxh==750*2.6*g.DIFFS[d].hp)
					previous=current.maxh
			if d==0: print("Wave ",w+1," queue ",old," -> ",g.queue.size()," hp ",enemy.maxh)
	print("ECONOMY PASS")
	quit()
