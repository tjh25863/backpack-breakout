extends "res://tests/forge_review.gd"

func review():
	root.size=Vector2i(1440,900)
	g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sfx=false
	g.bgm.stop()
	g.fresh(1,4)
	g.items[1].pos.y+=1
	for c in [[11,0,0],[11,1,0],[11,0,2],[11,1,2],[55,2,2],[55,2,0],[55,3,0]]:
		g.items.append(g.create(c[0],g.START_POS+Vector2i(c[1],c[2])))
	g.wave=7
	g.gold=46
	g.upgrade_totals[g.Upgrade.MOVE]=86
	g.upgrade_totals[g.Upgrade.CRIT]=94
	g.mouse=Vector2.ZERO
	g.state="upgrade"
	g.options=[g.Upgrade.MOVE,g.Upgrade.CRIT,g.Upgrade.HARVEST]
	g.option_grades=[2,2,2]
	await snap("rx_upgrade")
	g.state="shop"
	g.refill()
	await snap("rx_shop")
	g.mouse=g.GRID+(Vector2(g.START_POS)+Vector2(0.5,1.5))*g.CELL
	await snap("rx_weapon")
	g.mouse=Vector2.ZERO
	g.page="help"
	await snap("rx_help")
	g.page=""
	g.begin()
	g.page=""
	var e=g.spawn(1,g.hero+Vector2(2,0))
	e.breach=3
	e.steam_until=1.8
	await snap("rx_field")
	print("REACTION SCREEN PASS")
	quit()
