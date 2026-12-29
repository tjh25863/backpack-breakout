extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	seed(73)
	var g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.sfx=false
	g.bgm.stop()
	g.fresh(0)
	for k in g.NAMES.size():
		var a=g.create(k,Vector2i(1,1))
		assert(g.shape(k).size()>0)
		if g.weapon(k): assert(g.stats(a).cd>0)
		for r in 4:
			assert(g.shape(k,r).size()==g.shape(k,0).size())
			for c in g.shape(k,r):
				assert(Rect2i(Vector2i.ZERO,g.bounds(k,r)).has_point(c))
	for i in g.PAIRS.size():
		var w=g.create(g.PAIRS[i][0],Vector2i(0,0))
		var a=g.create(g.PAIRS[i][1],Vector2i(0,1))
		var oven=g.create(28,Vector2i(0,0))
		var ext=g.create(29,Vector2i(0,3))
		g.items=[oven,ext,g.create(29,Vector2i(4,0)),w,a]
		if not g.weapon(w.k): g.items.append(g.create(49,Vector2i(7,2)))
		var found=false
		for r in 4:
			a.rot=r
			for y in 3:
				for x in 4:
					a.pos=Vector2i(x,y)
					if g.valid()=="" and g.pairs() and g.pairs()[0].oven:
						found=true
						break
				if found: break
			if found: break
		assert(found,"No valid furnace placement for "+g.NAMES[g.PRODUCT[i]])
		assert(g.planned().size()==1)
		assert(g.backpack_matches(w.k).any(func(m):return m.product==g.PRODUCT[i] and m.available>0))
		assert(g.backpack_matches(a.k).any(func(m):return m.product==g.PRODUCT[i] and m.available>0))
		var t=g.planned()[0]
		assert(t.k==g.PRODUCT[i])
		g.state="shop"
		assert(g.valid()=="")
		assert(t.oven and not t.oven.used)
		var n=g.items.size()
		var before=g.cells(w)
		g.combine(t)
		assert(oven.used and g.items.size()==n-1)
		assert(w.k==g.PRODUCT[i] and before==g.cells(w) and g.valid()=="")
	print(g.PRODUCT.size()," recipes and furnaces OK")
	# Check shop inflation & reroll scaling across waves
	g.fresh(0,0)
	g.wave=1
	var p1=g.shop_price(0)
	var r1=g.reroll_price()
	g.wave=8
	var p8=g.shop_price(0)
	var r8=g.reroll_price()
	assert(p8>p1 and r1==0 and r8>=0)
	g.roll=1
	assert(g.reroll_price()>2)
	print("Wave inflation & scaling reroll OK: p1=",p1," p8=",p8," r8_second=",g.reroll_price())
	# Check 8x9 board boundary
	g.items=[]
	for y in 9:
		for x in 2:
			if y==8 and x==1: continue
			g.items.append(g.create(26,Vector2i(4*x,y)))
	assert(g.possible(26) and not g.possible(44))
	g.gold=30
	g.offers[0]={k=26,price=6,base_price=6,held=false}
	g.quick(0)
	assert(g.at(Vector2i(7,8),true) and not g.possible(24))
	for i in 71: g.items.append(g.create(8,Vector2i(i%8,i/8)))
	g.offers[0]={k=9,price=3,base_price=3,held=false}
	g.quick(0)
	assert(g.at(Vector2i(7,8)).k==9)
	for bad in [Vector2i(8,8),Vector2i(7,9),Vector2i(-1,0),Vector2i(0,-1)]:
		assert(not g.fits(g.items[-1],bad,0))
	print("8 x 9 board and quick placement in cell 72 OK")
	# Check star bonuses, hero traits, tag sets, and 0.22s invincibility frames
	g.fresh(0,0)
	for o in g.items: o.pos=Vector2i.ONE
	g.items.append(g.create(8,Vector2i(3,2)))
	g.items.append(g.create(1,Vector2i(4,1)))
	g.items[-1].rot=1
	assert(is_equal_approx(g.stats(g.items[1]).power,g.base_power(0)*1.18))
	g.items[2].lock=true
	assert(g.planned().is_empty())
	g.items[2].lock=false
	g.items[3].k=5
	assert(g.valid()=="")
	assert(g.planned().size()==1 and g.pairs().size()==2)
	g.shop_click(["pair",g.pairs()[1]],false)
	assert(g.planned()[0].k==22)
	g.items[2].pos=g.POCKET
	assert(g.planned().is_empty())
	# Short i-frames check
	g.begin()
	g.hurt(5)
	assert(is_equal_approx(g.inv,0.24))
	print("Short 0.24s i-frames and star/recipe checks OK")
	# Check all 6 heroes x 6 starting weapons initialize cleanly
	for hi in g.HEROES.size():
		for wk in g.START_WEAPONS:
			g.fresh(wk,hi)
			assert(g.valid()=="")
	print("36 hero x weapon openings OK")
	# Check 10 waves full simulation including wave 5/8 elites, wave 10 boss, crates, and new enemies
	g.fresh(0,4)
	for wave in 10:
		assert(g.wave==wave)
		g.items=[g.create(29,Vector2i(0,0)),g.create(25,Vector2i(4,0)),g.create(25,Vector2i(4,2))]
		var loadout=[[0,1,46,48,49,51,52,53],[16,19,21,47,54,57,58,60],[56,59,61,62,63,64,40,42]][wave%3]
		for k in loadout:
			var piece=g.create(k,g.POCKET,0)
			for j in g.BOARD.get_area():
				var p=Vector2i(j%g.BOARD.size.x,j/g.BOARD.size.x)
				if g.fits(piece,p,0):
					piece.pos=p
					g.items.append(piece)
					break
		g.begin()
		for i in range(60*g.TIME[wave]+20):
			if g.state!="field": break
			g.hp=10000
			g.step_battle(1.0/60,Vector2.from_angle(i*0.012))
		print("wave ",wave+1," ",g.state," kills=",g.data.kills," peak_bullets=",g.data.bullet_peak," reactions=",g.data.fire+g.data.arc+g.data.ice+g.data.steam+g.data.super_c+g.data.melt)
		while g.state in ["crate","upgrade"]:
			if g.state=="crate": g.action(["crate_sell"])
			elif g.state=="upgrade": g.action(["up",g.options[0]])
	assert(g.state=="end")
	g.fresh(0,0)
	g.begin()
	g.hp=0
	g.step_battle(0.01,Vector2.ZERO)
	assert(g.result=="突围失败")
	print("PASS")
	quit()
