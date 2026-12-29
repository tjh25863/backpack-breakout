extends SceneTree

var g

func _initialize():
	call_deferred("run")

func setup(k):
	g.fresh(k,4)
	g.begin()
	g.queue.clear()
	g.beetle_times.clear()
	return g.weapons[0]

func dummy(x=2.0,y=0.0):
	var e=g.spawn(5,g.hero+Vector2(x,y))
	e.h=10000.0
	e.maxh=e.h
	return e

func check(e,expected):
	assert(abs(10000.0-e.h-expected)<0.001,"expected %s actual %s"%[expected,10000.0-e.h])

func put(k,x,y,rot=0):
	var o=g.create(k,g.START_POS+Vector2i(x,y))
	o.rot=rot
	g.items.append(o)
	return o

func run():
	g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sfx=false
	g.bgm.stop()
	seed(842)
	for band in [35,45,60,65,100]:
		for test in [[0,0],[band,band],[band+1,band+0.75],[2*band,band*1.75],[3*band,band*2.25]]:
			assert(g.scaled_bonus(test[0],band)==test[1])
	g.fresh(0,4)
	var bow=g.items[1]
	put(8,0,1,1)
	put(8,2,1,1)
	put(8,3,0)
	assert(g.valid()=="")
	assert(g.stats(bow).raw_spd==90)
	g.upgrade_totals[g.Upgrade.MOVE]=100
	g.upgrade_totals[g.Upgrade.CRIT]=125
	g.begin()
	assert(g.hero_stats().move==83.75 and g.hero_stats().crit==100)
	assert(is_equal_approx(g.speed,4.5*1.8375))
	for i in 30:
		g.roll_upgrades()
		assert(g.Upgrade.CRIT not in g.options)
	g.fresh(0,4)
	bow=g.items[1]
	put(10,0,1,3)
	put(10,2,1,3)
	put(10,3,0,2)
	assert(g.valid()=="")
	assert(g.stats(bow).reach_pct==93.75 and g.stats(bow).far_bonus==90)
	g.fresh(1,4)
	var wall=g.items[1]
	wall.pos.y+=1
	put(11,0,0)
	put(11,1,0)
	put(11,0,2)
	put(11,1,2)
	put(55,2,2) # Wall star +15% in addition to four flasks.
	assert(g.valid()=="")
	var ws=g.stats(wall)
	assert(ws.raw_area==155 and ws.area_pct==126.25)
	print("Curves, crit, repeated springs, lenses and flasks OK")
	g.fresh(1,4)
	g.offers[0]={held=true,k=0,price=6,base_price=6}
	for i in 8:
		put(55,i%4,1+i/4)
		assert(g.valid()=="")
		assert(g.shop_discount()==[15,30,42.5,53.75,63.75,71.25,78.75,80][i])
	assert(g.shop_price(0)==1 and g.shop_price(28)==3)
	g.refill()
	assert(g.offers[0].price==6)
	for o in g.offers.slice(1):
		assert(o.price>=1 and o.base_price==g.shop_price(o.k))
	print("Discount 80%, integer prices and held price OK")
	var w=setup(17)
	var a=dummy()
	var b=dummy(3)
	b.cold=1
	g.zones.append({fire=true,p=g.hero+Vector2.RIGHT,v=Vector2.UP,t=3.0,w=w})
	g.shoot(w,a)
	for i in 20: g.projectiles(1.0/60)
	check(a,w.power*1.5)
	check(b,w.power*3.5)
	assert(g.data.melt==1 and g.data.fire==1 and b.cold==0)
	w=setup(2)
	a=dummy()
	b=dummy(3)
	a.wet=1
	b.wet=1
	var dry=dummy(2,1)
	g.crit_rate=1.0
	w.nail=7
	g.empower=2
	g.attack(w,[a,b,dry])
	var crit=(w.power+9)*1.65
	check(a,crit)
	check(b,crit)
	check(dry,0)
	assert(g.data.crits==1 and g.data.arc==1)
	w=setup(2)
	a=dummy()
	b=dummy(3)
	a.cold=1
	g.attack(w,[a,b])
	check(a,w.power*1.6)
	check(b,w.power*0.5)
	assert(a.breach==3 and b.breach==3 and a.cold==1 and g.data.super_c==1)
	g.damage(b,w,10)
	check(b,w.power*0.5+12)
	w=setup(4)
	a=dummy(w.reach-0.2)
	b=dummy(w.reach+0.5)
	a.cold=1
	g.attack(w,[a])
	check(a,w.power*2)
	check(b,w.power*0.85)
	assert(a.cold==0 and g.data.ice==1)
	w=setup(113)
	a=dummy()
	b=dummy(4.7)
	g.attack(w,[a])
	check(a,w.power*1.65)
	check(b,w.power*0.65)
	assert(b.cold==0 and b.steam_until==1.8 and g.data.steam==1)
	g.trigger_steam(a.p,w,w.power)
	check(b,w.power*0.65)
	g.elapsed=0.51
	g.trigger_steam(a.p,w,w.power)
	check(b,w.power*1.30)
	w=setup(1)
	a=dummy()
	a.wet=1
	g.crit_rate=1.0
	g.fire_hit(a,w,10)
	check(a,16.5*1.65)
	assert(g.data.steam==1 and a.cold==0 and a.wet==0 and g.data.crits==1)
	print("All 6 reactions, penetration, inherited crit, steam and breach OK")
	for d in 3:
		g.fresh(0,0,d)
		for i in 10:
			g.wave=i
			var base=[2,2,3,4,5,7,10,13,16,19][i]
			var adjustment=[[0,0,0,0,0,-1,-1,-2,-3,-3],[0,0,0,0,0,1,1,1,2,2],[0,0,0,0,0,1,2,2,3,3]][d][i]
			var acid_raw=[2,2,3,3,4,5,6,7,8,9][i]+roundi(adjustment*0.5)
			assert(g.acid_damage()==g.scaled_enemy_damage(acid_raw))
			assert(g.acid_damage()<acid_raw if acid_raw>1 else g.acid_damage()==1)
			for k in [1,3,8,9,10,11]:
				var extra=(2 if i>=6 else 1) if k in [9,10] else 0
				var raw=roundi((base+extra)*g.diff_info().dmg)+adjustment
				assert(g.enemy_dmg(k)==g.scaled_enemy_damage(raw))
				assert(g.enemy_dmg(k)<raw if raw>1 else g.enemy_dmg(k)==1)
			if i in [4,7,9]:
				var id={4:6,7:13,9:7}[i]
				var raw_b=roundi({4:6,7:15,9:21}[i]*g.diff_info().dmg)+adjustment
				assert(g.enemy_dmg(id)==g.scaled_enemy_damage(raw_b))
				assert(g.enemy_dmg(id)<raw_b)
	print("Waves 1-10 all difficulties OK")
	print("REACTIONS PASS")
	quit()
