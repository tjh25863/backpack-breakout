extends "res://src/shop.gd"

var return_to_pause=false

func _ready():
	if not OS.has_feature("web"): Engine.max_fps=120
	get_tree().auto_accept_quit=false
	font.base_font=FONT_REG
	bold.base_font=FONT_BOLD
	title_font.base_font=FONT_TITLE
	if not OS.has_feature("web"):
		var fb=SystemFont.new()
		fb.font_names=PackedStringArray(["Noto Sans SC","Microsoft YaHei UI","Microsoft YaHei","Arial"])
		fb.font_weight=500
		var fb_bold=SystemFont.new()
		fb_bold.font_names=fb.font_names
		fb_bold.font_weight=800
		var fb_title=SystemFont.new()
		fb_title.font_names=PackedStringArray(["Noto Serif SC","Noto Sans SC","Microsoft YaHei UI"])
		fb_title.font_weight=900
		font.fallbacks=[fb]
		bold.fallbacks=[fb_bold]
		title_font.fallbacks=[bold,fb_title]
	else:
		title_font.fallbacks=[bold]
	audio_setup()

func shutdown():
	if OS.has_feature("web"): return
	bgm.stop()
	for player in sounds.values(): player.stop()
	await get_tree().create_timer(0.12).timeout
	get_tree().quit()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree(): shutdown()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and state=="field" and page=="": page="pause"

func _process(dt):
	clock+=dt
	mouse=get_global_mouse_position()
	toast_time-=dt
	if shop_fx:
		for sf in shop_fx:
			sf.p+=sf.v*dt
			sf.v*=max(0.0,1.0-dt*4.5)
			sf.t-=dt
		shop_fx=shop_fx.filter(func(sf):return sf.t>0)
	queue_redraw()

