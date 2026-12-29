extends SceneTree

var g

func _initialize():
	call_deferred("run")

func equip(k):
	g.fresh(k,4)
	g.wave=6
	g.begin()
	g.queue.clear()
	g.beetle_times.clear()

func foe(x,y=0):
	return g.spawn(1,g.hero+Vector2(x,y))

func run():
	g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sfx=false
	g.bgm.stop()
	equip(0)
	var first=foe(1)
	first.h=1
	var second=foe(2)
	var third=foe(3)
	g.attack(g.weapons[0],[first])
	for i in 25: g.projectiles(1.0/60)
	assert(first.h==0 and second.h<second.maxh and third.h==third.maxh)
	equip(5)
	first=foe(1)
	second=foe(2)
	third=foe(3)
	g.attack(g.weapons[0],[first])
	for i in 25: g.projectiles(1.0/60)
	assert(first.cold>0 and second.cold>0 and third.cold==0)
	equip(22)
	g.attack(g.weapons[0],[foe(3)])
	assert(g.bullets.size()==2)
	equip(19)
	first=foe(1)
	second=foe(2)
	third=foe(3)
	g.attack(g.weapons[0],g.target(g.weapons[0]))
	assert(is_equal_approx(first.maxh-first.h,2*(second.maxh-second.h)) and third.h==second.h)
	equip(3)
	first=foe(2)
	g.attack(g.weapons[0],[first])
	var hit=first.maxh-first.h
	g.attack(g.weapons[0],[first])
	assert(is_equal_approx(first.maxh-first.h,3*hit))
	equip(40)
	first=foe(2)
	g.attack(g.weapons[0],[first])
	assert(is_equal_approx(first.maxh-first.h,2.5*g.weapons[0].power))
	g.fresh(0,4)
	g.items[1].pos+=Vector2i.RIGHT
	g.items.append(g.create(10,g.START_POS))
	g.begin()
	assert(g.weapons[0].far_bonus==30)
	first=foe(3)
	second=foe(4)
	g.damage(first,g.weapons[0],2.0)
	g.damage(second,g.weapons[0],2.0)
	assert(is_equal_approx(first.maxh-first.h,2.0) and is_equal_approx(second.maxh-second.h,2.6))
	var odd=[]
	for k in g.BAG_IDS:
		if g.shape(k).size()!=g.bounds(k).x*g.bounds(k).y: odd.append(k)
	assert(odd==[43,44])
	g.fresh(0)
	g.items=[g.create(43,Vector2i.ZERO),g.create(0,Vector2i.ZERO)]
	g.begin()
	var w=g.weapons[0]
	w.wait=1.0
	for n in 4: g.activate(w,"attack")
	g.resolve_links()
	assert(is_equal_approx(w.wait,0.3))
	for n in 4: g.activate(w,"attack")
	g.resolve_links()
	assert(is_equal_approx(w.wait,0.3))
	g.elapsed=0.71
	for n in 4: g.activate(w,"attack")
	g.resolve_links()
	assert(is_zero_approx(w.wait))
	g.items=[g.create(43,Vector2i.ZERO),g.create(43,Vector2i(3,0)),g.create(0,Vector2i.ZERO),g.create(0,Vector2i(3,0))]
	g.begin()
	for bow in g.weapons:
		bow.wait=1.0
		for n in 4: g.activate(bow,"attack")
	g.resolve_links()
	for bow in g.weapons: assert(is_equal_approx(bow.wait,0.3))
	print("ITEM EFFECTS PASS")
	quit()
