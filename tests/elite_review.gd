extends "res://tests/forge_review.gd"

func review():
	root.size=Vector2i(1440,900)
	g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sfx=false
	g.bgm.stop()
	seed(177)
	g.fresh(0,0)
	g.gold=43
	g.lvl=9
	for wave in [3,9]:
		g.wave=wave
		g.refill()
		g.state="shop"
		g.mouse=g.THREAT_CARD.get_center()
		await snap("elite_shop"+str(wave+1))
	g.wave=6
	g.mouse=Vector2.ZERO
	g.begin()
	g.elapsed=12
	g.page=""
	for i in 4:
		var e=g.spawn(14+i,[Vector2(6,6),Vector2(17,5),Vector2(15,11),Vector2(7,11)][i])
		e.cd=0
	for n in 28:
		var pos=Vector2.from_angle(0.75*n)*(3.0+0.3*n)+g.hero
		if pos.y>1.5 and pos.y<14.5: g.spawn(1,pos)
	g.effects.clear()
	g.update_mobs(0.016)
	await snap("elite_combat")
	for n in 52: g.update_mobs(0.016)
	await snap("elite_attacks")
	print("ELITE RENDER PASS")
	quit()
