extends "res://tests/balance.gd"

func run():
	var g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sfx=false
	g.bgm.stop()
	var loadouts=[
		[[29,0,0],[25,4,0],[24,4,2],[120,6,0],[0,0,0],[8,3,0],[41,4,0],[93,3,1],[19,0,1],[15,3,2],[31,4,2]],
		[[29,0,0],[25,4,0],[24,4,2],[120,6,0],[26,0,3],[25,4,3],[25,0,4],[120,2,4],[24,2,5],[77,0,0],[92,3,0],[41,4,0],[93,3,1],[19,0,1],[15,3,2],[31,4,2],[40,0,3],[117,4,3],[123,0,4],[54,2,4],[1,2,5]],
		[[29,0,0],[25,4,0],[24,4,2],[120,6,0],[26,0,3],[25,4,3],[25,0,4],[120,2,4],[24,2,5],[26,0,6],[25,4,5],[77,0,0],[92,3,0],[83,4,0],[93,3,1],[78,0,1],[15,3,2],[39,4,2],[40,0,3],[117,4,3],[126,0,4],[54,2,4],[18,2,5],[22,0,6],[59,4,5],[36,3,6]]]
	# Repeat with the same footprint, this time specializing in block and thorns.
	for trial in 5:
		var j=[0,1,2,1,2][trial]
		var defensive=trial>=3
		seed(788+j)
		g.fresh(4 if defensive else 0,2 if defensive else 0)
		g.wave=[5,7,9][j]
		g.items=[]
		for row in loadouts[j]:
			var id={92:53,41:59,83:59,31:39,54:107,1:18,36:53}.get(row[0],row[0]) if defensive else row[0]
			var piece=g.create(id,Vector2i(row[1],row[2]))
			assert(g.fits(piece,piece.pos,0),g.NAMES[piece.k])
			g.items.append(piece)
		assert(g.valid()=="")
		g.upgrade_totals=[[13,16,6,5,6,0,2],[21,32,15,10,12,0,3],[29,48,25,16,18,0,4]][j]
		g.begin()
		var move=Vector2.RIGHT
		var wave=g.wave
		for i in 60*g.TIME[wave]+2:
			if g.state!="field": break
			if i%10==0: move=steer(g,move)
			g.step_battle(1.0/60,move)
		print(g.HEROES[g.hero_id].name," W",wave+1,"  time=",snapped(g.elapsed,0.1)," hp=",g.hp,"/",g.life,"  kills=",g.data.kills,"/",g.data.spawned,"  state=",g.state," ",g.result)
	print("DONE")
	quit()


