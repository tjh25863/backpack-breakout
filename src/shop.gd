extends "res://src/view.gd"

const CELL=54
const GRID=Vector2(491,136)
const BOARD_RECT=Rect2(GRID,Vector2(BOARD.size)*CELL)
const SHOP_PANEL=Rect2(18,76,410,808)
const VAULT=Rect2(462,688,490,182)
const SELL_RECT=Rect2(710,636,242,40)

var drag=null
var origin=Vector2.ZERO
var storage_page=0
var craft_page=0
var hovered=null
var offer_matches=[]
var workshop_pairs=[]
var workshop_choices=[]
var confirm=null
var bag_mode=false
var shop_fx=[]
var press_at=-1000
var press_pos=Vector2.ZERO
var press_key=[]

func offer_rect(i):
	return Rect2(30,128+i*103,386,94)

func lock_click(act,native_double):
	var key=[]
	var item=null
	if act[0]=="offer" and not act[2]:
		key=["offer",act[1]]
	elif act[0]=="grid":
		item=board_pick()
		if item: key=["item",item.id]
	elif act[0]=="stash" and act.size()>1:
		item=act[1]
		key=["item",item.id]
	var now=Time.get_ticks_msec()
	var twice=key and key==press_key and (native_double or now-press_at<=350) and mouse.distance_to(press_pos)<10
	press_at=now
	press_pos=mouse
	press_key=key
	if not twice: return false
	press_key=[]
	drag=null
	toast_time=0
	if item:
		remember()
		item.lock=not item.lock
		if bag(item.k):
			say("皮包已固定，双击解锁" if item.lock else "皮包已解锁")
		else:
			say("合成已锁定（星位照常生效）" if item.lock else "已解除合成锁定")
	else: toggle_offer(act[1])
	return true

func toggle_offer(index):
	var a=offers[index]
	if not a: return
	if not a.held and offers.filter(func(b):return b and b.held).size()>=3:
		say("最多同时锁定三件商品")
	else:
		a.held=not a.held
		say("已锁定商品，刷新与跨波保留当前低价" if a.held else "已解锁商品")

func right_click_shop():
	for i in 5:
		if offers[i] and offer_rect(i).has_point(mouse):
			toggle_offer(i)
			sound(425)
			return

func quick_rotate_hover(n):
	if not BOARD_RECT.has_point(mouse): return
	var o=board_pick()
	if not o or fixed_bag(o): return
	var new_r=posmod(o.rot+n,4)
	if fits(o,o.pos,new_r):
		remember()
		o.rot=new_r
		sound(425)
	else:
		say("当前位置转不开，拿起后再旋转")

func tile():
	return Vector2i(((mouse-GRID)/CELL).floor())

func fixed_bag(o):
	if not bag(o.k) or not o.lock: return false
	say("这个皮包已固定，双击解锁")
	return true

func grab(o,slot=-1,offset=Vector2i.ZERO):
	if fixed_bag(o): return false
	drag={obj=o,slot=slot,rot=o.rot,offset=offset}
	origin=mouse
	return true

func remember():
	history.append([items.duplicate(true),picked.duplicate(true)])
	if history.size()>40: history.pop_front()

func rotate_drag(n):
	if not drag: return
	press_key=[]
	var index=shape(drag.obj.k,drag.rot).find(drag.offset)
	drag.rot=posmod(drag.rot+n,4)
	drag.offset=shape(drag.obj.k,drag.rot)[max(0,index)]
	sound(425)

func spawn_shop_burst(pos,col,count=8):
	for i in count:
		var ang=randf()*TAU
		var spd=randf_range(45.0,145.0)
		shop_fx.append({p=pos,v=Vector2.from_angle(ang)*spd,col=col,t=0.38,life=0.38,ring=false})
	shop_fx.append({p=pos,v=Vector2.ZERO,col=col,t=0.30,life=0.30,ring=true})

func drop(pos):
	var o=drag.obj
	if pos==POCKET and o.k==29:
		say("初始主背囊必须留在背包格内")
		return
	if pos!=POCKET and not can_drop(pos):
		say("这里放不下，按右键或 R 旋转试试")
		return
	if drag.slot>=0:
		gold-=o.cost
		offers[drag.slot]=null
		items.append(o)
		history.clear()
	else: remember()
	o.pos=pos
	o.rot=drag.rot
	if pos!=POCKET: spawn_shop_burst(piece_center(o),grade_color(o.k),7)
	press_key=[]
	drag=null
	sound(660)

func sell():
	var o=drag.obj
	if o.k==29 or drag.slot>=0:
		drag=null
		return
	if bag(o.k) and o.pos!=POCKET:
		for p in cells(o):
			if at(p):
				say("请先移走这个皮包上的装备")
				return
	gold+=o.cost/2
	items.erase(o)
	drag=null
	history.clear()
	sound(910)

func quick(i):
	var offer=offers[i]
	if not offer or offer.price>gold:
		say("金币不足")
		return
	var o=create(offer.k,POCKET,offer.price)
	o.rot=offer.get("rot",0)
	grab(o,i)
	for step in 4:
		var r=(step+o.rot)%4
		for j in BOARD.get_area():
			var p=Vector2i(j%BOARD.size.x,j/BOARD.size.x)
			if fits(o,p,r):
				drag.rot=r
				drop(p)
				return
	drop(POCKET)
	say("背包放不下，已存入暂存仓库")

func valid():
	var armed=false
	for o in active():
		if not fits(o,o.pos,o.rot): return "有装备悬空（红框处），请调整位置"
		if weapon(o.k): armed=true
	return "" if armed else "至少在背包里装备一把武器"

func shop_click(act,right=false):
	if right:
		rotate_drag(1)
		return
	if drag:
		if act[0]=="grid": drop(tile()-drag.offset)
		elif act[0]=="stash": drop(POCKET)
		elif act[0]=="sell": sell()
		elif act[0]=="rotate": rotate_drag(1)
		elif act[0]=="offer" and drag.slot<0: sell()
		else: drag=null
		return
	match act[0]:
		"offer":
			var i=act[1]
			var a=offers[i]
			if not a: return
			if act[2]: toggle_offer(i)
			elif a.price>gold: say("金币不足")
			elif Input.is_key_pressed(KEY_SHIFT): quick(i)
			else:
				var o=create(a.k,POCKET,a.price)
				o.rot=a.get("rot",0)
				grab(o,i,shape(o.k,o.rot)[0])
		"grid":
			var o=board_pick()
			if o: grab(o,-1,tile()-o.pos)
		"stash":
			if act.size()>1: grab(act[1],-1,shape(act[1].k,act[1].rot)[0])
		"bagmode":
			bag_mode=not bag_mode
			drag=null
			sound(425)
		"storepage": storage_page+=1
		"craftpage": craft_page+=1
		"undo":
			if history:
				var pair=history.pop_back()
				items=pair[0]
				picked=pair[1]
		"reroll":
			var cost=reroll_price()
			if gold<cost: say("金币不足")
			else:
				gold-=cost
				roll+=1
				refill()
				history.clear()
		"pair":
			var t=act[1]
			remember()
			var cancel=t.key in picked
			picked=picked.filter(func(key):return t.a.id not in key and t.w.id not in key)
			if not cancel: picked.append(t.key)
		"forge":
			confirm=act[1]
			page="forge"
		"fight":
			var problem=valid()
			if problem: say(problem)
			else:
				bag_mode=false
				storage_page=0
				craft_page=0
				shop_fx.clear()
				begin()

