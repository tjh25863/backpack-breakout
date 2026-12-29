extends SceneTree
var g
func _initialize():
	call_deferred("review")

func snap(name):
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://tests/"+name+".png")==OK)

func review():
	root.size=Vector2i(1440,900)
	g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sfx=false
	g.bgm.stop()
	g.fresh(0,4)
	g.state="choose"
	g.mouse=Vector2.ZERO
	await snap("forge_heroes")
	g.state="shop"
	g.wave=6
	g.gold=40
	g.items=[]
	for entry in [[29,0,0],[28,4,0],[25,0,3],[26,2,3],[24,6,3],[27,2,4],[43,5,4],[44,4,6],[45,0,6],[120,2,6]]:
		var w=g.create(entry[0],Vector2i(entry[1],entry[2]))
		assert(g.fits(w,w.pos,0))
		g.items.append(w)
	for i in 5:
		var k=[120,121,122,123,28][i]
		g.offers[i]={k=k,price=g.COST[k],base_price=g.COST[k],held=i==0}
	g.mouse=g.GRID+Vector2(2.5,6.5)*g.CELL
	await snap("forge_bags")
	for entry in [[77,0,0],[10,3,0],[15,0,2],[35,1,2],[87,4,0],[125,3,3],[94,1,4]]:
		var w=g.create(entry[0],Vector2i(entry[1],entry[2]))
		assert(g.fits(w,w.pos,0))
		g.items.append(w)
	g.mouse=g.GRID+Vector2(1.5,0.5)*g.CELL
	await snap("forge_table")
	g.mouse=Vector2.ZERO
	g.action("book")
	for tab in ["双配件","双武器","三锻"]:
		g.action(["book_filter",tab])
		await snap("book_"+tab)
		g.action("book_next")
		assert(g.book_page==(0 if tab!="双配件" else 1))
	print("FORGE SCREEN PASS")
	quit()
