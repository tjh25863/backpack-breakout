extends SceneTree

var g
func _initialize():
	call_deferred("run")

func snap(id):
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://tests/"+id+".png")

func press(p,button,left_twice=false):
	g.mouse=p
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var event=InputEventMouseButton.new()
	event.position=p
	event.button_index=button
	event.pressed=true
	event.double_click=left_twice
	g._input(event)
	event.pressed=false
	g._input(event)

func drag_turn(p,target,turns=4):
	g.mouse=p
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var event=InputEventMouseButton.new()
	event.position=p
	event.button_index=1
	event.pressed=true
	g._input(event)
	assert(g.drag)
	var start=g.drag.rot
	for i in turns:
		var right=InputEventMouseButton.new()
		right.button_index=2
		right.button_mask=MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_RIGHT
		right.pressed=true
		right.position=Vector2(964,337) if i%2==0 else Vector2(903,576)
		g._input(right)
		right.pressed=false
		right.button_mask=MOUSE_BUTTON_MASK_LEFT
		g._input(right)
		assert(g.drag and g.drag.rot==(start+i+1)%4)
	event.position=target
	event.pressed=false
	g._input(event)

func check_idle(p):
	var before=g.items.duplicate(true)
	var shelf=g.offers.duplicate(true)
	var undo_count=g.history.size()
	await press(p,2)
	assert(not g.drag and g.items==before and g.offers==shelf and g.history.size()==undo_count)

func pick_turn_place(p,turns=1):
	await check_idle(p)
	await press(p,1)
	assert(g.drag)
	var obj=g.drag.obj
	var start=obj.rot
	for i in turns:
		await press(p,2)
		assert(g.drag and g.drag.rot==(start+i+1)%4 and obj.rot==start)
	await press(p,1)
	assert(not g.drag and obj.rot==(start+turns)%4)

func cell(x,y):
	return g.GRID+(Vector2(x,y)+Vector2.ONE*0.5)*g.CELL