func partner_ids_for(k):
	var out=[]
	for pair in PAIRS:
		if k==pair[0]: out.append(pair[1])
		elif k==pair[1]: out.append(pair[0])
	return out

func shop():
	wood_bg()
	# --- Top Header Bar (Carved Timber Beam!) ---
	draw_rect(Rect2(0,0,1440,64),Color(0.08,0.05,0.03,0.90))
	draw_line(Vector2(0,62),Vector2(1440,62),INK,4)
	draw_line(Vector2(0,64),Vector2(1440,64),BRASS_HI,2)
	hero_avatar(hero_id,Vector2(34,32),42)
	title_label("第 %d 波整备"%(wave+1),62,32,24,GOLD,0,5)
	var hx=206
	var cur_h=HEROES[hero_id]
	hx+=pill(hx,32,cur_h.name,Color(cur_h.col),13)+8
	if diff>0:
		var df=diff_info()
		hx+=pill(hx,32,df.name+("·双首领" if df.dual else ""),Color(df.col),12)+8
	if previous!="":
		pill(hx,32,previous,PALE,13,Color(PANEL,0.95))
	box(Rect2(674,12,122,40),CARD,GOLD,10,2)
	draw_coin_icon(Vector2(697,32),11.0)
	label("%d 金"%gold,716,32,19,GOLD,0,true,3)
	var lvl_x=806
	if missed>0:
		box(Rect2(804,12,92,40),CARD,FIRE,10,1.5)
		draw_parts(Vector2(826,32),24)
		label("×%d"%missed,844,32,15,FIRE,0,true,3)
		lvl_x=904
	var need_xp=20+10*lvl
	box(Rect2(lvl_x,12,174,40),CARD,BRASS,10,1)
	label("Lv.%d"%(lvl+1),lvl_x+12,24,14,GOLD,0,true,2)
	label_right("%d/%d"%[xp,need_xp],lvl_x+162,24,12,MUTED)
	bar(lvl_x+12,37,150,8,float(xp)/need_xp,MINT)
	button(1096,12,96,40,"战报","report",false,17)
	button(1204,12,96,40,"图鉴","help",false,17)
	button(1312,12,108,40,"暂停","pause",false,17)

	# --- 3 Main Panels ---
	panel(SHOP_PANEL,PANEL,BRASS,16,true)
	panel(Rect2(442,76,530,808),PANEL,GOLD if bag_mode else BRASS,16,true)
	panel(Rect2(986,76,436,808),PANEL,BRASS,16,true)

	# --- Left Panel: Supply Shop with Wave Inflation ---
	label("补给商店",34,99,20,GOLD,0,true,4)
	var mult_pct=roundi(inflation_mult()*100.0)
	if mult_pct!=100:
		var mcol=RED if mult_pct>=140 else (FIRE if mult_pct>100 else MINT)
		pill(122,99,"物价 %d%%"%mult_pct,mcol,11)
	var weights=grade_weights()
	for i in weights.size():
		label("%s%d%%"%[GRADE_NAMES[i].left(1),weights[i]],206+53*i,100,12,GRADE_COLORS[i],52,true,2)
	hovered=null
	offer_matches=[]
	for i in 5:
		var rect=offer_rect(i)
		var y=rect.position.y
		var a=offers[i]
		if not a:
			box(rect,Color("1a120d"),Color(BRASS,0.42),12,1.5)
			box(Rect2(rect.position+Vector2(4,4),rect.size-Vector2(8,8)),Color(0,0,0,0.22),Color(BRASS,0.20),9,1)
			for hi in 8:
				var hx0=rect.position.x+24+hi*44
				draw_line(Vector2(hx0,rect.position.y+12),Vector2(hx0-24,rect.end.y-12),Color(BRASS,0.08),2.0,true)
			box(Rect2(rect.position.x+134,y+30,118,34),Color("221711"),Color(BRASS,0.45),8,1)
			label("已售罄",rect.position.x,y+47,16,Color(MUTED,0.82),rect.size.x,true,2)
			continue
		var k=a.k
		var g=GRADES[k]
		var over=hit(rect,["offer",i,false])
		if over:
			hovered={k=k,price=a.price,rot=a.get("rot",0)}
			if not drag and not bag(k): offer_matches=backpack_matches(k)
		var gcol=grade_color(k)
		var bg_tint=CARD_BG[g].darkened(0.32 if not over else 0.16)
		var border=GOLD if a.held else (CARD_TRIM[g] if over else Color(CARD_TRIM[g],0.52))
		box(rect,bg_tint,border,12,2 if (over or a.held) else 1)
		draw_grain(Rect2(rect.position+Vector2(2,2),rect.size-Vector2(4,4)),Color(1,0.96,0.9,0.32))
		box(Rect2(rect.position.x+3,y+7,4,rect.size.y-14),gcol,Color.TRANSPARENT,2)
		box(Rect2(rect.position.x+13,y+9,76,76),Color("634c35"),INK,10,2)
		draw_grain(Rect2(rect.position.x+15,y+11,72,72),Color(1,0.95,0.86,0.35))
		item_art(k,Vector2(rect.position.x+51,y+47),66.0/max(bounds(k).x,bounds(k).y),a.get("rot",0))
		label(NAMES[k],rect.position.x+99,y+23,18,gcol,0,true,4)
		var tags_k=item_tags(k)
		var kind_txt="背包" if bag(k) else ("·".join(tags_k.slice(0,min(2,tags_k.size()))))
		label("%s · %d格"%[kind_txt,shape(k).size()],rect.position.x+198,y+24,12,MUTED,0,false,2)
		label(SHORT_DESC[k],rect.position.x+99,y+50,13,PALE,0,false,3)
		if risk_text(k): label_right(risk_text(k),rect.end.x-12,y+50,12,RED,true,2)
		var bw=grade_badge(k,rect.position.x+99,y+76)
		var px=rect.position.x+110+bw
		var ref_p=a.get("base_price",shop_price(k))
		if a.price<ref_p:
			# Crimson wax seal sale tag!
			box(Rect2(px,y+64,46,24),Color("9e1f1c"),GOLD,12,1.5)
			label("-50%",px,y+76,12,Color("fff2c4"),46,true,2)
			px+=52
		var pcol=GOLD if gold>=a.price else RED
		draw_mini("coin",Vector2(px+9,y+76),15)
		label("%d"%a.price,px+21,y+76,17,pcol,0,true,3)
		button(rect.position.x+314,y+11,62,28,"已锁" if a.held else "锁定",["offer",i,true],a.held,13)
		if a.held: ui_icon(13,Vector2(rect.position.x+302,y+25),20)

	var reroll_cost=reroll_price()
	var reroll_txt="免费刷新货架" if reroll_cost==0 else "刷新货架   ·   %d 金"%reroll_cost
	var discount=shop_discount()
	if discount>0: reroll_txt+="    ·    新货减 %s%%"%fmt(discount)
	button(30,646,386,46,reroll_txt,["reroll"],reroll_cost==0,16 if discount>0 else 18,gold<reroll_cost)

	draw_hero_stats()

	if drag and drag.slot<0 and drag.obj.k!=29 and SHOP_PANEL.has_point(mouse):
		box(SHOP_PANEL,Color(0.30,0.08,0.06,0.90),RED,16,3)
		sprite(MORE,15,4,SHOP_PANEL.get_center()-Vector2(0,48),64)
		label("松手出售 "+NAMES[drag.obj.k],SHOP_PANEL.position.x,SHOP_PANEL.get_center().y+14,26,PALE,SHOP_PANEL.size.x,true,5)
		label("+%d 金"%(drag.obj.cost/2),SHOP_PANEL.position.x,SHOP_PANEL.get_center().y+54,32,GOLD,SHOP_PANEL.size.x,true,5)

	# --- Middle Panel: Parchment Tabletop Backpack Workbench ---
	var total_cells=0
	for b in active(true): total_cells+=shape(b.k).size()
	label("背包 8×9",462,104,21,GOLD,0,true,4)
	label("%d / %d 格"%[board_map().size(),total_cells],566,105,15,MINT,0,true,3)
	button(684,86,154,36,"完成整理" if bag_mode else "整理皮包 Tab",["bagmode"],bag_mode,15)
	button(848,86,104,36,"撤销",["undo"],false,15,history.is_empty())

	workshop_pairs=pairs()
	workshop_choices=planned(workshop_pairs).map(func(t):return t.key)
	draw_board()

	if drag:
		button(462,636,236,40,"旋转方向  [右键 / R]",["rotate"],false,16)
	else:
		box(Rect2(462,636,236,40),CARD,Color(BRASS,0.5),10,1)
		label("右键/R 旋转 · 右键商店锁价",462,656,13,MUTED,236)
	var cash="拖到这里出售"
	var selling_now=drag and drag.slot<0 and drag.obj.k!=29
	if selling_now: cash="出售 +%d 金"%(drag.obj.cost/2)
	button(SELL_RECT.position.x,SELL_RECT.position.y,SELL_RECT.size.x,SELL_RECT.size.y,cash,["sell"],selling_now,16)

	# Stash / Vault
	var stash=items.filter(func(o):return o.pos==POCKET)
	storage_page%=max(1,ceili(stash.size()/7.0))
	hit(VAULT,["stash"])
	box(VAULT,CARD,GOLD if (drag and VAULT.has_point(mouse)) else BRASS,12,2 if (drag and VAULT.has_point(mouse)) else 1)
	label("暂存仓库  (%d)"%stash.size(),478,710,16,PALE,0,true,3)
	if stash.size()>7:
		button(820,695,120,28,"下一页 %d"%[storage_page+1],["storepage"],false,13)
	else:
		label_right("暂存区装备不参与战斗",938,710,13,MUTED)
	for i in 7:
		var sx=478+i*66
		var slot_r=Rect2(sx,734,60,60)
		box(slot_r,Color("5c452e"),INK,9,2)
		draw_grain(Rect2(sx+2,736,56,56),Color(1,0.94,0.82,0.3))
		draw_line(Vector2(sx+6,737),Vector2(sx+54,737),Color(0,0,0,0.35),2.0)
		draw_line(Vector2(sx+6,791),Vector2(sx+54,791),Color(1,0.92,0.75,0.16),1.5)
		var idx=i+7*storage_page
		if idx<stash.size():
			var o=stash[idx]
			var p=slot_r.get_center()
			var over=hit(slot_r,["stash",o])
			if over:
				hovered=o
				box(slot_r,Color("7a5c3f"),GOLD,9,2)
			item_art(o.k,p,48.0/max(bounds(o.k).x,bounds(o.k).y),o.rot)
			draw_line(p+Vector2(-16,26),p+Vector2(16,26),grade_color(o.k),3)
			if o.lock: label("锁",p.x+10,p.y+15,13,GOLD,0,true,4)
	label("可拖动装备或皮包暂存于此；双击装备可锁定合成",462,832,13,MUTED,490)

	draw_info()
	if drag and not BOARD_RECT.has_point(mouse):
		item_art(drag.obj.k,mouse,38,drag.rot,0.9)
	for sf in shop_fx:
		var a=sf.t/sf.life
		if sf.ring:
			draw_arc(sf.p,16.0+(1.0-a)*36.0,0,TAU,24,Color(sf.col.r,sf.col.g,sf.col.b,0.85*a),3.0*a,true)
		else:
			draw_star(sf.p,6.5*a,Color(sf.col.r,sf.col.g,sf.col.b,a),Color(INK.r,INK.g,INK.b,0.65*a))

