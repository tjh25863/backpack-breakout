extends SceneTree
var g
func _initialize():
	call_deferred("run")
func start(k,h=0):
	g.fresh(k,h)
	g.wave=8
	g.begin()
	g.queue.clear()
	g.beetle_times.clear()
func run():
	g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.sfx=false
	g.bgm.stop()
	seed(34)
	start(0)
	g.hp-=5
	g.gained=11
	g.drops.append({p=g.hero,med=false})
	g.step_battle(0.01,Vector2.ZERO)
	assert(g.shield==2 and g.hp==g.life-4)
	g.fresh(0,1)
	g.items[2].pos=Vector2i(0,3)
	g.items[1].pos=Vector2i(1,3)
	g.items.append(g.create(120,Vector2i(1,4)))
	assert(g.valid()=="")
	g.begin()
	assert(g.cross_count==1 and is_equal_approx(g.weapons[0].power,g.base_power(0)*1.12))
	assert(g.shield==3)
	start(4,2)
	g.weapons[0].wait=0.9
	g.hurt(3)
	assert(is_equal_approx(g.weapons[0].wait,0.45) and g.shield==2)
	start(0,3)
	g.spawn(5,g.hero+Vector2.RIGHT*3)
	for j in 5:
		g.weapons[0].wait=0
		g.step_battle(0.01,Vector2.ZERO)
	assert(g.bullets.size()==6 and g.hero_procs==1)
	g.fresh(0,4)
	g.state="shop"
	for j in 3:
		var k=[8,12,10][j]
		var a=g.create(k,g.START_POS+Vector2i(3,0))
		g.items.append(a)
		var t=g.planned()[0]
		assert(g.forge_ready(t))
		g.action(["forge",t])
		g.action("make")
		assert(g.items[1].k==[16,77,85][j] and g.alchemy_used)
		g.items.append(g.create(8,g.START_POS+Vector2i(3,0)))
		if g.pairs(): assert(not g.forge_ready(g.pairs()[0]))
		g.items.pop_back()
		g.begin()
		g.finish("")
		g.state="shop"
		assert(not g.alchemy_used)
	assert(g.hero_stats().dmg==12 and g.tally.crafted==3)
	g.fresh(0,5)
	g.gold=40
	assert(g.hero_stats().crit==30)
	g.gold=1
	assert(g.hero_stats().crit==10)
	print("6 hero mechanics & three-step crafting OK")
	g.fresh(0)
	for i in 4:
		g.items.append(g.create(120,Vector2i(i,0)))
		g.begin()
		assert(g.shield==3*(i+1))
	g.items[-1].pos=g.POCKET
	g.items[-2].pos=g.POCKET
	g.begin()
	assert(g.shield==6)
	g.fresh(59,2)
	g.items.append(g.create(126,g.START_POS+Vector2i(2,0)))
	g.begin()
	assert(g.shield==8)
	var target=g.spawn(5,g.hero+Vector2.RIGHT)
	target.h=99999
	for j in 100: g.attack(g.weapons[0],[target])
	assert(g.shield==208)
	g.hurt(100)
	assert(g.hp==g.life and g.shield==111)
	g.begin()
	assert(g.shield==8)
	print("Shield pouch, 208 shield, absorption and reset OK")
	var seen={}
	var tags={}
	for i in g.PAIRS.size():
		var parts=g.PAIRS[i].duplicate()
		parts.sort()
		assert(not seen.has(str(parts)))
		seen[str(parts)]=true
		var k=g.PRODUCT[i]
		var tag=g.recipe_tag(k)
		tags[tag]=tags.get(tag,0)+1
		assert(g.shape(k)==g.shape(g.PAIRS[i][0]))
		if not g.weapon(k): continue
		start(k)
		var w=g.weapons[0]
		for j in 8:
			var enemy=g.spawn(5,g.hero+Vector2.from_angle(TAU*j/8)*1.4)
			enemy.h=30000
			enemy.wet=1.0
		for j in 8:
			g.attack(w,g.target(w))
			for n in 20: g.projectiles(0.016)
			g.step_battle(0.016,Vector2.ZERO)
		assert(g.data.dmg>0 or w.base==1,"No hit "+g.NAMES[k])
		if w.base==1: assert(g.zones.size()>0)
	print("All crafted weapons tested ",tags)
	assert(tags["双配件"]==24 and tags["双武器"]==12 and tags["三锻"]==3 and tags["二锻"]==8)
	for k in g.SHOP_ACCESSORIES:
		assert(g.PAIRS.any(func(pair):return k in pair and not g.weapon(pair[0])))
	for k in [33,40,32,41]:
		start(k)
		for j in 8: g.spawn(5,g.hero+Vector2.from_angle(TAU*j/8)*1.4)
		g.attack(g.weapons[0],g.target(g.weapons[0]))
		assert(g.enemies.filter(func(e):return e.h<e.maxh).size()=={32:2,40:4}.get(k,8))
	for k in g.NAMES.size():
		for rot in 4:
			var o=g.create(k,Vector2i(2,2))
			o.rot=rot
			for row in g.star_rows(o,{}):
				for pt in row.points: assert(pt not in g.cells(o),g.NAMES[k])
	print("All accessory materials covered, circular hits, star rotations OK")
	print("PASS")
	quit()
