extends SceneTree

var g

func _initialize():
	call_deferred("run")

func setup(k,bonus):
	g.fresh(k,4)
	g.upgrade_totals[g.Upgrade.SPEED]=bonus
	g.begin()
	g.queue.clear()
	g.beetle_times.clear()
	g.inv=100

func dummy():
	var target=g.spawn(5,g.hero+Vector2.RIGHT*3)
	target.h=1e7
	target.maxh=target.h
	return target

func run():
	g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.sfx=false
	g.bgm.stop()
	for sample in [[0,0],[99,99],[100,100],[101,100.75],[120,115],[150,137.5],[199,174.25],[200,175],[201,175.5],[300,225],[500,325]]:
		var raw=sample[0]
		var effective=sample[1]
		assert(is_equal_approx(g.effective_speed(raw),float(effective)))
		setup(0,raw)
		assert(g.hero_stats().spd==effective)
		var w=g.weapons[0]
		assert(is_equal_approx(w.cd,0.75/(1.0+effective*0.01)))
		dummy()
		for i in 600: g.step_battle(1.0/60,Vector2.ZERO)
		assert(abs(g.data.shots-10.0/w.cd)<=1.0)
		print("Raw ",raw," effective ",w.spd," interval ",w.cd," shots ",g.data.shots)
	g.fresh(0,3)
	g.upgrade_totals[g.Upgrade.SPEED]=175
	var bow=g.items[1]
	g.items.append(g.create(37,g.START_POS+Vector2i(0,2)))
	g.items.append(g.create(8,g.START_POS+Vector2i(3,0)))
	assert(g.valid()=="")
	var hs=g.hero_stats()
	assert(hs.raw_spd==185 and hs.spd==163.75)
	var item=g.stats(bow)
	assert(item.raw_spd==227 and item.spd==188.5)
	g.options=[g.Upgrade.SPEED]
	g.option_grades=[3]
	g.apply_upgrade(g.Upgrade.SPEED)
	assert(g.hero_stats().spd==178.5 and g.stats(bow).spd==199.5)
	setup(0,300)
	g.heat=40
	dummy()
	for i in 600: g.step_battle(1.0/60,Vector2.ZERO)
	assert(abs(g.data.shots-10*3.25*1.6/0.75)<=1.0)
	print("40 heat shots ",g.data.shots)
	setup(16,2000)
	dummy()
	for i in 180: g.step_battle(1.0/60,Vector2.ZERO)
	var w=g.weapons[0]
	assert(w.cd<0.12 and w.followups.size()<4)
	assert(g.data.shots==w.cycle*2-w.followups.size())
	setup(0,10000)
	for i in 60: g.step_battle(1.0/60,Vector2.ZERO)
	assert(g.data.shots==0)
	dummy()
	g.step_battle(1.0/60,Vector2.ZERO)
	assert(g.data.shots==1)
	for i in 60: g.step_battle(1.0/60,Vector2.ZERO)
	assert(g.data.shots>60 and abs(g.data.shots-1.0/g.weapons[0].cd)<=1.0)
	print("ATTACK SPEED PASS")
	quit()