func preview_hero_stats():
	if not drag or not BOARD_RECT.has_point(mouse): return null
	var pos=tile()-drag.offset
	if not can_drop(pos): return null
	var temp=drag.obj.duplicate()
	temp.pos=pos
	temp.rot=drag.rot
	var saved=items
	items=items.filter(func(a):return a.id!=temp.id)
	items.append(temp)
	var after=hero_stats()
	items=saved
	return after

func draw_hero_stats():
	var base_s=hero_stats()
	var after_s=preview_hero_stats()
	box(Rect2(30,704,386,166),CARD,BRASS,12,1)
	label("角色属性",44,724,15,GOLD,0,true,3)
	if after_s!=null:
		label_right("放置后 · 开场护盾 %d"%after_s.opening_shield,404,724,12,MINT,true,2)
	else:
		label_right("开场护盾 %d · 无上限"%base_s.opening_shield,404,724,12,CYAN)
	var specs=[
		["生命","hp","","heart"],["伤害","dmg","%","sword"],["全局攻速","spd","%","clock"],["移速","move","%","boot"],
		["暴击","crit","%","star"],["护甲","armor","","shield"],["拾取","pickup","","target"],["收获","harvest","%","coin"]
	]
	for i in 8:
		var col_i=i%4
		var row_i=i/4
		var rx=40+col_i*93
		var ry=740+row_i*52
		var key=specs[i][1]
		var val=base_s[key]
		var diff=0.0
		if after_s!=null:
			diff=float(after_s[key])-float(val)
			val=after_s[key]
		var col=PALE
		if diff>0.001: col=MINT
		elif diff<-0.001: col=RED
		elif key in ["dmg","spd","crit","move","armor"] and float(val)>0: col=GOLD
		box(Rect2(rx,ry,87,48),PANEL,MINT if diff>0.001 else (RED if diff<-0.001 else Color(BRASS,0.55)),9,1.5)
		draw_mini(specs[i][3],Vector2(rx+18,ry+15),13)
		label(specs[i][0],rx+28,ry+15,12,MUTED,0,false,2)
		var prefix="+" if (key in ["dmg","spd","move"] and float(val)>0) else ""
		var arrow="↑" if diff>0.001 else ("↓" if diff<-0.001 else "")
		var stat_text=prefix+fmt(val)+specs[i][2]+arrow
		label(stat_text,rx,ry+34,14 if stat_text.length()>7 else 16,col,87,true,3)
	var shown=after_s if after_s!=null else base_s
	var payout="基础 %d 金 · 额外 %d 金"%[WAVE_GOLD[wave],shown.bonus_gold] if wave<9 else "终战无结算"
	label(payout,42,856,12,GOLD,0,true,2)
	var danger=shown.extra_enemies+shown.extra_health>0
	var note="怪物数量 +%d%% · 生命 +%d%%"%[shown.extra_enemies,shown.extra_health] if danger else "每 8 零件兑 %s 金"%fmt(1.0+shown.harvest*0.01)
	label_right(note,404,856,12,RED if danger else PALE,true,2)

