extends "res://tests/forge_review.gd"

func review():
	root.size=Vector2i(1440,900)
	g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sfx=false
	g.bgm.stop()
	g.fresh(0,3)
	g.upgrade_totals[g.Upgrade.SPEED]=175
	g.items.append(g.create(37,g.START_POS+Vector2i(0,2)))
	g.items.append(g.create(8,g.START_POS+Vector2i(3,0)))
	g.wave=7
	g.gold=25
	g.lvl=14
	g.state="upgrade"
	g.options=[g.Upgrade.DAMAGE,g.Upgrade.SPEED,g.Upgrade.CRIT]
	g.option_grades=[1,3,1]
	g.mouse=Vector2.ZERO
	await snap("speed_upgrade")
	g.action(["up",g.Upgrade.SPEED])
	g.refill()
	g.mouse=g.GRID+(Vector2(g.START_POS)+Vector2(1.5,0.5))*g.CELL
	await snap("speed_shop")
	print("SPEED SCREEN PASS")
	quit()