func run():
	seed(279)
	g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.sfx=false
	g.bgm.stop()
	g.fresh(0,0)
	g.state="menu"
	await snap("menu")
	g.state="choose"
	g.sel_hero=2
	g.sel_weapon=7
	g.sel_diff=2
	g.mouse=Vector2(312,381)
	await snap("starting_weapon")
	g.sel_diff=0
	g.mouse=Vector2.ZERO
	g.begin()
	g.page="help"
	await snap("help")
	g.page="book"
	await snap("recipes")
	g.page=""
	g.gained=24
	g.finish("")
	await snap("level")
	g.action(["up",g.options[0]])
	var corner=cell(2,3)-Vector2(22,22)
	var leather=cell(2,4)
	await check_idle(corner)
	await press(corner,1)
	assert(g.drag.obj.k==0)
	await press(corner,2)
	assert(g.drag.rot==1 and g.items[1].rot==0)
	var cancel=InputEventKey.new()
	cancel.keycode=KEY_ESCAPE
	cancel.pressed=true
	g._input(cancel)
	assert(not g.drag and g.items[1].rot==0 and g.items[1].pos==g.START_POS)
	await press(leather,1)
	await press(leather,1,true)
	assert(g.items[0].lock and not g.drag)
	await press(leather,2)
	assert(not g.drag and g.items[0].rot==0)
	await press(leather,1)
	await press(leather,1,true)
	assert(not g.items[0].lock)
	await pick_turn_place(leather)
	assert(g.items[0].rot==1 and not g.drag)
	g.shop_click(["undo"])
	await drag_turn(leather,cell(0,1))
	assert(g.items[0].pos==Vector2i.ZERO and g.items[1].pos==g.START_POS)
	g.shop_click(["undo"])
	await drag_turn(corner,Vector2(508,764))
	assert(g.items[1].pos==g.POCKET)
	await pick_turn_place(Vector2(508,764),4)
	await drag_turn(Vector2(508,764),cell(2,3))
	assert(g.items[1].pos==g.START_POS)
	print("Bag selection, locking and independent movement OK")
	var money=g.gold
	var shelf=Vector2(190,278)
	await press(shelf,1)
	await press(shelf,1,true)
	assert(g.offers[1].held and g.gold==money and not g.drag)
	await press(shelf,1)
	await press(shelf,1,true)
	assert(not g.offers[1].held and g.gold==money and not g.drag)
	await press(shelf,2)
	assert(g.offers[1].held)
	await press(shelf,2)
	assert(not g.offers[1].held)
	g.offers[1]={k=1,price=6,base_price=6,held=false}
	g.offers[2]={k=8,price=3,base_price=3,held=false}
	g.gold=20
	await drag_turn(shelf,cell(5,4),5)
	assert(g.items.size()==3 and g.items[2].rot==1)
	g.quick(2)
	g.items[3].pos=Vector2i(4,4)
	assert(g.valid()=="")
	var pos=cell(4,4)
	await pick_turn_place(pos,2)
	assert(g.items[3].rot==2)
	await press(pos,1)
	await press(pos,1,true)
	assert(g.items[3].lock and not g.drag and not g.planned())
	await press(pos,1)
	await press(pos,1,true)
	assert(not g.items[3].lock and not g.drag and g.planned().size()==1)
	print("Left pickup required for bag, gear, stash and offer rotation. Cancel and double click OK")
	g.toast_time=0
	g.mouse=cell(2,3)
	await snap("store")
	g.bag_mode=true
	g.mouse=Vector2.ZERO
	await snap("bag_mode")
	g.bag_mode=false
	g.mouse=Vector2(1150,566)
	await snap("plan")
	g.crate_queue=[{k=54,sell_gold=6}]
	g.state="crate"
	g.mouse=Vector2.ZERO
	await snap("crate")
	g.state="shop"
	g.crate_queue=[]
	g.mouse=Vector2.ZERO
	g.begin()
	for i in 600: g.step_battle(1.0/60,Vector2.from_angle(0.018*i))
	await snap("fire")
	g.finish("")
	g.page="report"
	await snap("report")
	g.page=""
	g.state="shop"
	g.items=[]
	for row in [[43,0,0],[44,3,0],[25,6,0],[29,0,2],[45,4,2],[45,4,4],[26,0,5],[28,0,6],[27,4,6],[26,4,8],[24,7,5,1],[7,0,6],[1,4,6],[34,1,7],[37,7,8],[0,0,2],[9,0,3],[8,2,3],[1,1,4],[31,3,1],[11,5,3],[5,0,5]]:
		var piece=g.create(row[0],Vector2i(row[1],row[2]),g.COST[row[0]])
		if row.size()>3: piece.rot=row[3]
		assert(g.fits(piece,piece.pos,piece.rot))
		g.items.append(piece)
	assert(g.valid()=="")
	g.mouse=Vector2.ZERO
	await snap("bags_idle")
	assert(not g.hovered)
	g.mouse=cell(1,2)
	await snap("stars")
	assert(g.hovered.k==0)
	g.mouse=cell(5,1)
	await snap("bag_shield")
	assert(g.hovered.k==44)
	g.mouse=cell(0,0)
	await snap("bag_star")
	assert(g.hovered.k==43)
	await pick_turn_place(cell(7,8))
	assert(g.items[14].rot==1 and not g.drag)
	await drag_turn(cell(7,8),cell(6,8))
	assert(g.at(Vector2i(6,8)).k==37)
	await drag_turn(cell(6,8),cell(7,8))
	assert(g.at(Vector2i(7,8)).k==37)
	print("Bottom right cell accepts rotation and drag")
	g.items=[g.create(29,Vector2i(1,2)),g.create(24,Vector2i(1,1)),g.create(27,Vector2i(3,0)),g.create(26,Vector2i(1,5)),g.create(44,Vector2i(5,2)),g.create(0,Vector2i(1,1)),g.create(8,Vector2i(3,2)),g.create(9,Vector2i(1,2)),g.create(1,Vector2i(2,3)),g.create(31,Vector2i(5,3))]
	g.items[2].rot=2
	assert(g.valid()=="")
	g.mouse=cell(2,1)
	await snap("cross_bag")
	# Dense combat loadout.
	g.items=[g.create(29,Vector2i(0,0)),g.create(25,Vector2i(4,0)),g.create(25,Vector2i(4,2)),g.create(26,Vector2i(0,3)),g.create(26,Vector2i(0,4)),g.create(26,Vector2i(0,5)),g.create(25,Vector2i(4,4))]
	for i in 3:
		var pouch=g.create(24,Vector2i(6,i*2))
		pouch.rot=1
		g.items.append(pouch)
	for row in [[0,0,0],[2,3,0],[8,4,0],[31,6,0,1],[7,0,2],[6,3,2],[5,0,5],[30,1,3],[33,5,2],[14,5,4],[34,0,1],[9,2,1],[10,4,2],[8,4,4]]:
		var o=g.create(row[0],Vector2i(row[1],row[2]),g.COST[row[0]])
		if row.size()>3: o.rot=row[3]
		if g.fits(o,o.pos,o.rot): g.items.append(o)
	assert(g.valid()=="")
	g.wave=8
	g.mouse=cell(4,0)
	g.gold=14
	g.refill()
	g.previous="虫潮散去，整理装备"
	await snap("inventory")
	var layout=g.items.duplicate(true)
	g.items.erase(g.at(Vector2i(3,4)))
	var ring=g.create(9,Vector2i(3,4),g.COST[9])
	assert(g.fits(ring,ring.pos,0))
	g.items.append(ring)
	var legendary=g.planned().filter(func(t):return t.k==23)
	assert(legendary.size()==1)
	g.combine(legendary[0])
	g.mouse=cell(3,2)
	await snap("rarity")
	assert(g.GRADES[g.hovered.k]==g.Grade.LEGENDARY and g.valid()=="")
	g.items=layout
	g.mouse=Vector2.ZERO
	g.begin()
	for i in 2100:
		g.hp=g.life
		g.step_battle(1.0/60,Vector2.from_angle(i*0.018))
	g.page=""
	await snap("crowd")
	g.wave=7
	g.begin()
	for i in 320:
		g.hp=g.life
		g.step_battle(1.0/60,Vector2.from_angle(i*0.02))
	g.page=""
	await snap("elite8")
	g.wave=9
	g.begin()
	for i in 263:
		g.step_battle(1.0/60,Vector2.from_angle(0.017*i))
		if g.hp<18: g.hp=18
	assert(g.state=="field")
	g.page=""
	await snap("boss")
	# Hell Dual-Boss Wave 10 snapshot
	g.diff=2
	g.wave=9
	g.begin()
	for i in 260:
		g.hp=g.life
		g.step_battle(1.0/60,Vector2.from_angle(0.017*i))
	assert(g.state=="field" and g.bosses.size()==2)
	g.page=""
	await snap("hell_boss")
	g.diff=0
	g.finish("坚守成功")
	g.page=""
	await snap("end")
	print("Screens OK")
	quit()