func board_pick():
	if bag_mode: return at(tile(),true)
	var equipment=at(tile())
	return equipment if equipment else at(tile(),true)

func can_drop(pos):
	return fits(drag.obj,pos,drag.rot)

func edge_mask(pos,mask,color,width=2.0):
	for c in mask:
		var center=GRID+(Vector2(pos+c)+Vector2.ONE*0.5)*CELL
		for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			if c+d in mask: continue
			var normal=Vector2(d)
			var side=center+normal*(CELL/2.0-width/2.0-0.5)
			var arm=normal.orthogonal()*CELL/2.0
			draw_line(side-arm,side+arm,color,width,true)

func piece_center(o):
	var sum=Vector2.ZERO
	var cs=cells(o)
	for c in cs: sum+=GRID+(Vector2(c)+Vector2.ONE*0.5)*CELL
	return sum/max(1,cs.size())

func paint_piece(o,ghost=false,valid_ghost=true):
	var leather=bag(o.k)
	var mask=shape(o.k,o.rot)
	var start_at=GRID+Vector2(o.pos)*CELL
	var size=Vector2(bounds(o.k,o.rot))
	var center=start_at+size*CELL/2
	var lit=hovered and hovered.get("id",-1)==o.id and not drag
	var shade=MINT if valid_ghost else RED
	var alpha=0.84 if ghost else 1.0
	if not leather and bag_mode and not ghost: alpha=0.26
	if leather:
		item_art(o.k,center,CELL-1,o.rot,alpha)
		for c in mask:
			var p=start_at+Vector2(c)*CELL
			draw_rect(Rect2(p+Vector2.ONE*2,Vector2.ONE*(CELL-4)),Color(1,0.92,0.72,0.22 if not bag_mode else 0.42),false,1.5)
		if bag_mode and not ghost: edge_mask(o.pos,mask,Color(GOLD,0.68),2.2)
		if o.used:
			for c in mask: draw_rect(Rect2(start_at+Vector2(c)*CELL,Vector2.ONE*CELL),Color(0,0,0,0.45))
	else:
		for c in mask:
			var p=start_at+Vector2(c)*CELL
			if not bag_mode and not ghost:
				box(Rect2(p+Vector2.ONE*1.5,Vector2.ONE*(CELL-3)),Color(0.055,0.035,0.025,0.57),Color.TRANSPARENT,5)
			if not ghost and not at(o.pos+c,true):
				box(Rect2(p+Vector2.ONE*2,Vector2.ONE*(CELL-4)),Color("8c2424"),RED,6,2)
			if lit or ghost:
				draw_rect(Rect2(p,Vector2.ONE*CELL),Color(shade if ghost else GOLD,0.20))
		item_art(o.k,center,CELL-6,o.rot,0.80 if ghost else alpha)
		if not ghost and not lit and not bag_mode and GRADES[o.k]>=Grade.RARE:
			edge_mask(o.pos,mask,Color(grade_color(o.k),0.62 if GRADES[o.k]==Grade.RARE else 0.85),2.0)
	if lit or ghost: edge_mask(o.pos,mask,shade if ghost else GOLD,3.0)
	if (o.lock or o.used) and not (not leather and bag_mode):
		var pt=start_at+Vector2(mask[0])*CELL
		if leather:
			for c in mask:
				if not at(o.pos+c):
					pt=start_at+Vector2(c)*CELL
					break
		if o.lock:
			ui_icon(13,Vector2(pt.x+CELL-12,pt.y+CELL-12),20)
		else:
			box(Rect2(pt.x+CELL-22,pt.y+CELL-22,19,19),INK,MUTED,5,1)
			label("熄",pt.x+CELL-22,pt.y+CELL-12,12,MUTED,19,true)

func draw_crafting_lines():
	if bag_mode: return
	var all=workshop_pairs
	var chosen=workshop_choices
	for t in all:
		var a=piece_center(t.w)
		var b=piece_center(t.a)
		var ok=t.key in chosen
		var col=GOLD if ok else Color(MUTED,0.6)
		draw_line(a,b,Color(col,0.34),8.0,true)
		var steps=8
		var phase=fmod(clock*2.2,1.0)
		for s in steps:
			var t0=float(s)/steps
			var t1=min(1.0,t0+0.55/steps)
			draw_line(a.lerp(b,t0),a.lerp(b,t1),col,3.2,true)
		draw_circle(a.lerp(b,phase),4.2,Color("fff7c2"))
		var mid=(a+b)*0.5
		draw_circle(mid,15.5,INK)
		draw_arc(mid,15.5,0,TAU,24,col,2.4,true)
		icon(t.k,mid,23)