func _physics_process(dt):
	if state=="field" and page=="":
		var d=Vector2(int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
		step_battle(dt,d)

func _draw():
	buttons.clear()
	match state:
		"menu": menu()
		"choose": choose()
		"field": render_field()
		"crate": crate_view()
		"shop": shop()
		"upgrade": level_up()
		"end": ending()
	if page:
		buttons.clear()
		draw_rect(FULL,Color(0.04,0.025,0.015,0.82))
		match page:
			"pause": pause_view()
			"report": battle_log()
			"help","book": handbook()
			"forge","leave": dialog()
	if toast_time>0:
		var a=min(1.0,toast_time*2.2)
		# Keep the wave timer visible during combat notifications.
		if state=="field" and page=="":
			var lines=message.split("！",true,1)
			box(Rect2(342,10,216,62),Color(INK,0.92*a),Color(GOLD,0.88*a),12,2)
			label(lines[0]+"！" if lines.size()>1 else lines[0],346,28,15,Color(GOLD,a),208,true)
			if lines.size()>1: label(lines[1],346,52,13,Color(PALE,a),208,true)
		else:
			box(Rect2(440,14,560,48),Color(INK,0.92*a),Color(GOLD,0.88*a),12,2)
			label(message,440,38,18,Color(GOLD,a),560,true)

func crate_view():
	backdrop()
	if crate_queue.is_empty():
		advance_post_wave()
		return
	var reward=crate_queue[0]
	draw_god_rays(Vector2(720,380),520,GOLD,12,0.16)
	sprite(EXTRA_MOBS,6,3,Vector2(720,90),102)
	title_label(reward.get("title","战利品宝箱！"),0,152,40,GOLD,1440,8)
	label("%s（剩余 %d 个）"%[reward.get("sub","击败强敌赢得的免费战利品"),crate_queue.size()],0,192,18,PALE,1440,false,4)
	details({k=reward.k,cost=reward.sell_gold*2},Vector2(514-998,218-86))
	button(476,646,226,64,"免费收进背包",["crate_take"],true,21)
	button(738,646,226,64,"折现  +%d 金"%reward.sell_gold,["crate_sell"],false,21)
	label("收下后将自动装入背包空位或暂存仓库",0,742,17,MUTED,1440)

func pause_view():
	var pr=Rect2(360,130,720,636)
	panel(pr,PANEL,BRASS_HI,22,false)
	draw_brass_corners(pr,20.0)
	title_label("冒险暂停",360,198,38,GOLD,720,7)
	label("第 %d / 10 波  ·  %s  ·  %s  ·  %s"%[wave+1,THREAT[wave],diff_info().name,HEROES[hero_id].name],360,248,18,MUTED,720)
	var worn=active()
	var pointed=null
	box(Rect2(416,282,608,162),CARD,BRASS,12,1)
	label("当前背包装备（悬停查看）",416,304,14,MUTED,608)
	for i in min(18,worn.size()):
		var p=Vector2(720+(i%9-(min(9,worn.size()-i/9*9)-1)*0.5)*62,354+60*(i/9))
		icon(worn[i].k,p,48)
		if Rect2(p-Vector2.ONE*26,Vector2.ONE*52).has_point(mouse): pointed=worn[i]
	button(505,478,430,66,"继续冒险","close",true,24)
	button(505,564,430,54,"冒险图鉴与配方","help",false,20)
	button(505,638,430,54,"放弃本局","leave",false,20)
	audio_controls()
	if pointed: hover_card(pointed)

func dialog():
	var dr=Rect2(405,248,630,380)
	panel(dr,PANEL,BRASS_HI,20,false)
	draw_brass_corners(dr,18.0)
	var forging=page=="forge"
	if forging:
		icon(confirm.k,Vector2(720,330),72)
		label("立即锻造 · "+NAMES[confirm.k],405,402,30,grade_color(confirm.k),630,true)
		var source="本波随身速合" if confirm.alchemy else "熔炉炉火"
		label("消耗 %s、%s 及 1 次%s"%[NAMES[confirm.w.k],NAMES[confirm.a.k],source],405,450,18,PALE,630)
	else:
		label("确定放弃本局？",405,346,34,GOLD,630,true)
		label("当前背包装备与金币将清空，返回主菜单。",405,414,19,MUTED,630)
	button(470,516,228,58,"取消","close")
	button(742,516,228,58,"确认锻造" if forging else "返回主菜单","make" if forging else "menu",true)

var book_filter="全部"
const BOOK_TABS=["全部","一锻","二锻","三锻","双武器","双配件"]
func book_indices():
	return range(PRODUCT.size()).filter(func(i):return book_filter=="全部" or recipe_tag(PRODUCT[i])==book_filter)

func handbook():
	var hr=Rect2(88,52,1264,796)
	panel(hr,PANEL,BRASS_HI,22,false)
	draw_brass_corners(hr,22.0)
	title_label("冒险图鉴",132,102,32,GOLD,0,6)
	if page=="book":
		var pages=ceili(book_indices().size()/12.0)
		button(640,78,190,46,"翻页  %d / %d"%[book_page+1,pages],"book_next",false,17)
	button(848,78,224,46,"合成配方  ·  %d"%PAIRS.size() if page=="help" else "玩法速览","book" if page=="help" else "help",false,18)
	button(1092,78,214,46,"返回   Esc","close",false,18)
	if page=="book":
		var pointed=null
		for j in BOOK_TABS.size():
			var tab=BOOK_TABS[j]
			var n=PRODUCT.size() if j==0 else PRODUCT.filter(func(k):return recipe_tag(k)==tab).size()
			button(126+j*200,144,186,38,"%s  %d"%[tab,n],["book_filter",tab],book_filter==tab,16)
		var indices=book_indices()
		var start_idx=book_page*12
		var count=min(12,indices.size()-start_idx)
		for idx in count:
			var i=indices[start_idx+idx]
			var p=Vector2(126+idx/6*604,198+idx%6*96)
			var rect=Rect2(p,Vector2(584,84))
			var hover=rect.has_point(mouse)
			box(rect,SOFT if hover else CARD,grade_color(PRODUCT[i]) if hover else BRASS,12,2 if hover else 1)
			icon(PAIRS[i][0],p+Vector2(34,42),42)
			label("+",p.x+60,p.y+42,18,MUTED,16,true)
			icon(PAIRS[i][1],p+Vector2(98,42),38)
			label("→",p.x+124,p.y+42,18,GOLD,20,true)
			icon(PRODUCT[i],p+Vector2(170,42),54)
			if hover:
				var rel=mouse.x-p.x
				pointed={k=PAIRS[i][0] if rel<62 else (PAIRS[i][1] if rel<129 else PRODUCT[i])}
			label(recipe_tag(PRODUCT[i]),p.x+437,p.y+26,14,MUTED,70,true)
			label(NAMES[PRODUCT[i]],p.x+212,p.y+26,20,grade_color(PRODUCT[i]),0,true)
			grade_badge(PRODUCT[i],p.x+516,p.y+26)
			var item_desc=DESC[PRODUCT[i]]
			if risk_text(PRODUCT[i]): item_desc+=" "+risk_text(PRODUCT[i])
			label_wrap(item_desc,p.x+212,p.y+52,356,14,PALE,18,false,2)
		label("悬停图标查看材料或成品   ·   相邻材料过关自动锻造，冲突时可点选优先   ·   锻造后沿用左侧材料的位置与朝向",126,798,15,MUTED,1188)
		if pointed: hover_card(pointed)
		return
	var cols=[
		{
			title="自由构筑与操作",
			col=GOLD,
			items=[
				["自由混搭构筑","6 位角色与 6 把低阶初始武器任意组合，不锁死流派；商店物价随波次攀升！"],
				["整理皮包模式","左键拿起后按右键旋转，双击左键锁定。移开遮挡的装备后即可拿起下方皮包。"],
				["商店通胀与锁价","锁价商品保留原价。新货折扣前 35% 全额生效，之后递减，最高减 80%，最低 1 金。"],
				["精英虫群","第 4 波起，金色菱标精英逐波增多。犀甲冲锋，蜂群扇射，晶蝎环射，熔壳蜗双炮封路。击败宝藏金虫必掉宝箱。"]
			]
		},
		{
			title="六大跨元素反应",
			col=FIRE,
			items=[
				["穿火 · 融化","弹体穿墙后，对每个目标首次命中 ×1.5。火击中冻敌改为融化 ×3.5，消耗冻结。"],
				["导电 · 超导","电击湿敌传至 2～5 个湿敌，各 ×1。电击冻敌 ×1.6，弹至 3 敌各 ×0.5，命中者受直伤 +20%，持续 3 秒。"],
				["碎冰 · 蒸汽爆裂","锤击碎冰 ×2，周围 2 格溅射 ×0.85。火水相遇，2.8 格内追加 ×0.65，减速 50% 持续 1.8 秒，首领减速减半。"],
				["倍率怎么算","按触发那一击的直伤计算，包含暴击。溅射和弹射不会再次暴击。多件同种星位加成可以叠加。"]
			]
		},
		{
			title="叠层增益与高压生存",
			col=MINT,
			items=[
				["狂热 · 充能","狂热前 40 层每层攻速 +1.5%，之后 +0.5%。充能前 12 层每层直伤 +1，之后 +0.35，多发折算。"],
				["尖刺 · 剧毒","均无叠层上限！受击/格挡触发尖刺反伤并击退；剧毒持续无限叠层扣血，专克高血量首领！"],
				["零件与收获","每 8 零件兑换 1 金，零头保留。收获 +20% 时，40 零件可换 6 金。第 4 波起基础收入每波少 1 金。"],
				["补领与升级","漏掉的零件存入补领袋，下波双倍拾取。升级可选收获，拾取范围靠磁石等配件提高。"]
			]
		}
	]
	for i in 3:
		var c=cols[i]
		var cx=124+i*404
		box(Rect2(cx,152,384,656),CARD,BRASS,14,2)
		box(Rect2(cx+2,154,380,8),c.col,Color.TRANSPARENT,4)
		label(c.title,cx,194,23,c.col,384,true)
		for j in c.items.size():
			var iy=236+j*138
			box(Rect2(cx+18,iy,348,124),PANEL,Color(BRASS,0.55),10,1)
			label(c.items[j][0],cx+32,iy+26,18,GOLD,0,true)
			label_wrap(c.items[j][1],cx+32,iy+56,318,15,PALE,22,false,3)

func level_up():
	backdrop()
	draw_god_rays(Vector2(720,420),560,GOLD,14,0.12)
	title_label("等级提升  ·  Lv.%d"%(lvl+1),0,118,44,GOLD,1440,8)
	label(previous,0,176,20,PALE,1440,false,4)
	var hs=hero_stats()
	var cur_vals=[hs.hp,hs.dmg,hs.spd,hs.move,hs.crit,hs.harvest,hs.armor]
	for i in 3:
		var x=122+i*414
		var k=options[i]
		var tier=option_grades[i] if i<option_grades.size() else 0
		var col=GRADE_COLORS[tier]
		var amt=upgrade_val(k,tier)
		var rect=Rect2(x,236,368,442)
		var hover=hit(rect,["up",k])
		draw_bp_card(rect,tier,true)
		if hover: box(rect,Color(1,0.95,0.8,0.08),GOLD,16,3)
		label(UP_NAMES[k],x,286,26,PALE,368,true,5)
		var med=Vector2(x+184,370)
		draw_circle(med,62,Color(CARD_TRIM[tier],0.16))
		draw_circle(med,54,Color(INK,0.48))
		draw_arc(med,54,0,TAU,36,Color(CARD_TRIM[tier],0.90),3,true)
		icon(UP_ICONS[k],med,84)
		label("+%s%s"%[fmt(amt),UP_UNITS[k]],x,456,36,GOLD,368,true,6)
		var before=cur_vals[k]
		var after=before+amt
		if k==Upgrade.SPEED: after=effective_speed(hs.raw_spd+amt)
		if k==Upgrade.MOVE: after=scaled_bonus(hs.raw_move+amt,MOVE_BAND)
		if k==Upgrade.CRIT: after=min(CRIT_CAP,after)
		draw_line(Vector2(x+28,488),Vector2(x+340,488),CARD_LINE[tier],1.5)
		var prev_str="当前 %s%s   →   %s%s"%[fmt(before),UP_UNITS[k],fmt(after),UP_UNITS[k]]
		if k in [Upgrade.SPEED,Upgrade.MOVE]: prev_str="全局生效 +%s%%   →   +%s%%"%[fmt(before),fmt(after)]
		label(prev_str,x,510,16,MINT,368,true,4)
		draw_line(Vector2(x+28,532),Vector2(x+340,532),CARD_LINE[tier],1.5)
		draw_rich_wrap(UP_NOTES[k],x+30,556,308,14,PALE,21,3)
		draw_line(Vector2(x+28,622),Vector2(x+340,622),CARD_LINE[tier],1.5)
		draw_mini("orb",Vector2(x+64,648),18)
		label(GRADE_NAMES[tier]+"强化",x+80,648,16,col,0,true,4)
		label_right("点击选择 ›",x+338,648,15,GOLD if hover else PALE,true,4)
	var rcost=min(8,2+wave/3+up_rerolls*2)
	draw_coin_icon(Vector2(514,748),12.0)
	label("%d 金"%gold,536,748,20,GOLD,0,true,4)
	button(624,720,254,54,"刷新强化   %d 金"%rcost,["up_reroll"],false,19,gold<rcost)
	label("强化效果持续至本局结束",0,814,18,PALE,1440,false,4)

func battle_log():
	var br=Rect2(256,66,928,768)
	panel(br,PANEL,BRASS_HI,22,false)
	draw_brass_corners(br,20.0)
	title_label("第 %d 波战报"%(wave if state=="shop" else wave+1),302,118,32,GOLD,0,6)
	button(986,92,154,48,"返回","close",false,18)
	var react_total=data.fire+data.arc+data.ice+data.get("steam",0)+data.get("super_c",0)+data.get("melt",0)
	var cards=[
		["本波总伤害",str(roundi(data.dmg)),GOLD],
		["击败敌数  ·  含精英 %d"%data.elite_kills if data.elite_spawned else "击败敌数",str(data.kills),MINT],
		["元素反应",str(react_total),FIRE],
		["星位/背包触发","%d 次"%[data.star_hits+data.bag_hits],CYAN]
	]
	for i in 4:
		var cx=302+i*212
		box(Rect2(cx,162,198,84),CARD,BRASS,12,1)
		label(cards[i][0],cx,185,14,MUTED,198)
		label(cards[i][1],cx,220,28,cards[i][2],198,true)
	box(Rect2(302,258,836,40),CARD,Color(BRASS,0.5),10,1)
	var strip="穿火 %d · 导电 %d · 碎冰 %d · 蒸汽 %d · 超导 %d · 融化 %d · 暴击 %d · 格挡 %d"%[data.fire,data.arc,data.ice,data.get("steam",0),data.get("super_c",0),data.get("melt",0),data.get("crits",0),data.blocked]
	label(strip,302,278,14,PALE,836)
	label("武器伤害贡献榜",302,324,20,GOLD,0,true)
	if last_summary:
		var s=last_summary
		var income="基础 %d  ·  %d 零件（收获 +%d%%）兑 %d  ·  装备与角色 %d  ·  赏金 %d  ·  共 %d 金"%[s.fixed,s.gained,s.harvest,s.traded,s.bonus,s.bounty,s.rewards]
		label_right(income,1138,324,13,GOLD,true)
	var total_dmg=max(1.0,data.dmg)
	for i in min(14,report.size()):
		var col_i=i/7
		var row_i=i%7
		var p=Vector2(302+426*col_i,356+62*row_i)
		var row=report[i]
		box(Rect2(p,Vector2(410,54)),CARD,Color(BRASS,0.45),10,1)
		icon(row[0],p+Vector2(30,27),38)
		label(NAMES[row[0]],p.x+58,p.y+18,17,grade_color(row[0]),0,true)
		var pct=roundi(100.0*float(row[1])/total_dmg)
		label_right("%d  (%d%%)"%[row[1],pct],p.x+396,p.y+18,15,GOLD,true)
		bar(p.x+58,p.y+35,338,10,float(row[1])/max(1,report[0][1]),grade_color(row[0]))

func ending():
	backdrop()
	if result!="突围失败": draw_god_rays(Vector2(720,240),560,GOLD,14,0.16)
	var er=Rect2(315,78,810,744)
	panel(er,PANEL,GOLD if result!="突围失败" else RED,24,false)
	draw_brass_corners(er,22.0)
	sprite(MORE,14 if result!="突围失败" else 13,4,Vector2(720,186),132)
	title_label(result,315,296,48,RED if result=="突围失败" else GOLD,810,8)
	label("第 %d / 10 波  ·  %s难度  ·  %s + %s  ·  Lv.%d"%[wave+1,diff_info().name,HEROES[hero_id].name,NAMES[start],lvl+1],315,362,19,PALE,810)
	box(Rect2(395,402,650,156),CARD,BRASS,14,1)
	var stats_row=[
		["累计击败",str(tally.kills),MINT],
		["累计伤害",str(roundi(tally.dmg)),GOLD],
		["锻造神装",str(tally.crafted)+" 件",Color("cf8cff")]
	]
	for i in 3:
		var sx=415+i*208
		label(stats_row[i][0],sx,438,15,MUTED,196)
		label(stats_row[i][1],sx,474,28,stats_row[i][2],196,true)
	var rx=tally.get("steam",0)+tally.get("super_c",0)+tally.get("melt",0)
	label("穿火 %d  ·  导电 %d  ·  碎冰 %d  ·  跨元素反应 %d"%[tally.fire,tally.arc,tally.ice,rx],395,528,16,PALE,650)
	button(457,594,526,66,"再来一局","choose",true,25)
	button(457,684,250,54,"本波战报","report",false,19)
	button(732,684,251,54,"返回主菜单","menu",false,19)

func take_crate_item(k,cost_val):
	var o=create(k,POCKET,cost_val)
	for step in 4:
		for j in BOARD.get_area():
			var p=Vector2i(j%BOARD.size.x,j/BOARD.size.x)
			if fits(o,p,step):
				o.pos=p
				o.rot=step
				items.append(o)
				say("宝箱获得【%s】，已自动放入背包！"%NAMES[k])
				return
	items.append(o)
	say("宝箱获得【%s】，已存入暂存仓库！"%NAMES[k])

func action(a,right=false):
	if a is Array:
		match a[0]:
			"book_filter":
				book_filter=a[1]
				book_page=0
			"pick_hero":
				sel_hero=a[1]
				sound(425)
			"pick_weapon":
				sel_weapon=a[1]
				sound(425)
			"pick_diff":
				sel_diff=a[1]
				sound(425)
			"start":
				var h=a[2] if a.size()>2 else sel_hero
				var d=a[3] if a.size()>3 else sel_diff
				fresh(a[1],h,d)
				storage_page=0
				craft_page=0
				bag_mode=false
				begin()
			"up":
				apply_upgrade(a[1])
				advance_post_wave()
			"up_reroll":
				var rcost=min(8,2+wave/3+up_rerolls*2)
				if gold>=rcost:
					gold-=rcost
					up_rerolls+=1
					roll_upgrades()
					sound(660)
				else: say("金币不足")
			"crate_take":
				if crate_queue:
					var rw=crate_queue.pop_front()
					take_crate_item(rw.k,rw.sell_gold*2)
					sound(1200)
				advance_post_wave()
			"crate_sell":
				if crate_queue:
					var rw=crate_queue.pop_front()
					gold+=rw.sell_gold
					say("宝箱折现 +%d 金"%rw.sell_gold)
					sound(910)
				advance_post_wave()
			_: shop_click(a,right)
		return
	if drag:
		drag=null
		return
	match a:
		"pick_random":
			sel_hero=randi()%HEROES.size()
			sel_weapon=START_WEAPONS.pick_random()
			sound(660)
		"menu","choose":
			page=""
			state=a
			return_to_pause=false
			toast_time=0
		"help","book","leave","pause","report":
			if page=="pause" and a in ["help","leave"]: return_to_pause=true
			if a=="book":
				book_page=0
				book_filter="全部"
			page=a
		"book_next":
			book_page=(book_page+1)%max(1,ceili(book_indices().size()/12.0))
		"exit": shutdown()
		"close":
			page="pause" if return_to_pause else ""
			return_to_pause=false
		"music":
			music=not music
			bgm.stream_paused=not music
			if music and not bgm.playing and DisplayServer.get_name()!="headless": bgm.play()
		"sfx": sfx=not sfx
		"make":
			var fx_pos=piece_center(confirm.w)
			combine(confirm)
			tally.crafted+=1
			spawn_shop_burst(fx_pos,GOLD,14)
			say("锻造完成："+NAMES[confirm.k])
			page=""
			sound(1200)

func _input(e):
	if music and not bgm.playing and not bgm.stream_paused and DisplayServer.get_name()!="headless":
		if (e is InputEventMouseButton and e.pressed) or (e is InputEventKey and e.pressed):
			bgm.play()
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE:
			if drag: drag=null
			elif page: action("close")
			elif state in ["field","shop"]: page="pause"
			elif state=="choose": state="menu"
		elif e.keycode==KEY_F11:
			get_window().mode=Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		elif state=="shop" and not page:
			if e.keycode in [KEY_Q,KEY_E,KEY_R]:
				if drag: rotate_drag(-1 if e.keycode==KEY_Q else 1)
				else: quick_rotate_hover(-1 if e.keycode==KEY_Q else 1)
			elif e.keycode==KEY_TAB:
				bag_mode=not bag_mode
				drag=null
				say("已切换到「整理皮包」模式" if bag_mode else "已返回「摆放装备」模式")
				sound(425)
			elif e.keycode==KEY_Z and e.ctrl_pressed and not drag: shop_click(["undo"],false)
	if e is InputEventMouseButton and e.button_index in [1,2]:
		mouse=e.position
		if not e.pressed:
			if drag and e.button_index==1 and origin.distance_to(mouse)>9:
				if BOARD_RECT.has_point(mouse): drop(tile()-drag.offset)
				elif VAULT.has_point(mouse): drop(POCKET)
				elif SELL_RECT.has_point(mouse) or (drag.slot<0 and SHOP_PANEL.has_point(mouse)): sell()
			return
		if e.button_index==MOUSE_BUTTON_RIGHT:
			if state=="shop" and not page:
				if drag: rotate_drag(1)
				else: right_click_shop()
			return
		for i in range(buttons.size()-1,-1,-1):
			var b=buttons[i]
			if b[0].has_point(mouse):
				sound(425)
				if state=="shop" and not page and b[1] is Array and lock_click(b[1],e.double_click):
					buttons.clear()
					return
				action(b[1])
				buttons.clear()
				return
		if drag: drag=null
