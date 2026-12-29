extends "res://tests/forge_review.gd"

func place(k,x,y):
	var o=g.create(k,Vector2i(x,y),g.COST[k])
	assert(g.fits(o,o.pos,0),g.NAMES[k])
	g.items.append(o)
	return o

func review():
	root.size=Vector2i(1440,900)
	g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sfx=false
	g.bgm.stop()
	g.fresh(0,0)
	g.state="shop"
	g.wave=5
	g.gold=27
	g.items.clear()
	for row in [[29,0,0],[28,4,0],[27,0,3],[45,2,3],[25,4,3],[24,6,3],[26,0,5]]:
		place(row[0],row[1],row[2])
	for row in [[47,0,0],[7,4,0],[33,0,3],[38,2,3],[54,1,1],[15,2,1],[36,6,1],[14,4,2],[8,0,2],[10,3,2],[52,7,2],[8,7,0]]:
		place(row[0],row[1],row[2])
	g.at(Vector2i(7,2)).lock=true
	g.at(Vector2i(6,1)).lock=true
	g.items.append(g.create(5,g.POCKET))
	for i in 5:
		var k=[0,51,8,120,50][i]
		g.offers[i]={k=k,price=g.shop_price(k),base_price=g.shop_price(k),held=false}
	assert(g.valid()=="")
	g.mouse=g.offer_rect(0).get_center()
	await snap("matches")
	assert(g.offer_matches.size()==4)
	assert(g.offer_matches[-1].mate==52 and g.offer_matches[-1].available==0)
	assert(g.offer_matches.filter(func(m):return m.mate==8)[0].available==2)
	g.mouse=g.offer_rect(1).get_center()
	await snap("matches_all")
	assert(g.offer_matches.size()==8)
	g.mouse=g.offer_rect(2).get_center()
	await snap("matches_stash")
	assert(not g.offer_matches.any(func(m):return m.mate==5))
	g.mouse=Vector2.ZERO
	await snap("matches_off")
	assert(not g.offer_matches and not g.drag and g.gold==27)
	g.items.clear()
	place(29,0,0)
	place(29,4,0)
	place(0,0,0)
	place(7,3,0)
	place(8,6,2)
	place(9,7,2)
	assert(g.valid()=="")
	g.begin()
	assert(g.pending.size()==2)
	g.finish("")
	assert(g.tally.crafted==2 and g.at(Vector2i.ZERO).k==89 and g.at(Vector2i(6,2)).k==92)
	print("SHOP MATCHES PASS")
	quit()
