extends "res://tests/forge_review.gd"

func review():
	root.size=Vector2i(1440,900)
	g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sfx=false
	g.bgm.stop()
	g.fresh(0,5)
	g.wave=6
	for entry in [[37,0,2],[36,1,2],[50,3,0],[15,3,1]]:
		var item=g.create(entry[0],g.START_POS+Vector2i(entry[1],entry[2]))
		assert(g.fits(item,item.pos,0))
		g.items.append(item)
	g.items[1].lock=true
	g.upgrade_totals[g.Upgrade.HARVEST]=20
	g.begin()
	g.gained=120
	g.data.kills=165
	g.data.elite=5
	g.finish("")
	g.mouse=Vector2.ZERO
	g.options=[g.Upgrade.MOVE,g.Upgrade.HARVEST,g.Upgrade.ARMOR]
	g.option_grades=[0,2,1]
	await snap("economy_upgrade")
	while g.state=="upgrade": g.action(["up",g.options[0]])
	for i in 5:
		var k=[37,50,36,121,10][i]
		g.offers[i]={k=k,price=g.shop_price(k),base_price=g.shop_price(k),held=i==0}
	g.mouse=g.offer_rect(0).get_center()
	await snap("economy_shop")
	g.page="report"
	await snap("economy_report")
	g.page=""
	g.wave=9
	g.begin()
	g.elapsed=49
	g.step_battle(1.0/60,Vector2.ZERO)
	await snap("economy_boss")
	print("ECONOMY SCREEN PASS")
	quit()