func draw_board():
	var rect=BOARD_RECT
	hit(rect,["grid"])
	# Hand-stitched rolled chestnut leather bezel + brass corners + warm parchment mat!
	var bezel=Rect2(GRID-Vector2(11,11),Vector2(BOARD.size)*CELL+Vector2(22,22))
	box(Rect2(bezel.position+Vector2(0,4),bezel.size),Color(0.02,0.01,0.005,0.55),Color.TRANSPARENT,15)
	box(bezel,Color("4f311c"),GOLD if bag_mode else INK,14,3.5)
	draw_stitched_rect(Rect2(bezel.position+Vector2(5,5),bezel.size-Vector2(10,10)),Color(0.96,0.86,0.68,0.42),11.0,5.5)
	var mat=Rect2(GRID-Vector2(3,3),Vector2(BOARD.size)*CELL+Vector2(6,6))
	box(mat,Color("947653"),INK,8,2.5)
	draw_grain(Rect2(mat.position+Vector2(2,2),mat.size-Vector2(4,4)),Color(1.0,0.96,0.88,0.42))
	draw_brass_corners(bezel,16.0)
	var inside=rect.has_point(mouse)
	if inside: hovered=board_pick()
	for i in BOARD.get_area():
		var p=GRID+Vector2(i%BOARD.size.x,i/BOARD.size.x)*CELL
		var cr=Rect2(p+Vector2(2,2),Vector2.ONE*(CELL-4))
		box(cr,Color(0.35,0.25,0.16,0.36),Color(0.24,0.16,0.09,0.58),6,1)
		draw_line(cr.position+Vector2(5,2),Vector2(cr.end.x-5,cr.position.y+2),Color(0.08,0.04,0.02,0.30),1.5)
		draw_line(Vector2(cr.position.x+5,cr.end.y-2),cr.end-Vector2(5,2),Color(1.0,0.93,0.76,0.18),1.2)
	var preview=null
	var legal=false
	if drag and inside:
		preview=drag.obj.duplicate()
		preview.pos=tile()-drag.offset
		preview.rot=drag.rot
		legal=can_drop(preview.pos)
		hovered=preview
	for b in active(true):
		if drag and b.id==drag.obj.id: continue
		paint_piece(b)
	if preview and bag(preview.k): paint_piece(preview,true,legal)
	for o in active():
		if drag and o.id==drag.obj.id: continue
		paint_piece(o)
	if preview and not bag(preview.k): paint_piece(preview,true,legal)

	if offer_matches:
		for i in offer_matches.size():
			for o in offer_matches[i].copies:
				var col=FIRE if o.lock else MINT
				edge_mask(o.pos,shape(o.k,o.rot),col,3.5)
				var mark=GRID+Vector2(cells(o)[0])*CELL+Vector2(11,11)
				draw_circle(mark,10.5,INK)
				draw_arc(mark,10,0,TAU,24,col,1.8,true)
				label(str(i+1),mark.x-10,mark.y,12,col,20,true,1)
	else:
		draw_crafting_lines()

	if drag and not bag(drag.obj.k):
		var mates=partner_ids_for(drag.obj.k)
		if mates:
			var pulse=0.55+0.45*sin(clock*6.0)
			for o in active():
				if o.id!=drag.obj.id and not o.lock and o.k in mates:
					edge_mask(o.pos,shape(o.k,o.rot),Color(GOLD,pulse),3.5)
					var mc=piece_center(o)
					pill(mc.x-26,mc.y-22,"可合成",GOLD,11,Color(INK,0.92))

	var inspect_obj=drag.obj if drag else (hovered if inside else null)
	if inspect_obj and not bag(inspect_obj.k) and not bag_mode:
		var map_now=board_map()
		if drag:
			for c in cells(drag.obj):
				if map_now.has(c) and map_now[c].id==drag.obj.id: map_now.erase(c)
		for other in active():
			if other.id==inspect_obj.get("id",-1): continue
			var orows=star_rows(other,map_now)
			for ri in orows.size():
				var orow=orows[ri]
				if not star_kind(inspect_obj.k,orow.rule[1]): continue
				var want_col=GOLD if ri==0 else CYAN
				for pt in orow.points:
					if not BOARD.has_point(pt): continue
					if drag or not inside:
						var cp=GRID+Vector2(pt)*CELL
						var has_other=map_now.has(pt) and map_now[pt].id!=inspect_obj.get("id",-1)
						if has_other: continue
						var glow=0.18+0.12*sin(clock*5.5)
						draw_rect(Rect2(cp+Vector2(3,3),Vector2.ONE*(CELL-6)),Color(want_col,glow))
						draw_rect(Rect2(cp+Vector2(3,3),Vector2.ONE*(CELL-6)),Color(want_col,0.72),false,1.8)
						if drag:
							var mk=cp+Vector2(14,14)
							if ri==0: draw_star(mk,8.5,GOLD)
							else: draw_diamond(mk,8.5,CYAN)

	if inside and hovered:
		var map=board_map()
		if drag:
			for c in cells(drag.obj):
				if map.has(c) and map[c].id==drag.obj.id: map.erase(c)
		if bag(hovered.k):
			for member in bag_targets(hovered,map).values():
				edge_mask(member.pos,shape(member.k,member.rot),MINT,3.0)
		else:
			for b in bags_for(hovered):
				edge_mask(b.pos,shape(b.k,b.rot),Color(MINT,0.9),2.6)
		var rows=star_rows(hovered,map)
		for i in rows.size():
			var row=rows[i]
			for dest in row.points:
				if not BOARD.has_point(dest): continue
				var p=GRID+Vector2(dest)*CELL
				var match_here=dest in row.matches
				if not match_here and map.has(dest) and row.targets.has(map[dest].id): continue
				var mark=p+Vector2.ONE*CELL/2
				if map.has(dest) or bag(hovered.k): mark=p+Vector2(CELL-15,15)
				if i==0:
					var star_c=Color("ffe44d") if match_here else Color("a3d0f0")
					if match_here:
						draw_rect(Rect2(p+Vector2(2,2),Vector2.ONE*(CELL-4)),Color(GOLD,0.22))
						draw_circle(mark,15.5,Color(GOLD,0.28))
					draw_star(mark,12.5 if match_here else 10.5,star_c)
				else:
					var dia_c=Color("6ce8ff") if match_here else Color("a6c3d6")
					if match_here:
						draw_rect(Rect2(p+Vector2(2,2),Vector2.ONE*(CELL-4)),Color(CYAN,0.20))
						draw_circle(mark,15.0,Color(CYAN,0.28))
					draw_diamond(mark,12.5 if match_here else 10.5,dia_c)

	if bag_mode:
		box(Rect2(GRID.x+64,GRID.y+8,304,28),Color(INK,0.9),GOLD,8,1)
		label("整理皮包模式 · 装备已虚化，按 Tab 返回",GRID.x+64,GRID.y+22,13,GOLD,304,true)

func star_preview(o,rows,origin_pt):
	var low=Vector2i.ZERO
	var high=bounds(o.k,o.rot)-Vector2i.ONE
	for row in rows:
		for dest in row.points:
			low=low.min(dest-o.pos)
			high=high.max(dest-o.pos)
	var size=high-low+Vector2i.ONE
	var step=min(14.5,64.0/size.x,50.0/size.y)
	var corner=origin_pt-Vector2(size)*step/2-Vector2(low)*step
	for c in shape(o.k,o.rot):
		box(Rect2(corner+Vector2(c)*step+Vector2.ONE,Vector2.ONE*(step-2)),MINT,INK,2,1)
	for i in rows.size():
		var row=rows[i]
		for dest in row.points:
			var middle=corner+(Vector2(dest-o.pos)+Vector2.ONE*0.5)*step
			var active_slot=o.pos==POCKET or dest in row.matches
			if i==0: draw_star(middle,step*0.44,GOLD if active_slot else Color("9ecae8"))
			else: draw_diamond(middle,step*0.44,CYAN if active_slot else Color("9ebcd0"))

func rule_text(row):
	var r=row.rule
	var icon_sym="★" if row.idx==0 else "◆"
	if r.size()>6: return icon_sym+" "+r[6]
	var target={"成品":"成品武器","直击":"直击武器","地面":"火墙与水洼","电击":"雷电武器"}.get(r[1],r[1])
	if r[5]>1: target="%d件%s"%[r[5],target]
	var unit="" if r[3] in ["生命","首击","金币"] else "%"
	if r[2]=="自身": return "每件%s%s为自身提供%s +%d%s"%[icon_sym,target,r[3],r[4],unit]
	if r[2]=="角色":
		var reward="每波金币" if r[3]=="金币" else ("最大生命" if r[3]=="生命" else r[3])
		return "%s %s%s，%s +%d%s"%[icon_sym,"放入" if r[5]==1 else "集齐",target,reward,r[4],unit]
	return "%s %s获得%s +%d%s"%[icon_sym,target,r[3],r[4],unit]

