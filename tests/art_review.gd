extends SceneTree

var g
var review_mode=0
var batch_start=0

func _initialize():
	call_deferred("review")

func snap(id):
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var picture=root.get_texture().get_image()
	if id=="": return picture
	assert(picture.save_png("res://tests/"+id+".png")==OK)
	return picture

func review():
	root.size=Vector2i(1440,900)
	g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sfx=false
	g.bgm.stop()
	seed(991)
	g.fresh(47,4)
	g.state="shop"
	g.wave=6
	g.gold=40
	g.items=[g.create(29,Vector2i(0,0)),g.create(29,Vector2i(4,0)),g.create(29,Vector2i(0,3)),g.create(29,Vector2i(4,3))]
	for a in [[47,0,0],[62,3,0],[52,4,0],[61,1,1],[60,0,2],[58,5,2],[56,0,3],[49,1,4],[64,3,3],[63,0,5,3],[57,5,0]]:
		var o=g.create(a[0],Vector2i(a[1],a[2]))
		if a.size()>3: o.rot=a[3]
		if g.fits(o,o.pos,o.rot): g.items.append(o)
	for i in 5:
		var k=[46,47,48,49,52][i]
		g.offers[i]={k=k,price=g.COST[k],base_price=g.COST[k],held=i==0}
	g.mouse=g.GRID+Vector2(3.5,1.5)*g.CELL
	await snap("art_shop")
	g.fresh(0,4)
	g.begin()
	g.elapsed=6.2
	g.heat=6
	g.spikes=3
	g.empower=2
	g.zones=[{p=Vector2(7,6),v=Vector2(2.3,1.6),fire=true},{p=Vector2(10,11),v=Vector2(2,0),fire=false}]
	g.acid_pools=[{p=Vector2(17,6),r=1.75,t=2.0}]
	g.add_decal(2,Vector2(14,4),1.55,Color.WHITE)
	g.fx_boom(Vector2(17,11),1.7,g.FIRE)
	g.effects[-1].t*=0.8
	g.add_decal(0,Vector2(5,10),1.6,Color.WHITE)
	g.fx_star_hit(Vector2(14,10),g.GOLD)
	g.mouse=Vector2.ZERO
	await snap("art_elements")
	g.page=""
	g.state="review"
	g.draw.connect(gallery)
	await snap("art_gallery")
	root.transparent_bg=true
	for r in 4:
		review_mode=r+1
		for start in range(0,g.NAMES.size(),12):
			batch_start=start
			var screen=await snap("")
			for i in mini(12,g.NAMES.size()-start):
				var k=start+i
				var b=g.bounds(k,r)
				var origin=center(i)-Vector2(b)*32
				for y in b.y:
					for x in b.x:
						var tile=Vector2i(x,y)
						var ink=0
						for u in range(1,63,2):
							for v in range(1,63,2):
								if screen.get_pixelv(Vector2i(origin)+tile*64+Vector2i(u,v)).a>0.35: ink+=1
						if tile in g.shape(k,r): assert(ink>45,"Missing art %s / %s"%[k,r])
						else: assert(ink==0,"Art overlaps empty cell %s / %s: %s"%[k,r,ink])
	print(g.NAMES.size()," items x 4 rotations OK")
	print("ART OK")
	quit()

func center(i):
	return Vector2(180+(i%4)*360,150+(i/4)*300)

func gallery():
	if review_mode:
		for i in mini(12,g.NAMES.size()-batch_start):
			g.item_art(batch_start+i,center(i),64,review_mode-1)
		return
	g.wood_bg()
	g.panel(Rect2(32,30,1376,198),g.PANEL,g.BRASS_HI,18,true)
	for i in 6:
		var p=Vector2(155+226*i,116)
		g.hero_avatar(i,p-Vector2(57,0),72)
		g.draw_hero(i,p+Vector2(37,0),124,1)
		g.label(g.HEROES[i].name,p.x-92,198,20,g.PALE,184,true)
	for i in 21:
		var p=Vector2(129+197*(i%7),327+172*(i/7))
		var ids=[46,47,56,57,58,62,63,48,59,53,60,64,49,61,50,51,52,54,55]
		var card=Rect2(p-Vector2(91,81),Vector2(182,159))
		if i>=ids.size():
			g.panel(card,g.CARD,g.GOLD,14)
			g.draw_mini("coin" if i==20 else "bag",p-Vector2(0,16),72)
			g.label("金币" if i==20 else "零件袋",p.x-90,p.y+53,18,g.GOLD,180,true)
			continue
		var k=ids[i]
		g.panel(card,g.CARD,g.grade_color(k),14)
		var cell_size=38 if g.bounds(k).y==3 else 48
		var origin=p-Vector2(g.bounds(k))*cell_size*0.5-Vector2(0,17)
		for c in g.shape(k):
			g.box(Rect2(origin+Vector2(c)*cell_size+Vector2.ONE,Vector2.ONE*(cell_size-2)),g.SOFT,g.BRASS,5,1)
		g.item_art(k,p-Vector2(0,17),cell_size-2)
		g.label(g.NAMES[k],p.x-90,p.y+53,18,g.grade_color(k),180,true)
	g.panel(Rect2(32,774,1376,96),g.PANEL,g.BRASS_HI,18,true)
	for i in 16:
		g.ui_icon(i,Vector2(92+i*84,822),57)