func hover_card(o):
	var pos=Vector2(mouse.x+24 if mouse.x<720 else mouse.x-444,clampf(mouse.y-200,20,480))
	details(o,pos-Vector2(998,86))

func details(source,offset=Vector2.ZERO,craft_warn=""):
	var o=source.duplicate()
	var k=o.k
	if not o.has("id"): o.id=-1
	if not o.has("pos"): o.pos=POCKET
	if not o.has("rot"): o.rot=0
	var placed=o.pos!=POCKET
	var is_preview=drag and o.id==drag.obj.id and placed
	if is_preview and not can_drop(o.pos): placed=false
	var saved=items
	if is_preview and placed:
		items=items.filter(func(a):return a.id!=o.id)
		items.append(o)
	var rows=star_rows(o,board_map() if placed else {})
	for ri in rows.size(): rows[ri].idx=ri
	var links=constellation() if placed else {}
	var g=GRADES[k]
	var line_c=CARD_LINE[g]

	draw_set_transform(offset)
	draw_bp_card(Rect2(998,86,412,396),g,true)

	draw_set_transform(Vector2.ZERO)
	item_art(k,Vector2(1038,136)+offset,46.0/max(bounds(k).x,bounds(k).y),o.rot)
	draw_set_transform(offset)
	title_label(NAMES[k],998,128,23,PALE,412,5)
	var sub_txt="%d 格"%shape(k).size()
	if weapon(k) and size_bonus(k): sub_txt+=" · 占格 +%d%%"%size_bonus(k)
	if k in PRODUCT: sub_txt+=" · "+recipe_tag(k)
	if o.has("price"): sub_txt+=" · 售价 %d 金"%o.price
	elif o.has("cost") and k!=29: sub_txt+=" · 卖出 +%d 金"%(o.cost/2)
	if o.get("lock",false): sub_txt+=" · 已锁"
	label(sub_txt,998,153,12,Color(PALE,0.82),412,false,2)
	if rows.size()>0:
		box(Rect2(1332,108,66,54),Color(INK,0.34),Color(line_c,0.6),8,1)
		star_preview(o,rows,Vector2(1365,135))

	var cur_y=168.0
	draw_line(Vector2(1014,cur_y),Vector2(1394,cur_y),line_c,1.5)

	if weapon(k):
		var w=stats(o,links) if placed else {power=base_power(k),cd=CD[k],reach=RANGE[k],nail=0,area=1.0,pierce=0}
		var dmg_base=base_power(k)
		var dmg_now=float(w.power)
		var mult=VOLLEY_SIZE.get(k,1)
		var dps=direct_dps(k,dmg_now,w.cd)
		var dmg_val=fmt(dmg_now)+("×%d"%mult if mult>1 else "")+(" +%d首击"%w.nail if w.nail else "")+" (%s/s)"%fmt1(dps)
		var dmg_col=MINT if (dmg_now>dmg_base+0.01 or w.nail>0) else GOLD
		var cd_val=fmt(w.cd)+"s"
		if placed and w.spd>0:
			cd_val+=" · 攻速 +%s%%"%fmt(w.raw_spd)
			if w.spd<w.raw_spd: cd_val+=" → +%s%%"%fmt(w.spd)
		var cd_col=MINT if w.cd<CD[k]-0.005 else GOLD
		var rng_val=fmt(w.reach)+(" 格" + (" · 穿透+%d"%w.pierce if w.get("pierce",0)>0 else ""))
		if placed and w.raw_area>0:
			rng_val+=" · 范围 +%s%%"%fmt(w.raw_area)
			if w.area_pct<w.raw_area: rng_val+=" → +%s%%"%fmt(w.area_pct)
		elif placed and w.raw_reach>w.reach_pct:
			rng_val+=" · +%s%% → +%s%%"%[fmt(w.raw_reach),fmt(w.reach_pct)]
		var rng_col=MINT if (w.reach>RANGE[k]+0.01 or w.get("pierce",0)>0 or w.area>1.0) else GOLD

		var stat_rows=[
			["伤害：" if base(k)!=1 else "灼烧：","sword",dmg_val,dmg_col],
			["冷却：","clock",cd_val,cd_col],
			["射程：","target",rng_val,rng_col]
		]
		for sr in stat_rows:
			cur_y+=15.0
			label(sr[0],1018,cur_y,15,PALE,0,true,3)
			draw_mini(sr[1],Vector2(1132,cur_y),15)
			label(sr[2],1148,cur_y,14,sr[3],0,true,3)
			cur_y+=14.0
			draw_line(Vector2(1014,cur_y),Vector2(1394,cur_y),line_c,1.3)
		cur_y+=12.0
		var dtxt=DESC[k]
		cur_y=draw_rich_wrap(dtxt,1018,cur_y,372,14,PALE,20,2)
	else:
		cur_y+=14.0
		var dtxt="熔炉炉火已用尽，包内成品伤害依然 +15%。" if o.get("used",false) else DESC[k]
		# Star rows below already describe the conditional effects. Mixed accessories
		# put their permanent bonus in the first sentence of the handbook summary.
		if rows:
			if k in [8,9,10,11,12,52,92,94,96,98,106,108,121,124,125]: dtxt=""
			else: dtxt=dtxt.get_slice("。",0)+"。"
		if dtxt: cur_y=draw_rich_wrap(dtxt,1018,cur_y,372,15,PALE,22,3)
		if risk_text(k):
			label("代价  "+risk_text(k),1018,cur_y+5,14,RED,0,true,2)
			cur_y+=24
		if placed:
			var matched=[]
			if bag(k):
				matched=bag_targets(o,board_map()).values().map(func(a):return NAMES[a.k])
			else:
				var ids=[]
				for row in rows:
					for a in row.targets.values():
						if a.id not in ids: ids.append(a.id)
				for a in active():
					if a.id in ids: matched.append(NAMES[a.k])
			if matched:
				var ml="匹配目标："+"、".join(matched)
				if ml.length()>24: ml=ml.left(22)+"…"
				label(ml,1018,cur_y+4,13,MINT,0,true,2)
				cur_y+=22.0

	for ri in rows.size():
		if cur_y>364: break
		var row=rows[ri]
		var rtxt=rule_text(row)
		var st=""
		if placed:
			var n=row.targets.size()
			if row.ready: st=("生效×%d"%n) if row.rule.size()<=6 and row.rule[5]==1 else "已联动"
			elif row.rule[2]=="联动" and n>0: st="缺★"
			else: st="%d/%d"%[n,row.rule[5]]
		cur_y=draw_rich_wrap(rtxt,1018,cur_y+2,318 if st!="" else 372,13,PALE,19,2)
		if st!="":
			var sc=(GOLD if ri==0 else CYAN) if row.ready else MUTED
			label_right(st,1392,cur_y-17,12,sc,true,2)

	var gl=glossary_for(k)
	var showed_gl=false
	if gl and cur_y<=368:
		var gy=max(cur_y+4,362.0)
		if gy-cur_y>34.0:
			var mid_y=(cur_y+gy)*0.5-4.0
			draw_line(Vector2(1070,mid_y),Vector2(1184,mid_y),Color(line_c,0.42),1.5,true)
			draw_line(Vector2(1224,mid_y),Vector2(1338,mid_y),Color(line_c,0.42),1.5,true)
			var dp=Vector2(1204,mid_y)
			draw_colored_polygon(PackedVector2Array([dp+Vector2(0,-5),dp+Vector2(6,0),dp+Vector2(0,5),dp+Vector2(-6,0)]),Color(CARD_TRIM[g],0.48))
		draw_mini(gl[0],Vector2(1024,gy),13)
		draw_rich_wrap(gl[1],1036,gy,358,12,Color(PALE,0.92),16,1)
		showed_gl=true

	draw_line(Vector2(1014,382),Vector2(1394,382),line_c,1.5)
	if craft_warn!="":
		box(Rect2(1014,388,380,46),Color("4a1816"),RED,8,1)
		label_wrap(craft_warn,1024,404,360,13,PALE,18,true,2,2)
	else:
		var foot_y=398.0
		var wrote_extra=false
		if placed and not bag(k):
			var sources=bags_for(o)
			if sources:
				var short={24:"攻速+14%",25:"生命+2",26:"射程+20%",27:"4击补射",28:"伤害+15%",29:"生命+1",43:"4击减冷",44:"5击加盾",45:"4杀回血"}
				if links.get(o.id,{}).get("穿透",0)>0: short[26]="射程+20% 穿透+1"
				var bonus="包内加成："+" · ".join(sources.map(func(b):return NAMES[b.k]+short[b.k]))
				if bonus.length()>28: bonus="包内："+" · ".join(sources.map(func(b):return short[b.k]))
				label(bonus,1018,foot_y,12,MINT,0,true,2)
				foot_y+=20.0
				wrote_extra=true
		var notes=[]
		for i in PAIRS.size():
			if k in PAIRS[i]: notes.append("+"+NAMES[PAIRS[i][1-PAIRS[i].find(k)]]+"→"+NAMES[PRODUCT[i]])
		if k in PRODUCT:
			var ing=PAIRS[PRODUCT.find(k)]
			var recipe="配方  "+NAMES[ing[0]]+" + "+NAMES[ing[1]]
			if notes: recipe+="    再锻 "+notes[0]
			label(recipe,1018,foot_y,12,GOLD,0,true,2)
			foot_y+=20.0
			wrote_extra=true
		elif notes:
			var nstr="图鉴配方  "+" ".join(notes.slice(0,min(2,notes.size())))+("  等%d种"%notes.size() if notes.size()>2 else "")
			var nfs=11 if nstr.length()>26 else 12
			label(nstr,1018,foot_y,nfs,GOLD,0,true,2)
			foot_y+=20.0
			wrote_extra=true
		if gl and not showed_gl and foot_y<=422:
			draw_mini(gl[0],Vector2(1024,foot_y+1),13)
			draw_rich_wrap(gl[1],1036,foot_y+1,356,12,Color(PALE,0.92),16,1 if wrote_extra else 2)

	draw_line(Vector2(1014,442),Vector2(1394,442),line_c,1.5)
	draw_mini("orb",Vector2(1062,461),20)
	var grade_text=GRADE_NAMES[g]
	if weapon(k): grade_text+=" · 威力 %d%%"%GRADE_POWER_PCT[g]
	label(grade_text,1080,461,14 if weapon(k) else 16,grade_color(k),0,true,4)
	var tags=item_tags(k)
	var type_icon="bag" if bag(k) else ("sword" if weapon(k) else ("shield" if "防具" in tags else "coin"))
	var type_str=" · ".join(tags.slice(0,min(3,tags.size())))
	var tw=bold.get_string_size(type_str,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
	draw_mini(type_icon,Vector2(1368-tw-14,461),15)
	label_right(type_str,1376,461,14,PALE,true,4)

	items=saved
	draw_set_transform(Vector2.ZERO)

func draw_offer_matches():
	if not offer_matches:
		box(Rect2(1006,511,394,143),CARD,BRASS,10,1)
		label("背包中暂无匹配材料",1006,560,17,PALE,394,true)
		label("暂存仓库中的物品不参与自动锻造",1006,602,13,MUTED,394)
		return
	label("背包可配对",1008,507,18,GOLD,0,true,3)
	label_right("买入后相邻摆放 · 橙色需先解锁",1400,507,12,MUTED)
	for i in offer_matches.size():
		var m=offer_matches[i]
		var col=MINT if m.available else FIRE
		var two_cols=offer_matches.size()>4
		var x=1006+(i%2)*200 if two_cols else 1006
		var y=529+(i/2 if two_cols else i)*36
		var width=194 if two_cols else 394
		box(Rect2(x,y,width,33),CARD,Color(col,0.65),7,1)
		label(str(i+1),x+3,y+16,13,col,18,true,2)
		var mate=NAMES[m.mate]
		var name_col=grade_color(m.mate)
		if two_cols:
			label(mate,x+24,y+16,12 if mate.length()<=4 else 11,name_col,61,true,2)
			label("→",x+85,y+16,13,col,16,true,2)
			label(NAMES[m.product],x+103,y+16,13,grade_color(m.product),86,true,2)
		else:
			icon(m.mate,Vector2(x+42,y+16),24)
			label(mate,x+62,y+16,14,name_col,0,true,2)
			label("→",x+155,y+16,16,col,20,true,2)
			icon(m.product,Vector2(x+201,y+16),26)
			label(NAMES[m.product],x+222,y+16,14,grade_color(m.product),0,true,2)
			var status="已锁" if not m.available else "可用 ×%d"%m.available
			label_right(status,x+382,y+16,12,col,true,2)

const THREAT_CARD=Rect2(1006,690,394,94)
const ELITE_TIPS=["锁定方向后冲锋，横移避开红线","正面扇射七枚蜂针，从两侧绕开","十向环射，每次偏转半个间隔","双炮夹击，离开两处落点"]

func draw_elite_preview():
	draw_bp_card(Rect2(998,86,412,396),0,true)
	var kinds=elite_kinds()
	var extra=hero_stats().extra_health
	label("精英虫群  ·  第 %d 波"%(wave+1),1018,118,20,GOLD,0,true,4)
	label_right("共 %d 只"%elite_count(),1388,118,16,PALE,true,3)
	var step=288.0/kinds.size()
	for i in kinds.size():
		var k=kinds[i]
		var spec=ELITES[k]
		var y=146+step*(i+0.5)
		box(Rect2(1016,y-step*0.5+2,376,step-4),Color(INK,0.45),Color(BRASS,0.6),9,1)
		elite_portrait(k,Vector2(1060,y),minf(76,step-10))
		label(spec.title,1110,y-12,16,GOLD,0,true,3)
		var life_text=str(roundi(mob_health(0,spec.hp,extra)))
		if wave==9: life_text+="～%d"%roundi(mob_health(TIME[wave],spec.hp,extra))
		label_right("生命 "+life_text,1380,y-12,13,MINT,true,2)
		label(ELITE_TIPS[spec.frame],1110,y+13,13,PALE,0,false,2)
	label("金色菱标  ·  可冻结、可击退，存活到波末即可",998,455,13,PALE,412,false,2)

func draw_info():
	var o=hovered
	if drag and not BOARD_RECT.has_point(mouse):
		o=drag.obj.duplicate()
		o.rot=drag.rot
		o.pos=POCKET
	var show_elites=elite_count()>0 and not drag and THREAT_CARD.has_point(mouse)
	if show_elites:
		draw_elite_preview()
	elif o:
		details(o)
	else:
		draw_bp_card(Rect2(998,86,412,396),0,true)
		var cur_h=HEROES[hero_id]
		label(cur_h.name+" · 配装概览",998,126,21,GOLD,412,true,5)
		draw_line(Vector2(1016,150),Vector2(1392,150),CARD_LINE[0],1.5)
		draw_rich_wrap(cur_h.desc,1018,160,374,12,PALE,16,3)
		var worn=active()
		var w_cnt=worn.filter(func(a):return weapon(a.k)).size()
		var a_cnt=worn.size()-w_cnt
		var b_cnt=active(true).size()
		var ready_stars=0
		var bmap=board_map()
		for it in worn:
			for r in star_rows(it,bmap):
				if r.ready: ready_stars+=r.matches.size()
		var stats_mini=[["武器",w_cnt,GOLD],["配件",a_cnt,CYAN],["皮包",b_cnt,MINT],["星位",ready_stars,FIRE]]
		for i in 4:
			var mx=1016+i*95
			box(Rect2(mx,206,88,54),Color(INK,0.34),Color(CARD_LINE[0],0.75),9,1)
			label(stats_mini[i][0],mx,221,12,MUTED,88,false,2)
			label(str(stats_mini[i][1]),mx,244,20,stats_mini[i][2],88,true,4)
		label("元素反应 · 倍率按触发直伤计算，含暴击",1018,280,14,GOLD,0,true,3)
		var reacts=[
			["fire","穿火 / 融化","穿火每敌首击 ×1.5，火击冻敌改为 ×3.5 并解冻"],
			["bolt","导电 / 超导","湿敌传电 ×1，冻敌 ×1.6，弹射 ×0.5 并破甲"],
			["ice","碎冰 / 蒸汽","锤碎冰 ×2，溅射 ×0.85，火遇水追加 ×0.65 并减速"]
		]
		for i in 3:
			var ry=298+i*46
			box(Rect2(1016,ry,376,40),Color(INK,0.30),Color(CARD_LINE[0],0.55),8,1)
			draw_mini(reacts[i][0],Vector2(1036,ry+20),16)
			label(reacts[i][1],1054,ry+13,13,PALE,0,true,2)
			draw_rich_wrap(reacts[i][2],1054,ry+30,330,12,PALE,14,1)
		draw_line(Vector2(1016,442),Vector2(1392,442),CARD_LINE[0],1.5)
		label("悬停查看星位 · 多件同种物品的星位效果可叠加",998,460,13,PALE,412,false,2)

	if hovered and hovered.has("price") and not drag and not bag(hovered.k):
		draw_offer_matches()
	else: draw_workshop()
	draw_line(Vector2(1006,680),Vector2(1402,680),BRASS,1.5)

	# Section C: Next Wave Forecast & Fight CTA
	var is_boss_wave=wave in [4,7,9]
	box(THREAT_CARD,CARD,GOLD if show_elites else (RED if is_boss_wave else BRASS),12,2 if is_boss_wave or show_elites else 1)
	label("下一波  ·  第 %d / 10 波"%(wave+1),1020,710,13,RED if is_boss_wave else MUTED,0,true,2)
	if elite_count()>0:
		pill(1178 if is_boss_wave else 1248,710,"精英 ×%d · 悬停查看"%elite_count(),GOLD,12)
	if is_boss_wave:
		pill(1324,710,"首领战",RED,12,Color("4a1816"))
	label(THREAT[wave],1020,737,20,GOLD if not is_boss_wave else RED,0,true,4)
	label_wrap(WAVE_TIPS[wave],1020,762,366,13,PALE,17,false,1)

	button(1006,796,394,74,"开始第 %d 波   ›   %d 秒"%[wave+1,TIME[wave]],["fight"],true,23)

func draw_workshop():
	# Section B: Crafting Workshop
	var all=workshop_pairs
	var chosen=workshop_choices
	ui_icon(14,Vector2(1022,508),22)
	label("合成工坊",1038,508,19,GOLD,0,true,4)
	if all.size()>0:
		pill(1124,508,"自动 %d / %d"%[chosen.size(),all.size()],MINT,12)
	if hero_id==4: label("已用" if alchemy_used else "速合×1",1218,508,13,MUTED if alchemy_used else GOLD,62,true)
	craft_page%=max(1,ceili(all.size()/2.0))
	if all.size()>2: button(1284,494,116,28,"翻页 %d"%[craft_page+1],["craftpage"],false,13)
	if not all:
		box(Rect2(1006,534,394,132),CARD,Color(BRASS,0.5),12,1)
		label("暂无可合成配方（共 %d 种配方）"%PAIRS.size(),1006,574,16,PALE,394,true,3)
		label_wrap("所有配方共边相邻后过关自动锻造。双击锁住材料，点配方指定优先。熔炉或炼金学徒可速合。",1028,604,350,13,MUTED,19,false,3)
	for i in min(2,all.size()-craft_page*2):
		var t=all[i+craft_page*2]
		var y=534+i*70
		var ok=t.key in chosen
		var rect=Rect2(1006,y,394,64)
		var over=hit(rect,["pair",t])
		box(rect,SOFT if over else CARD,FIRE if forge_ready(t) else (MINT if ok else BRASS),11,2 if (over or forge_ready(t)) else 1)
		icon(t.w.k,Vector2(1032,y+32),34)
		label("+",1051,y+32,14,MUTED,12,true)
		icon(t.a.k,Vector2(1078,y+32),30)
		label("→",1097,y+32,14,GOLD,16,true)
		icon(t.k,Vector2(1134,y+32),42)
		label(NAMES[t.k],1162,y+21,17,grade_color(t.k),0,true,3)
		var st_txt="自动锻造" if ok else "点击优先"
		if ok and t.key in picked: st_txt="优先锻造"
		st_txt=recipe_tag(t.k)+" · "+st_txt
		label(st_txt,1162,y+45,12,MINT if ok else GOLD,0,false,2)
		if forge_ready(t): button(1306,y+15,86,34,"速合",["forge",t],true,15)
		if over and not drag:
			for c in cells(t.w)+cells(t.a):
				box(Rect2(GRID+Vector2(c)*CELL,Vector2.ONE*(CELL-1)),Color.TRANSPARENT,GOLD,6,4)
			var simulated=items
			var made=t.w.duplicate()
			made.k=t.k
			made.cost+=t.a.cost
			items=items.filter(func(a):return a.id not in t.key)
			items.append(made)
			var warn="%s + %s → %s，腾出 %d 格。材料原有效果将被替换。"%[NAMES[t.w.k],NAMES[t.a.k],NAMES[t.k],shape(t.a.k).size()]
			details(made,Vector2.ZERO,warn)
			items=simulated
	if all.size()==1:
		label("过关自动锻造 · 双击材料可锁定",1006,634,13,MUTED,394)

