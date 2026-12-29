extends "res://src/rules.gd"

const ARENA=Rect2(0,0,24,16)
var hero=Vector2(12,8)
var face=1
var moving=false
var aim_dir=Vector2.RIGHT
var aim_icon=0
var shot_timer=0.0
var step_dust_cd=0.0
var pickup_glow=0.0
var shield_flash=0.0
var hp=30
var life=30
var inv=0.0
var speed=4.5
var pickup_range=1.5
var crit_rate=0.0
var crit_mult=1.65
var armor=0
# Reaction ratios use the triggering direct hit before overkill, including its crit.
const IGNITE_HIT=1.5
const MELT_HIT=3.5
const SHATTER_HIT=2.0
const SHATTER_SPLASH=0.85
const CONDUCTION_JUMP=1.0
const SUPER_HIT=1.6
const SUPER_JUMP=0.5
const STEAM_SPLASH=0.65
const STEAM_RADIUS=2.8
const STEAM_SLOW_TIME=1.8
const STEAM_INTERVAL=0.5
var heat=0
var empower=0
var spikes=0
var heal=0.0
var bandage=0
var magnet=0
var crystal=0
var enemies=[]
var drops=[]
var bullets=[]
var hazards=[]
var bomb_zones=[]
var lasers=[]
var acid_pools=[]
var particles=[]
var decals=[]
var shake=0.0
var volley_gap=0.0
var volley_index=0
const FAN=[-0.35,0.0,0.35]
const FAN5=[-0.52,-0.26,0.0,0.26,0.52]
const STRAIGHT=[0.0]
var zones=[]
var effects=[]
var weapons=[]
var triggers={}
var weapon_ids={}
var activations=[]
var shield=0
var link_note=""
var link_time=0.0
var queue=[]
var elite_times=[]
const RAM_DISTANCE=7.8
const HORNET_FAN=[-0.60,-0.40,-0.20,0.0,0.20,0.40,0.60]
const SCORPION_SPOKES=10
var warns=[]
var elapsed=0.0
var swarm_time=0.0
var spawn_gap=0.4
var buckets={}
var gained=0
var wave_stats={}
var boss=null
var bosses=[]
var beetle_times=[]
var data={}
var result=""
var previous=""
var last_summary={}
var sfx=true
var music=true
var bgm=AudioStreamPlayer.new()
var sounds={}
var last_snd={}
var acid_tick=0.0
var spike_cd=0.0
var counter_cd=0.0
var hero_procs=0
var cross_count=0

func hero_feedback():
	match hero_id:
		0: return "拾荒急救  %d / 12"%(gained%12)
		1: return "跨包武器  %d 把"%cross_count
		2: return "格挡反击  "+("就绪" if counter_cd<=0 else "%.1f 秒"%counter_cd)
		3: return "额外齐射  %d 轮"%hero_procs
		4: return "炼金强化  %d / 6"%mini(6,tally.crafted)
		5: return "藏金暴击  +%d%%"%mini(20,gold/2)
	return ""

func charge_damage():
	return min(12,empower)+max(0,empower-12)*0.35

func heat_speed():
	return 1.0+min(40,heat)*0.015+max(0,heat-40)*0.005

func patch_up():
	hp=mini(life,hp+1)
	shield+=2
	shield_flash=0.22
	hero_procs+=1
	fx(0,hero+Vector2(0,-0.45),hero,Color("7de9be"),0.55,"拾荒急救",0.0,true)


const MOB_COLORS=[
	Color("7ee8a3"),Color("e84a43"),Color("f7c73b"),Color("b46cff"),
	Color("6ce5a0"),Color("8ba8c4"),Color("ff8833"),Color("ff4455"),
	Color("d17eff"),Color("ff7338"),Color("ff3b6b"),Color("76ff4d"),
	Color("ffd84a"),Color("e85cff"),
	Color("ff6144"),Color("46e8df"),Color("db77ff"),Color("ff9a37")
]

func audio_setup():
	add_child(bgm)
	bgm.stream=preload("res://assets/theme.mp3")
	bgm.stream.loop=true
	bgm.volume_db=-7
	if DisplayServer.get_name()!="headless" and not OS.has_feature("web"): bgm.play()
	for f in [160,245,425,660,910,1200,86,1420]:
		var player=AudioStreamPlayer.new()
		var sample=AudioStreamWAV.new()
		var pcm=PackedByteArray()
		var n=3400 if f<200 else 1700
		pcm.resize(n*2)
		for i in n:
			var t=float(i)/n
			var pitch=f*(1.0+t*(0.28 if f>500 else -0.35))
			pcm.encode_s16(i*2,int(4600*min(1.0,t*42)*pow(1.0-t,2.8)*sin(TAU*pitch*i/22050.0)))
		sample.format=AudioStreamWAV.FORMAT_16_BITS
		sample.mix_rate=22050
		sample.data=pcm
		add_child(player)
		player.stream=sample
		sounds[f]=player

func sound(f):
	if not sfx or not sounds.has(f): return
	var now=Time.get_ticks_msec()
	if now-last_snd.get(f,-1000)>55:
		sounds[f].play()
		last_snd[f]=now

func add_shake(power):
	shake=min(0.68,max(shake,power))

# Rich typed particles: kind 0=glow orb, 1=rotating shard, 2=velocity spark line, 3=rising soft smoke/cloud
func emit_p(p,v,col,size,life,kind=0,drag=4.2):
	if particles.size()>190: return
	particles.append({p=p,v=v,col=col,size=size,t=life,life=life,kind=kind,drag=drag,rot=randf()*TAU,spin=randf_range(-10.0,10.0)})

func burst(p,col,count=5,kind=1,spd_lo=1.8,spd_hi=5.4,sz_lo=3.2,sz_hi=6.5,life=0.38):
	for i in count:
		var ang=randf()*TAU
		var spd=randf_range(spd_lo,spd_hi)
		emit_p(p,Vector2.from_angle(ang)*spd,col,randf_range(sz_lo,sz_hi),life*randf_range(0.75,1.25),kind)

func burst_cone(p,dir,spread,col,count=5,kind=2,spd_lo=3.5,spd_hi=7.2):
	for i in count:
		var v=dir.rotated(randf_range(-spread,spread))*randf_range(spd_lo,spd_hi)
		emit_p(p,v,col,randf_range(3.0,5.5),randf_range(0.18,0.34),kind,5.5)

func emit_cloud(p,col,count=6,rad_spread=0.6,sz_lo=9.0,sz_hi=17.0,life=0.52):
	for i in count:
		var off=Vector2.from_angle(randf()*TAU)*randf_range(0.0,rad_spread)
		var v=off.normalized()*randf_range(0.6,2.0)+Vector2(0,-randf_range(0.4,1.2))
		emit_p(p+off,v,col,randf_range(sz_lo,sz_hi),life*randf_range(0.8,1.2),3,2.5)

func add_decal(kind,p,r,col,t=1.8):
	if decals.size()>=44: decals.pop_front()
	decals.append({kind=kind,p=p,r=r,col=col,t=t,life=t,seed=randf()*TAU})

func make_bolt(from,to,segs=5,jitter=0.28):
	var pts=[from]
	var diff=to-from
	var perp=diff.normalized().orthogonal() if diff.length_squared()>0.0001 else Vector2.UP
	for i in range(1,segs):
		var u=float(i)/segs
		pts.append(from.lerp(to,u)+perp*randf_range(-jitter,jitter))
	pts.append(to)
	var branch=[]
	if segs>=4:
		var mid=pts[segs/2]
		branch=[mid,mid+diff.normalized().rotated(randf_range(-0.9,0.9))*0.55]
	return [pts,branch]

func fx_bolt(from,to,col,t=0.22):
	var bolt=make_bolt(from,to,5,0.26)
	effects.append({k=1,p=from,to=to,color=col,t=t,length=t,pts=bolt[0],branch=bolt[1],txt="",rad=0.0,big=false})
	burst(to,col,3,2,2.2,5.0,2.5,4.2,0.22)

func fx_boom(p,r,col,t=0.38):
	effects.append({k=4,p=p,to=p,color=col,t=t,length=t,txt="",rad=r,big=true})
	add_decal(0,p,r*0.82,Color(0.08,0.05,0.04,0.48),2.2)
	burst(p,Color("fff0a6"),6,2,3.5,8.5,3.5,6.0,0.32)
	burst(p,col,8,1,2.2,6.5,4.0,7.2,0.42)
	emit_cloud(p,Color(0.35,0.28,0.25,0.65),5,r*0.35,10.0,18.0,0.55)

func fx_star_hit(p,col,rad=0.75,t=0.22):
	effects.append({k=5,p=p,to=p,color=col,t=t,length=t,txt="",rad=rad,big=true})

func fx(k,p,to,color,t=0.22,txt="",rad=0.0,big=false):
	if k==0 and not big and effects.size()>72: return
	effects.append({k=k,p=p,to=to,color=color,t=t,length=t,txt=txt,rad=rad,big=big})

func add_buff(kind,amt):
	match kind:
		"狂热": heat+=amt
		"充能": empower+=amt
		"尖刺": spikes+=amt

func begin():
	pending=planned()
	counter_cd=0.0
	hero_procs=0
	cross_count=0
	aim_dir=Vector2.RIGHT
	shot_timer=0.0
	step_dust_cd=0.0
	pickup_glow=0.0
	shield_flash=0.0
	face=1
	picked=[]
	state="field"
	history.clear()
	hero=Vector2(12,8)
	boss=null
	bosses.clear()
	beetle_times.clear()
	shake=0.0
	acid_tick=0.0
	spike_cd=0.0
	for a in [weapons,enemies,drops,bullets,hazards,bomb_zones,lasers,acid_pools,zones,effects,warns,queue,particles,decals]: a.clear()
	var worn=active()
	var events=[]
	var links=constellation(events)
	wave_stats=hero_stats(links)
	var hs=wave_stats
	last_summary={}
	weapon_ids.clear()
	triggers.clear()
	activations.clear()
	shield=hs.opening_shield
	heat=3*count_gear(51)
	empower=3*(count_gear(54)+count_gear(76))+4*count_gear(122)
	spikes=(2 if hero_id==2 else 0)+3*(count_gear(53)+count_gear(69))+4*count_gear(101)
	link_time=0.0
	for event in events:
		var when="attack"
		if event.kind=="就绪": when="freeze"
		if event.kind=="汲取": when="kill"
		for id in event.from_ids:
			if not triggers.has(id): triggers[id]={}
			if not triggers[id].has(when): triggers[id][when]=[]
			triggers[id][when].append(event)
	life=hs.hp
	speed=4.5*(1.0+hs.move*0.01)
	pickup_range=hs.pickup
	crit_rate=hs.crit*0.01
	crit_mult=1.95 if hero_id==5 else 1.65
	armor=hs.armor
	magnet=count_gear(34)
	crystal=count_gear(35)+count_gear(110)
	bandage=count_gear(15)+count_gear(105)
	heal=0
	hp=life
	inv=0.0
	elapsed=0.0
	gained=0
	volley_gap=0.0
	volley_index=0
	swarm_time=0.0
	for o in worn:
		if weapon(o.k):
			var w=stats(o,links)
			w.salvo=hero_id==3 and (star_kind(o.k,"投射") or star_kind(o.k,"爆破"))
			w.rounds=0
			w.followups=[]
			w.melee=star_kind(o.k,"近战")
			if hero_id==1 and links.get(o.id,{}).get("跨包",0)>0: cross_count+=1
			weapons.append(w)
			weapon_ids[o.id]=w
	var type_map=[1,2,3,4,5,8,9,10,11]
	var counts=swarm_counts(hs.extra_enemies)
	var elite_n=mini(counts[0],elite_count())
	counts[0]-=elite_n
	for k in counts.size():
		for i in counts[k]: queue.append(type_map[k])
	queue.shuffle()
	spawn_gap=(TIME[wave]-1.25)/max(1,queue.size())
	# Normal spawns pop from the back. Timed elites take the front, including on crowded waves.
	elite_times.clear()
	var kinds=elite_kinds()
	for i in elite_n:
		if i%kinds.size()==0: kinds.shuffle()
		queue.push_front(kinds[i%kinds.size()])
		elite_times.append(2.0+(TIME[wave]-6.0)*(i+0.5)/elite_n)
	data={star_hits=0,bag_hits=0,blocked=0,kills=0,dmg=0.0,fire=0,arc=0,ice=0,steam=0,super_c=0,melt=0,crits=0,shots=0,bonus=0.0,lost=0.0,empty=0,elite=0,elite_kills=0,elite_spawned=0,peak=0,spawned=0,left=0,shooters=0,pellets=0,bullet_peak=0}
	if wave==4: spawn_wave_boss(6,2.2,1)
	elif wave==7: spawn_wave_boss(13,2.5,1)
	elif wave==9: spawn_wave_boss(7,2.4,2)
	# Keep one or more treasure beetles per wave, with fewer on boss waves.
	var bsched=[
		[4.0],[6.0],[3.5,11.5],[5.5,16.5],[6.0,19.0],
		[5.0,16.0,35.0],[5.5,18.5,38.0],[8.0,24.0],[6.0,21.0,35.0],[9.0,30.0]
	]
	beetle_times=bsched[wave].duplicate()
	if diff>=1 and wave>=2:
		beetle_times.append(TIME[wave]*0.68)
	beetle_times.sort()
	toast_time=0
	sound(425)

func spawn_wave_boss(k,y_pos,stagger_phase):
	if diff_info().dual:
		var b1=spawn(k,Vector2(7.2,y_pos))
		b1.twin=1
		var b2=spawn(k,Vector2(16.8,y_pos))
		b2.twin=2
		b2.phase=stagger_phase
		b2.cd=3.4
		bosses=[b1,b2]
	else:
		var b=spawn(k,Vector2(12.0,y_pos))
		b.twin=0
		bosses=[b]
	boss=bosses[0]

func roll_crate_item(tier=0):
	var pool=SHOP_WEAPONS+SHOP_ACCESSORIES
	if tier>=2:
		# Queen Legendary/Epic Jackpot Crate: 65% chance for a crafted Epic/Legendary product!
		var top_prod=PRODUCT.filter(func(id):return GRADES[id]>=Grade.EPIC and forge_depth(id)==1)
		var top_shop=pool.filter(func(id):return GRADES[id]>=Grade.EPIC)
		var k=top_prod.pick_random() if (top_prod and randf()<0.65) else (top_shop.pick_random() if top_shop else pool.pick_random())
		var base_val=max(12,shop_price(base(k))*2) if k in PRODUCT else shop_price(k)
		return {k=k,sell_gold=max(14,roundi(base_val*0.95)),title="女皇传说宝箱！",sub="击破首领·炮台女皇的顶级神装赏赐"}
	if tier==1:
		# Elite Breaker Crate: 100% Rare+ (25% crafted Rare/Epic product!)
		var mid_prod=PRODUCT.filter(func(id):return forge_depth(id)==1 and GRADES[id] in [Grade.RARE,Grade.EPIC])
		var rare_shop=pool.filter(func(id):return GRADES[id]>=Grade.RARE)
		var k=mid_prod.pick_random() if (mid_prod and randf()<0.28) else (rare_shop.pick_random() if rare_shop else pool.pick_random())
		var base_val=max(10,roundi(shop_price(base(k))*1.5)) if k in PRODUCT else shop_price(k)
		return {k=k,sell_gold=max(8,roundi(base_val*0.90)),title="精英战利品宝箱！",sub="击破强敌赢得的高阶战利品"}
	var good=pool.filter(func(id):return GRADES[id]>=Grade.RARE)
	var k=good.pick_random() if (good and randf()<0.78) else pool.pick_random()
	return {k=k,sell_gold=max(4,roundi(shop_price(k)*0.75)),title="战利品宝箱！",sub="击败强敌赢得的免费战利品"}

func finish(end):
	data.left=enemies.filter(func(e):return e.h>0).size()
	for key in ["kills","dmg","fire","ice","arc","steam","super_c","melt"]: tally[key]=tally.get(key,0)+data.get(key,0)
	report=[]
	for w in weapons: report.append([w.k,roundi(w.dmg)])
	report.sort_custom(func(a,b):return a[1]>b[1])
	state="end"
	result=end
	if end!="":
		if end!="突围失败":
			for t in pending:
				combine(t)
				tally.crafted+=1
		sound(86 if end=="突围失败" else 910)
		return
	var units=exchange_units(gained,wave_stats.harvest)
	var traded=units/GOLD_UNIT
	gold_credit=units%GOLD_UNIT
	var rewards=WAVE_GOLD[wave]+wave_stats.bonus_gold+traded+data.elite
	gold+=rewards
	# Auto-collect any uncollected ground treasure crates at wave end so boss/beetle chests are never lost!
	for d in drops:
		if d.get("crate",false): crate_queue.append(roll_crate_item(d.get("tier",0)))
	missed+=drops.filter(func(d):return not d.med and not d.get("crate",false)).size()
	xp+=gained
	var made=[]
	for t in pending:
		combine(t)
		made.append(NAMES[t.k])
		tally.crafted+=1
	pending=[]
	last_summary={kills=data.kills,gained=gained,rewards=rewards,made=made,
		fixed=WAVE_GOLD[wave],bonus=wave_stats.bonus_gold,harvest=wave_stats.harvest,traded=traded,bounty=data.elite}
	previous="击败 %d · 金币 +%d"%[data.kills,rewards]
	if made: previous+=" · 锻成 "+("、".join(made) if made.size()<=2 else str(made.size())+" 件")
	wave+=1
	alchemy_used=false
	roll=0
	refill()
	advance_post_wave()
	sound(910)

func advance_post_wave():
	if crate_queue.size()>0:
		state="crate"
		return
	if xp>=20+10*lvl:
		xp-=20+10*lvl
		lvl+=1
		up_rerolls=0
		roll_upgrades()
		state="upgrade"
		return
	state="shop"

func bound(p,r):
	return p.clamp(Vector2(r,r),Vector2(24-r,16-r))

const ENEMY_DAMAGE=[2,2,3,4,5,7,10,13,16,19]
const ACID_DAMAGE=[2,2,3,3,4,5,6,7,8,9]
# Flat adjustments after difficulty rounding, before the ranger's personal penalty.
const LATE_DAMAGE=[
	[0,0,0,0,0,-1,-1,-2,-3,-3],
	[0,0,0,0,0, 1, 1, 1, 2, 2],
	[0,0,0,0,0, 1, 2, 2, 3, 3]
]

# Scale each enemy attack once, after wave and difficulty rounding. Even 2-point hits decrease.
const ENEMY_DAMAGE_SCALE=0.80

func scaled_enemy_damage(amount:int) -> int:
	return maxi(1,mini(amount-1,roundi(amount*ENEMY_DAMAGE_SCALE)))

func acid_damage():
	return scaled_enemy_damage(ACID_DAMAGE[wave]+roundi(LATE_DAMAGE[diff][wave]*0.5))

func enemy_dmg(k):
	var base_d=ENEMY_DAMAGE[clampi(wave,0,9)]
	if k==6: base_d=6
	elif k==13: base_d=15
	elif k==7: base_d=21
	elif k in [9,10,Elite.SNAIL]: base_d+=2 if wave>=6 else 1
	base_d=scaled_enemy_damage(roundi(base_d*diff_info().dmg)+LATE_DAMAGE[diff][clampi(wave,0,9)])
	if hero_id==5: base_d=max(base_d+1,roundi(base_d*1.15))
	return base_d

func mob_health(seconds,mult,extra_health):
	return swarm_health(seconds)*mult*diff_info().hp*(1.0+extra_health*0.01)

func spawn(k,p):
	data.spawned+=1
	var dinfo=diff_info()
	var mults={0:0.42,1:1.0,2:1.45,3:1.05,4:1.1,5:3.5,8:1.35,9:1.6,10:1.2,11:0.9,12:2.6}
	var h
	var spec=ELITES.get(k)
	if k in BOSS_HP:
		h=roundi(BOSS_HP[k]*(1.35 if dinfo.dual else dinfo.hp))
	elif k==12:
		h=HEALTH[wave]*mults[k]*dinfo.hp
	else:
		h=mob_health(elapsed,spec.hp if spec else mults[k],wave_stats.extra_health)
	var rads={0:0.21,1:0.31,2:0.37,3:0.35,4:0.38,5:0.42,6:0.80,7:1.08,8:0.40,9:0.44,10:0.36,11:0.34,12:0.38,13:0.86}
	var e={k=k,p=p,h=float(h),maxh=float(h),r=rads.get(k,0.35),wet=0.0,cold=0.0,steam_until=0.0,breach=0.0,immune=0.0,arc=0.0,burn=0.0,poison=0,ptick=0.6,flash=0.0,cd=2.2 if k not in [6,7,13] else 2.8,aim=Vector2.ZERO,warning=0.0,dash=0.0,ring=false,twice=false,phase=0,spin=0.0,lock_aim=false,escape=16.5,twin=0}
	if spec:
		data.elite_spawned+=1
		e.r=spec.r
		e.cd=1.0+randf()*0.5
		if k!=Elite.RAM: data.shooters+=1
	if k in [3,8,9,10]:
		data.shooters+=1
		e.cd=0.95+fmod(0.61*data.shooters,1.1)
		e.fan=false
	enemies.append(e)
	fx(2,p,p,Color("ff9270"),0.20,"",e.r*1.5)
	return e

const MIN_SPAWN=4.4
const MIN_ARRIVAL=3.0
const WARNING=0.56

func enemy_limit():
	return [320,360,410][clampi(diff,0,2)]+2*maxi(0,SWARM_BONUS[wave])

func random_point():
	for _attempt in 48:
		var p=Vector2(randf_range(0.6,23.4),randf_range(0.6,15.4))
		if p.distance_squared_to(hero)<MIN_SPAWN*MIN_SPAWN: continue
		if warns.any(func(other):return p.distance_squared_to(other.p)<0.9): continue
		return p
	return Vector2(1.2 if hero.x>12.0 else 22.8,randf_range(1.2,14.8))

func groups(dt):
	swarm_time-=dt
	var cap=enemy_limit()
	if queue and elite_times and elapsed>=elite_times[0] and enemies.size()+warns.size()<cap:
		elite_times.pop_front()
		warns.append({p=random_point(),k=queue.pop_front(),t=WARNING})
	if swarm_time<=0.0 and queue.size()>elite_times.size() and enemies.size()+warns.size()<cap-elite_times.size()-beetle_times.size():
		warns.append({p=random_point(),k=queue.pop_back(),t=WARNING})
		swarm_time=maxf(-dt,swarm_time)+spawn_gap*randf_range(0.82,1.14)
	while beetle_times and elapsed>=beetle_times[0]:
		beetle_times.pop_front()
		var sx=1.8 if hero.x>12.0 else 22.2
		var b_mob=spawn(12,Vector2(sx,randf_range(2.6,13.4)))
		fx_star_hit(b_mob.p,Color("ffe047"),1.1,0.34)
		sound(1200)
		if toast_time<=0.0: say("宝藏金虫出没！击败必掉战利品宝箱！")
	for a in warns:
		a.t-=dt
		if a.t<=0:
			if a.p.distance_squared_to(hero)<MIN_ARRIVAL*MIN_ARRIVAL:
				a.p=random_point()
				a.t=WARNING
			else: spawn(a.k,a.p)
	warns=warns.filter(func(a):return a.t>0)
	data.peak=max(data.peak,enemies.size())

func trigger_spikes():
	if spikes<=0 or spike_cd>0: return
	spike_cd=0.35
	var mult=2 if count_gear(59)>0 else 1
	var sd=float(spikes)*2.5*mult
	fx(6,hero,hero,Color("ff8b5c"),0.28,"",2.7)
	burst(hero,Color("ffaa66"),10,2,5.0,9.5,3.5,6.0,0.28)
	for e in enemies.duplicate():
		if e.h>0 and hero.distance_to(e.p)<=2.7+e.r:
			var push=(e.p-hero).normalized()
			if e.k not in [6,7,13]: e.p=bound(e.p+push*0.8,e.r)
			var w_ref=weapons[0] if weapons else {dmg=0.0,k=53}
			damage(e,w_ref,0,sd,"fire")

func hurt(amount):
	if inv>0: return
	var armor_red=min(armor,floori(amount*0.70))
	var incoming=max(1,amount-armor_red) if amount>0 else 0
	var absorbed=min(shield,incoming)
	shield-=absorbed
	data.blocked+=absorbed
	if hero_id==2 and absorbed>0 and counter_cd<=0:
		counter_cd=1.0
		hero_procs+=1
		for w in weapons:
			if w.melee: w.wait=maxf(0,w.wait-0.45)
		fx(0,hero+Vector2(0,-0.7),hero,Color("8ee8ff"),0.5,"反击",0.0,true)
	incoming-=absorbed
	hp-=incoming
	inv=0.24
	add_shake(0.32 if incoming>0 else 0.14)
	sound(86)
	trigger_spikes()
	if incoming>0:
		burst(hero,Color("ff6b5e"),7,1,2.5,5.5,3.0,5.5,0.34)
		fx(0,hero+Vector2(0,-0.25),hero,Color("ff6b5e"),0.48,"-%d"%incoming,0.0,true)
	else:
		shield_flash=0.28
		fx(2,hero,hero,Color("76c2ff"),0.24,"",1.3)
		burst(hero,Color("8ee8ff"),6,2,3.0,6.5,3.0,4.8,0.26)
		fx(0,hero+Vector2(0,-0.25),hero,Color("76c2ff"),0.44,"格挡",0.0,true)

func steam_ready(e):
	return e.steam_until<=elapsed+STEAM_SLOW_TIME-STEAM_INTERVAL

func trigger_steam(p,w,hit):
	data.steam+=1
	fx(2,p,p,Color("e8f4ff"),0.36,"",STEAM_RADIUS)
	emit_cloud(p,Color(0.95,0.98,1.0,0.78),8,0.75,11.0,20.0,0.58)
	fx(0,p+Vector2(0,-0.24),p,Color("e8f4ff"),0.52,"蒸汽!",0.0,true)
	for q in enemies.duplicate():
		if q.h<=0 or q.p.distance_squared_to(p)>STEAM_RADIUS*STEAM_RADIUS: continue
		# Overlapping fire and water zones cannot multiply a single burst by mob count.
		if not steam_ready(q): continue
		q.steam_until=elapsed+STEAM_SLOW_TIME
		damage(q,w,0,hit*STEAM_SPLASH,"steam")

func fire_hit(e,w,power,lit=false,electric=false):
	var melt=e.cold>0
	var scale=MELT_HIT if melt else (IGNITE_HIT if lit else 1.0)
	var direct_hit=damage(e,w,power,0.0,"melt" if melt else "fire",scale)
	# The furnace also conducts before heat consumes the status.
	if electric: arc(e,w,direct_hit)
	if melt:
		e.cold=0
		data.melt+=1
	elif e.wet>0 and steam_ready(e):
		e.wet=0
		trigger_steam(e.p,w,direct_hit)
	return direct_hit

func poison(e,w,amount):
	e.poison+=amount
	e.poison_source=w

func damage(e,w,d,bonus=0.0,tag="",hit_scale=1.0):
	if e.h<=0: return 0.0
	var b_id=w.get("base",-1)
	var k=w.get("k",-1)
	var emp_scale=0.30 if b_id==7 or k==89 else (0.45 if k in [61,74] else (0.6 if k in [16,56,57,77,85] else 1.0))
	var empowered=(d+charge_damage()*emp_scale) if d>0.0 else 0.0
	if e.get("breach",0.0)>elapsed: empowered*=1.2
	if w.get("far_bonus",0)>0 and hero.distance_squared_to(e.p)>=16.0: empowered*=1.0+w.far_bonus*0.01
	var chance=minf(1.0,crit_rate+(0.2 if k in [65,74] else 0.0))
	var crit=empowered>0.0 and (chance>=1.0 or (chance>0.0 and randf()<chance))
	if crit and k==65: poison(e,w,3)
	if crit and k==74:
		w.crits=w.get("crits",0)+1
		if w.crits%4==0: add_buff("充能",1)
	var hit_d=empowered*crit_mult if crit else empowered
	if crit: data.crits+=1
	bonus+=hit_d*(hit_scale-1.0)
	var real=min(e.h,hit_d+bonus)
	data.bonus+=max(0.0,real-hit_d)
	data.dmg+=real
	data.lost+=hit_d+bonus-real
	w.dmg+=real
	e.h-=real
	e.flash=0.09
	var jitter=Vector2(randf_range(-0.24,0.24),randf_range(-0.18,0.06))
	var col=Color("fff6e3")
	var txt=str(roundi(real))
	var big=false
	if crit:
		col=Color("ffbe3b")
		txt="★"+txt
		big=true
		fx_star_hit(e.p,Color("ffd84a"),0.75,0.22)
		burst(e.p,Color("ffda66"),4,2,3.0,6.5,2.8,4.6,0.22)
	if bonus>0:
		big=true
		match tag:
			"fire":
				col=Color("ff9944")
				burst(e.p,Color("ff9944"),3,2,2.0,4.8,2.5,4.2,0.24)
			"steam": col=Color("e8f4ff")
			"arc": col=Color("6ee2ff")
			"ice":
				col=Color("99f3ff")
				burst(e.p,Color("aef6ff"),4,1,2.2,5.5,3.2,5.2,0.32)
			"poison":
				col=Color("7cff5c")
				emit_cloud(e.p,Color(0.45,1.0,0.32,0.55),2,0.25,6.0,10.0,0.34)
			"melt":
				col=Color("ff6be8")
				fx_star_hit(e.p,Color("ff78e8"),0.95,0.26)
				fx(2,e.p,e.p,Color("ff9442"),0.28,"",1.4)
				burst(e.p,Color("ff9442"),5,2,3.2,6.8,3.2,5.0,0.28)
				txt="融化 "+txt
			_: col=Color("ffd45e")
		if tag!="melt": txt+="!"
	fx(0,e.p+jitter,e.p,col,0.44 if big else 0.32,txt,0.0,big)
	if e.h>0: return hit_d
	data.kills+=1
	if e.k in ELITES: data.elite_kills+=1
	activate(w,"kill")
	if k==72:
		w.bounties=w.get("bounties",0)+1
		if w.bounties<=15 and w.bounties%3==0:
			data.elite+=1
			fx(0,e.p,e.p,Color("ffdf55"),0.48,"赏金 +1",0.0,true)
	if crystal and data.kills%14==0:
		hp=min(life,hp+crystal)
		fx(2,hero,hero,Color("6ee08a"),0.28,"",1.2)
		fx(0,hero+Vector2(0,-0.3),hero,Color("6ee08a"),0.45,"+%d"%crystal,0.0,true)
	sound(160)
	var mcol=MOB_COLORS[clampi(e.k,0,MOB_COLORS.size()-1)]
	burst(e.p,mcol,14 if e.k in [6,7,13] else 5,1,2.0,5.8,3.2,6.4,0.38)
	burst(e.p,Color("fff2c2"),4 if e.k in [6,7,13] else 2,2,3.0,7.0,2.4,4.2,0.22)
	add_decal(1,e.p,e.r*0.95,Color(mcol.r*0.55,mcol.g*0.55,mcol.b*0.55,0.32),1.6)
	fx(2,e.p,e.p,Color("ffdb86"),0.22,"",e.r*1.8)
	if e.k==6:
		data.elite+=12
		hp=min(life,hp+8)
		add_shake(0.52)
		fx_boom(e.p,2.8,Color("ff9944"),0.50)
		fx_star_hit(e.p,Color("ffd24c"),1.5,0.38)
		crate_queue.append(roll_crate_item(1))
		drops.append({p=e.p,med=false,crate=true,tier=0})
		for j in 10: drops.append({p=bound(e.p+Vector2.from_angle(j*TAU/10.0)*0.7,0.3),med=false,crate=false})
		for m in 2: drops.append({p=bound(e.p+Vector2(-0.5+m*1.0,0.4),0.3),med=true,crate=false})
		fx(0,hero+Vector2(0,-0.4),hero,Color("6ee08a"),0.55,"+8 生命",0.0,true)
		sound(1200)
		say("击破破门者！+12金 · 精英宝箱入库 · 爆出满地零件！")
	elif e.k==13:
		data.elite+=20
		hp=min(life,hp+12)
		shield+=8
		shield_flash=0.28
		add_shake(0.58)
		fx_boom(e.p,3.2,Color("e86aff"),0.54)
		fx_star_hit(e.p,Color("ffd24c"),1.8,0.42)
		crate_queue.append(roll_crate_item(2))
		crate_queue.append(roll_crate_item(1))
		drops.append({p=e.p,med=false,crate=true,tier=1})
		for j in 16: drops.append({p=bound(e.p+Vector2.from_angle(j*TAU/16.0)*0.85,0.3),med=false,crate=false})
		for m in 3: drops.append({p=bound(e.p+Vector2.from_angle(m*TAU/3.0)*0.6,0.3),med=true,crate=false})
		fx(0,hero+Vector2(0,-0.4),hero,Color("76c2ff"),0.60,"+12血 · +8盾!",0.0,true)
		sound(1200)
		say("击破炮台女皇！+20金 · 传说+精英双宝箱入库！")
	elif e.k==7:
		add_shake(0.65)
		fx_boom(e.p,3.8,Color("ff5555"),0.60)
		fx_star_hit(e.p,Color("ffd24c"),2.0,0.45)
		if bosses.any(func(b):return b.h>0):
			var heal_amt=max(10,roundi(life*0.40))
			hp=min(life,hp+heal_amt)
			shield+=8
			shield_flash=0.28
			add_buff("狂热",10)
			add_buff("充能",8)
			add_buff("尖刺",6)
			hazards=hazards.filter(func(a):return a.p.distance_to(hero)>5.0)
			for j in 12: drops.append({p=bound(e.p+Vector2.from_angle(j*TAU/12.0)*0.8,0.3),med=false,crate=false})
			for m in 3: drops.append({p=bound(e.p+Vector2.from_angle(m*TAU/3.0)*0.6,0.3),med=true,crate=false})
			fx(0,hero+Vector2(0,-0.45),hero,Color("ffd24c"),0.75,"+%d血 · +8盾 · 全军沸腾!"%heal_amt,0.0,true)
			sound(1200)
			say("击破 1 只铆钉巨兽！回血并 +8 盾 · 狂热充能提升！")
	elif e.k==12:
		fx_star_hit(e.p,Color("ffe047"),1.3,0.35)
		burst(e.p,Color("ffe047"),14,0,2.5,6.8,3.5,6.5,0.48)
		drops.append({p=e.p,med=false,crate=true})
		for j in 5: drops.append({p=bound(e.p+Vector2.from_angle(j*TAU/5.0)*0.4,0.3),med=false,crate=false})
		say("击破宝藏金虫！快去拾取战利品宝箱！")
	elif e.k==11:
		fx(2,e.p,e.p,Color("76ff4d"),0.32,"",1.5)
		emit_cloud(e.p,Color(0.42,0.96,0.25,0.65),7,0.65,9.0,16.0,0.48)
		for i in 6:
			var ray=Vector2.from_angle(i*TAU/6.0+elapsed)
			hazards.append({p=e.p,v=ray*3.6,d=enemy_dmg(11),kind="poison"})
		acid_pools.append({p=e.p,r=1.35,t=3.2})
	if e.k>0 and e.k not in [6,7,12,13]:
		var nut_chance=(1.0 if wave<=2 else (0.82 if wave<=5 else 0.70))/sqrt(diff_info().cnt)
		if randf()<nut_chance: drops.append({p=e.p,med=false,crate=false})
		var med_chance=0.028 if wave<6 else 0.014
		if randf()<med_chance: drops.append({p=e.p,med=true,crate=false})
	if e.k==4:
		for n in [-1,1]: spawn(0,bound(e.p+Vector2(n*0.36,0),0.3))
	return hit_d

func fire_bullet(p,v,d,kind="normal"):
	var extra_cap=diff*22
	var hard_cap=(115 if wave<6 else (138 if wave<8 else 155))+extra_cap
	if hazards.size()>=hard_cap: return
	hazards.append({p=p,v=v,d=d,kind=kind,fan=(kind=="fan")})
	data.pellets+=1

func spawn_bomb(target_p,r,d,shrapnel=4):
	var fuse=1.05 if wave<7 else 0.94
	bomb_zones.append({p=bound(target_p,r*0.5),r=r,t=fuse,max_t=fuse,d=d,shrapnel=shrapnel})

func spawn_laser(origin_p,dir,d):
	lasers.append({p=origin_p,dir=dir.normalized(),t=0.26,max_t=0.26,d=d,hit=false})
	fx_star_hit(origin_p,Color("ff5578"),0.9,0.24)
	burst_cone(origin_p,dir,0.5,Color("ff6688"),6,2,3.5,8.0)

func elite_attack(e,bspd,cd_scale):
	var power=enemy_dmg(e.k)
	match e.k:
		Elite.RAM:
			e.dash=RAM_DISTANCE
		Elite.HORNET:
			for angle in HORNET_FAN:
				fire_bullet(e.p,e.aim.rotated(angle)*4.6*bspd,power,"fan")
		Elite.SCORPION:
			for i in SCORPION_SPOKES:
				var ray=Vector2.from_angle(e.spin+i*TAU/SCORPION_SPOKES)
				fire_bullet(e.p,ray*3.8*bspd,power,"spiral")
		Elite.SNAIL:
			var side=(e.aim-e.p).normalized().orthogonal()*1.65
			for offset in [-side,side]:
				spawn_bomb(e.aim+offset,1.85,power,3)
	e.cd=ELITES[e.k].rest*cd_scale

func elite_move(e,dir,dist,soft_cap):
	var spec=ELITES[e.k]
	var ready=e.cd<=0.0
	match e.k:
		Elite.RAM: ready=ready and dist<=RAM_DISTANCE+0.6
		Elite.HORNET: ready=ready and dist<9 and hazards.size()+HORNET_FAN.size()<=soft_cap
		Elite.SCORPION: ready=ready and dist<7 and hazards.size()+SCORPION_SPOKES<=soft_cap
		Elite.SNAIL: ready=ready and bomb_zones.size()+2<=(10 if wave<7 else 14)
	if ready:
		e.aim=hero if e.k==Elite.SNAIL else dir
		e.warning=spec.windup
		if e.k==Elite.SCORPION: e.spin+=PI/SCORPION_SPOKES
		return 0.0
	return spec.speed*clampf((dist-spec.range)*1.5,-1.0,1.0)

func update_mobs(dt):
	volley_gap=max(0.0,volley_gap-dt)
	var dinfo=diff_info()
	var speed_scale=(1.0+max(0,wave-1)*0.025+max(0,wave-6)*0.025)*dinfo.spd
	var bspd=(1.0+max(0,wave-5)*0.042)*(1.0+diff*0.05)
	var cd_scale=(1.0-max(0,wave-6)*0.05)*(1.0-diff*0.04)
	var soft_cap=(100 if wave<6 else (120 if wave<8 else 138))+diff*20
	for e in enemies:
		if e.h<=0: continue
		for key in ["wet","cold","immune","arc","burn","flash"]: e[key]=max(0.0,e[key]-dt)
		if e.poison>0:
			e.ptick-=dt
			if e.ptick<=0:
				e.ptick=0.6
				var pw=e.get("poison_source",weapons[0] if weapons else {id=-1,dmg=0.0,k=46})
				damage(e,pw,0,float(e.poison)*1.5,"poison")
				if e.k in [6,7,13] and e.poison>1:
					e.poison=max(1,e.poison-1)
				if e.h<=0: continue
		var v=hero-e.p
		var dist=v.length()
		var dir=v/dist if dist>0.0001 else Vector2.RIGHT

		if e.k==12:
			e.escape-=dt
			if e.escape<=0:
				e.h=0
				continue
			if randf()<dt*8.0: emit_p(e.p,Vector2(randf_range(-0.6,0.6),-1.2),Color("ffe047"),3.5,0.32,0,2.0)
			var flee=(-dir).rotated(sin(elapsed*3.0)*0.6)
			if e.steam_until>elapsed: flee*=0.5
			e.p=bound(e.p+flee*dt*2.85,e.r)
			continue

		if e.cold<=0 or e.k in [6,7,13]:
			var s=1.45 if e.k==5 else (2.55 if e.k==11 else (1.75 if e.k in [6,7,13] else 2.2))
			if e.k in ELITES and e.warning<=0 and e.dash<=0:
				s=elite_move(e,dir,dist,soft_cap)
			if e.cold>0: s*=0.78
			if e.steam_until>elapsed: s*=0.75 if e.k in [6,7,13] else 0.5
			e.cd-=dt
			if e.dash>0:
				var dash_spd=(17.0 if e.k==7 else 15.5) if e.k in [6,7] else 14.0
				var step=min(dt*dash_spd,e.dash)
				e.p+=step*e.aim
				e.dash-=step
				if randf()<0.65: emit_p(e.p-e.aim*e.r,(-e.aim).rotated(randf_range(-0.5,0.5))*2.2,Color("ffaa55"),4.5,0.24,3,3.0)
				var quill_rate=1.4 if e.k==7 else 0.9
				if e.k in [6,7] and int(e.dash*quill_rate)!=int((e.dash+step)*quill_rate):
					for side in [-1,1]:
						fire_bullet(e.p,e.aim.orthogonal()*side*3.5*bspd,enemy_dmg(e.k),"quill")
				if e.dash<=0 and e.twice:
					e.twice=false
					e.cd=0
			elif e.warning>0:
				e.warning-=dt
				if e.k==10 and e.warning>0.30: e.aim=dir
				if e.warning<=0:
					if e.k in ELITES:
						elite_attack(e,bspd,cd_scale)
					elif e.k==3:
						var spread=FAN5 if (wave>=5 and e.fan and volley_index%2==0) else (FAN if e.fan else STRAIGHT)
						for angle in spread:
							fire_bullet(e.p,e.aim.rotated(angle)*(3.9 if e.fan else 4.6)*bspd,enemy_dmg(3),"fan" if e.fan else "normal")
						e.cd=(2.1 if e.fan else 1.7)*cd_scale
					elif e.k==8:
						var spokes=8 if wave>=8 else (6 if wave>=6 else 4)
						e.spin+=PI/spokes
						for i in spokes:
							var ray=Vector2.from_angle(e.spin+i*TAU/spokes)
							fire_bullet(e.p,ray*3.75*bspd,enemy_dmg(8),"spiral")
						e.cd=(2.35 if wave<6 else 1.85)*cd_scale
					elif e.k==9:
						var br=1.80 if wave>=7 else 1.65
						var shrap=6 if wave>=8 else (4 if wave>=5 else 0)
						spawn_bomb(e.aim,br,enemy_dmg(9),shrap)
						if wave>=8:
							spawn_bomb(hero+Vector2(randf_range(-2.2,2.2),randf_range(-2.2,2.2)),1.6,enemy_dmg(9),4)
						e.cd=(3.1 if wave<6 else 2.5)*cd_scale
					elif e.k==10:
						spawn_laser(e.p,e.aim,enemy_dmg(10))
						sound(660)
						e.cd=(3.4 if wave<7 else 2.55)*cd_scale
					elif e.k==6:
						if e.ring:
							for i in 10:
								fire_bullet(e.p,e.aim.rotated(i*TAU/10.0)*4.2,enemy_dmg(6),"spiral")
							e.cd=3.1
						else: e.dash=10.5
					elif e.k==13:
						var enraged=e.h<=e.maxh*0.5
						match e.phase%3:
							0:
								var n_sp=14 if enraged else 12
								for i in n_sp:
									fire_bullet(e.p,e.aim.rotated(i*TAU/float(n_sp))*4.2*bspd,enemy_dmg(13),"spiral")
									fire_bullet(e.p,e.aim.rotated((i+0.5)*TAU/float(n_sp))*2.9*bspd,enemy_dmg(13),"fan")
							1:
								var nb=4 if enraged else 3
								for j in nb:
									var off=Vector2.from_angle(j*TAU/float(nb)+elapsed)*2.0
									spawn_bomb(hero+off,1.85,enemy_dmg(13),6 if enraged else 4)
							2:
								var nl=6 if enraged else 4
								for j in nl:
									spawn_laser(e.p,e.aim.rotated(j*TAU/float(nl)),enemy_dmg(13))
								sound(660)
						e.phase+=1
						e.cd=2.25 if enraged else 2.95
					elif e.k==7:
						var p3=e.h<=e.maxh*0.32
						var p2=e.h<=e.maxh*0.65
						match e.phase%4:
							0:
								for i in range(2,18):
									fire_bullet(e.p,e.aim.rotated(i*TAU/19.0)*4.4*bspd,enemy_dmg(7),"normal")
									if p2 and i%2==0:
										fire_bullet(e.p,e.aim.rotated((i+0.5)*TAU/19.0)*2.9*bspd,enemy_dmg(7),"fan")
									if p3 and i%4==0:
										fire_bullet(e.p,e.aim.rotated((i+0.25)*TAU/19.0)*3.6*bspd,enemy_dmg(7),"spiral")
							1:
								e.dash=12.0
								e.twice=p2
							2:
								var cnt=6 if p3 else (5 if p2 else 4)
								for j in cnt:
									var off=Vector2.ZERO if j==0 else Vector2.from_angle(j*TAU/max(1,cnt-1)+elapsed)*2.5
									spawn_bomb(hero+off,1.85,enemy_dmg(7),6 if p3 else (4 if p2 else 0))
							3:
								var n_s=16 if p2 else 14
								for i in n_s:
									fire_bullet(e.p,e.aim.rotated(i*TAU/float(n_s))*3.9*bspd,enemy_dmg(7),"spiral")
								var l_angs=[-0.42,-0.14,0.14,0.42] if p3 else ([-0.28,0.0,0.28] if p2 else [-0.22,0.22])
								for la in l_angs: spawn_laser(e.p,e.aim.rotated(la),enemy_dmg(7))
								sound(660)
						e.phase+=1
						e.cd=2.05 if p3 else (2.7 if p2 else 3.4)
					else: e.dash=5.2
			elif (e.k in [2,6,7,13]) and e.cd<=0:
				e.aim=dir
				if e.k==2:
					e.warning=0.62 if wave<6 else 0.52
					e.cd=3.6*cd_scale
				elif e.k==6:
					e.ring=(e.phase%3==2)
					e.phase+=1
					e.warning=0.82
					e.twice=not e.ring and e.h<=e.maxh*0.5
					e.cd=3.8
				elif e.k==13:
					e.warning=0.80 if e.h>e.maxh*0.5 else 0.66
					e.ring=(e.phase%3==0)
				elif e.k==7:
					e.ring=(e.phase%4==0)
					e.warning=0.78 if e.h>e.maxh*0.32 else 0.60
			else:
				if e.k==3:
					if e.cd<=0 and volley_gap<=0 and dist>1.6 and hazards.size()<soft_cap:
						e.aim=dir
						e.fan=wave>=2 and volley_index%(2 if wave>=4 else 3)==0
						e.warning=(0.48 if e.fan else 0.36) if wave<7 else 0.34
						volley_gap=0.18 if wave<6 else 0.10
						volley_index+=1
					s*=clamp((dist-6.0)*2,-1,1)
				elif e.k==8:
					if e.cd<=0 and hazards.size()<soft_cap:
						e.aim=dir
						e.warning=0.58 if wave<7 else 0.46
					s*=clamp((dist-6.5)*2,-1,1)
				elif e.k==9:
					if e.cd<=0 and bomb_zones.size()<(10 if wave<7 else 14):
						e.aim=hero+Vector2(randf_range(-0.6,0.6),randf_range(-0.6,0.6))
						e.warning=0.42
					s*=clamp((dist-7.5)*2,-1,1)
				elif e.k==10:
					if e.cd<=0 and lasers.size()<8:
						e.aim=dir
						e.warning=1.05 if wave<7 else 0.88
					s*=clamp((dist-8.5)*2,-1,1)
				elif e.k==11 and dist<1.15:
					e.h=0
					fx(2,e.p,e.p,Color("76ff4d"),0.32,"",1.5)
					emit_cloud(e.p,Color(0.42,0.96,0.25,0.65),7,0.65,9.0,16.0,0.48)
					var pv=8 if wave>=8 else 6
					for i in pv:
						fire_bullet(e.p,Vector2.from_angle(i*TAU/float(pv))*3.8*bspd,enemy_dmg(11),"poison")
					acid_pools.append({p=e.p,r=1.45,t=3.5})
					hurt(enemy_dmg(11))
					continue
				e.p+=dir*dt*s*speed_scale
			e.p=bound(e.p,e.r)
			if hero.distance_to(e.p)<0.31+e.r: hurt(enemy_dmg(e.k))

	buckets.clear()
	for a in enemies:
		if a.h<=0: continue
		var cell=Vector2i(a.p/1.4)
		for y in range(cell.y-1,cell.y+2):
			for x in range(cell.x-1,cell.x+2):
				var key=x+y*32
				if not buckets.has(key): continue
				for b in buckets[key]:
					var d=a.p-b.p
					var reach=(a.r+b.r)*0.94
					if d.length_squared()>=reach*reach: continue
					var push=(d.normalized() if d.length_squared()>0.00001 else Vector2.RIGHT)*(reach-d.length())*0.42
					if a.cold<=0 and a.k not in [6,7,12,13]: a.p=bound(a.p+push,a.r)
					if b.cold<=0 and b.k not in [6,7,12,13]: b.p=bound(b.p-push,b.r)
		var slot=cell.x+32*cell.y
		if not buckets.has(slot): buckets[slot]=[]
		buckets[slot].append(a)

	data.bullet_peak=max(data.bullet_peak,hazards.size())
	for a in hazards:
		a.p+=dt*a.v
		if a.p.distance_to(hero)<0.40:
			hurt(a.d)
			a.p=Vector2(-10,-10)
	hazards=hazards.filter(func(a):return ARENA.has_point(a.p))

	for bz in bomb_zones:
		bz.t-=dt
		if bz.t<=0:
			fx_boom(bz.p,bz.r,Color("ff6238"),0.42)
			add_shake(0.20)
			if hero.distance_to(bz.p)<=bz.r+0.25: hurt(bz.d)
			for i in bz.shrapnel:
				fire_bullet(bz.p,Vector2.from_angle(i*TAU/max(1,bz.shrapnel)+PI*0.25)*3.4,maxi(1,bz.d-2),"quill")
	bomb_zones=bomb_zones.filter(func(bz):return bz.t>0)

	for lz in lasers:
		lz.t-=dt
		if not lz.hit:
			var seg_end=lz.p+lz.dir*28.0
			var closest=Geometry2D.get_closest_point_to_segment(hero,lz.p,seg_end)
			if hero.distance_to(closest)<0.42:
				lz.hit=true
				hurt(lz.d)
	lasers=lasers.filter(func(lz):return lz.t>0)

	acid_tick-=dt
	var on_acid=false
	for ap in acid_pools:
		ap.t-=dt
		if hero.distance_to(ap.p)<=ap.r: on_acid=true
	acid_pools=acid_pools.filter(func(ap):return ap.t>0)
	if on_acid and acid_tick<=0:
		acid_tick=0.60
		hurt(acid_damage())

func cross(from,to):
	for z in zones:
		if z.fire and Geometry2D.segment_intersects_segment(from,to,z.p-z.v,z.p+z.v)!=null: return true
	return false

func arc(e,w,hit=-1.0):
	if hit<0: hit=w.power
	if e.cold>0 and e.arc<=0:
		e.arc=0.3
		data.super_c+=1
		fx(2,e.p,e.p,Color("9ef5ff"),0.34,"",2.6)
		fx(2,e.p,e.p,Color("c882ff"),0.28,"",1.8)
		fx_star_hit(e.p,Color("9ef5ff"),1.0,0.26)
		fx(0,e.p+Vector2(0,-0.28),e.p,Color("a8f6ff"),0.52,"超导!",0.0,true)
		damage(e,w,0,hit*(SUPER_HIT-1.0),"ice")
		e.breach=maxf(e.breach,elapsed+3.0)
		var targets=enemies.filter(func(q):return q!=e and q.h>0 and e.p.distance_to(q.p)<=3.4)
		targets.sort_custom(func(a,b):return e.p.distance_to(a.p)<e.p.distance_to(b.p))
		for i in min(targets.size(),3):
			fx_bolt(e.p,targets[i].p,Color("aef6ff"),0.26)
			var q=targets[i]
			q.breach=maxf(q.breach,elapsed+3.0)
			damage(q,w,0,hit*SUPER_JUMP,"arc")
		return
	if e.wet<=0 or e.arc>0: return
	e.arc=0.3
	var targets=enemies.filter(func(q):return q!=e and q.h>0 and q.wet>0 and e.p.distance_to(q.p)<=3)
	targets.sort_custom(func(a,b):return e.p.distance_to(a.p)<e.p.distance_to(b.p))
	for i in min(targets.size(),5 if w.k==86 else (3 if w.k in [19,62,78] else 2)):
		var q=targets[i]
		fx_bolt(e.p,q.p,Color("6ee2ff"),0.24)
		data.arc+=1
		damage(q,w,0,hit*CONDUCTION_JUMP,"arc")

func target(w,aim_only=false):
	if aim_only:
		var nearest=null
		var best_dist=w.reach*w.reach
		for e in enemies:
			var dist=hero.distance_squared_to(e.p)
			if e.h>0 and dist<=best_dist:
				nearest=e
				best_dist=dist
		return [nearest] if nearest else []
	var near=enemies.filter(func(e):return e.h>0 and hero.distance_to(e.p)<=w.reach)
	if not near: return []
	if w.k==75:
		near.sort_custom(func(a,b):return a.h>b.h)
		return near
	near.sort_custom(func(a,b):return hero.distance_squared_to(a.p)<hero.distance_squared_to(b.p))
	if w.base in [31,32,33,48] or (w.k in [2,19] and not near.any(func(q):return q.wet>0 or q.cold>0)): return near
	var chosen=[]
	for e in near:
		if w.base==2 and (e.wet>0 or e.cold>0) or w.base==4 and e.cold>0 or w.base==5 and e.immune<=0 and e.cold<=0:
			chosen.append(e)
		elif w.base in [0,6,7] and hero.distance_to(near[0].p)>1.5 and hero.distance_to(e.p)<=hero.distance_to(near[0].p)+1 and cross(hero,e.p):
			chosen.append(e)
	if w.k in [20,79]:
		var best=0
		for e in near:
			var n=enemies.filter(func(a):return a.h>0 and e.p.distance_to(a.p)<3*w.area).size()
			if n>best:
				chosen=[e]
				best=n
	for e in near:
		if e not in chosen: chosen.append(e)
		if chosen.size()>=2: break
	return chosen

func shoot(w,e,angle=0.0,homing=false,venom=0):
	var v=(e.p-hero).normalized().rotated(angle)
	if v==Vector2.ZERO: v=Vector2.RIGHT
	bullets.append({w=w,p=hero,v=v,left=w.reach,fire=false,back=false,hits=[],lit=[],used=false,homing=homing,venom=venom,trail=[hero]})
	if w.base!=5: data.shots+=1
	sound(245)

func activate(w,when):
	if not triggers.has(w.id): return
	for event in triggers[w.id].get(when,[]):
		event.count+=1
		if event.count>=event.every:
			event.count=0
			# One shared timer per forked bag prevents synchronized attacks from
			# refreshing all four weapons on every physics tick.
			if event.k==43:
				if elapsed<event.get("ready_at",0.0): continue
				event.ready_at=elapsed+0.7
			activations.append(event)

func resolve_links():
	var pending_links=activations
	activations=[]
	for event in pending_links:
		var changed=false
		match event.kind:
			"护盾":
				changed=true
				shield+=2
				shield_flash=0.22
				fx(0,hero+Vector2(0,-0.4),hero,Color("76c2ff"),0.42,"+2 护盾",0.0,true)
			"回复","汲取":
				changed=hp<life
				hp=min(life,hp+1)
				if changed:
					fx(2,hero,hero,Color("6ee08a"),0.24,"",1.0)
					fx(0,hero+Vector2(0,-0.4),hero,Color("6ee08a"),0.42,"+1 生命",0.0,true)
			"狂热","充能","尖刺":
				add_buff(event.kind,1)
				var bcol=Color("ff9442") if event.kind=="狂热" else (Color("6ad8ff") if event.kind=="充能" else Color("ff8b5c"))
				emit_p(hero+Vector2(randf_range(-0.3,0.3),-0.2),Vector2(0,-2.0),bcol,4.5,0.35,0,2.0)
				changed=true
			"剧毒":
				var near=enemies.filter(func(e):return e.h>0 and hero.distance_to(e.p)<=7.5)
				if near:
					near.sort_custom(func(a,b):return hero.distance_squared_to(a.p)<hero.distance_squared_to(b.p))
					poison(near[0],weapon_ids[event.from_ids[0]],2)
					fx(2,near[0].p,near[0].p,Color("76ff52"),0.26,"",1.1)
					emit_cloud(near[0].p,Color(0.45,1.0,0.32,0.6),4,0.4,7.0,12.0,0.4)
					changed=true
			"吸取":
				for d in drops:
					if not d.med and d.p.distance_to(hero)<4:
						d.p=hero
						changed=true
			_:
				for id in event.to_ids:
					var w=weapon_ids[id]
					if event.kind in ["追击","补射"]:
						var near=target(w)
						if not near: continue
						if event.kind=="补射": shoot(w,near[0])
						else: attack(w,near)
					else:
						if w.wait<=0: continue
						var delta={"就绪":w.wait,"上弦":0.4,"齐射":0.7,"加速":0.7}[event.kind]
						w.wait=max(0.0,w.wait-delta)
					w.flash=0.28
					changed=true
		if not changed: continue
		if bag(event.k): data.bag_hits+=1
		else: data.star_hits+=1
		link_note=NAMES[event.k]+" · "+{"齐射":"全袋加速","加速":"冷却缩减","汲取":"吸血回复","就绪":"重锤就绪","上弦":"武器提速","狂热":"狂热+1","充能":"充能+1","尖刺":"尖刺+1","剧毒":"毒雾扩散"}.get(event.kind,event.kind)
		link_time=1.35

func attack(w,near):
	w.cycle=w.get("cycle",0)+1
	var e=near[0]
	var dir=(e.p-hero).normalized()
	if dir==Vector2.ZERO: dir=Vector2.RIGHT
	var c=Color("ffbd4e")
	aim_dir=dir
	aim_icon=w.k
	shot_timer=0.24
	w.aim=dir
	w.kick=1.0
	match w.base:
		0:
			if w.k==89:
				for angle in [-16,-8,0,8,16]:
					shoot(w,e,deg_to_rad(angle))
					if angle==0: bullets[-1].extra_hits=2
				return
			var venom=2 if w.k==57 else 0
			shoot(w,e,0.0,false,venom)
			burst_cone(hero+dir*0.45,dir,0.35,Color("7eff66") if venom>0 else Color("ffe082"),3,2,2.5,5.0)
			if w.k in [16,57,77,85]:
				w.followups.append(elapsed+0.12)
			if w.k in [77,85] and w.cycle%3==0:
				var n=5 if w.k==85 else 3
				for j in n: shoot(w,e,deg_to_rad((j-(n-1)/2.0)*9.0))
		1:
			var zp=hero+dir*clamp(hero.distance_to(e.p)*0.65,0.6,2.0)
			var span=dir.orthogonal()*w.area*(3 if w.k==18 else (2.5 if w.k in [69,76] else 2))
			zones.append({fire=true,p=zp,v=span,t=3.0 if w.k!=1 else 2.4,w=w})
			# The opening pulse also catches enemies already on our side of the wall.
			var pulse=w.power+(mini(12,spikes) if w.k==69 else 0)
			for q in enemies.duplicate():
				if q.h>0 and q.p.distance_to(Geometry2D.get_closest_point_to_segment(q.p,zp-span,zp+span))<=1.0+q.r:
					fire_hit(q,w,pulse*2.0)
			burst(zp,Color("ff9933"),8,0,1.5,4.2,3.5,6.0,0.35)
			sound(160)
		2:
			fx_bolt(hero,e.p,Color("77edff"),0.22)
			if w.k==86:
				for q in enemies:
					if q.p.distance_squared_to(e.p)<=9: q.wet=1.5
				fx(2,e.p,e.p,Color("60dad8"),0.32,"",3)
			if w.k==62:
				e.wet=1.5
				if e.immune<=0 and e.cold<=0:
					e.cold=1.1
					e.immune=2.8
				fx(2,e.p,e.p,Color("8eeeff"),0.30,"",1.9)
				burst(e.p,Color("a8f6ff"),6,1,2.0,5.2,3.0,5.2,0.32)
				for q in enemies.duplicate():
					if q!=e and q.h>0 and q.p.distance_to(e.p)<=1.8: q.wet=1.5
			var dry=e.wet<=0 and e.cold<=0
			var direct_hit=damage(e,w,w.power+w.nail)
			arc(e,w,direct_hit)
			if dry and w.k in [2,19]:
				var leaps=2 if w.k==19 else 1
				for q in near:
					if q==e or q.h<=0 or q.p.distance_squared_to(e.p)>9.0: continue
					fx_bolt(e.p,q.p,Color("99bfff"))
					damage(q,w,w.power*0.5)
					leaps-=1
					if not leaps: break
			if w.k==90:
				var count=0
				for q in enemies:
					if q==e or q.h<=0 or q.p.distance_to(e.p)>3.5: continue
					shoot(w,q,0.0,true)
					bullets[-1].half=true
					count+=1
					if count>=2: break
				if w.cycle%4==0: add_buff("充能",1)
			if w.k in [78,86] and w.cycle%3==0:
				var left=4
				for q in enemies.duplicate():
					if q.h<=0 or q==e or q.p.distance_to(e.p)>4: continue
					fx_bolt(e.p,q.p,Color("be9dff"))
					damage(q,w,0,w.power*0.5,"arc")
					left-=1
					if not left: break
				add_buff("充能",1)
			sound(660)
		3:
			var r=w.area*(3 if w.k in [20,79] else (2.5 if w.k in [70,113] else 2))
			if w.k==70 and w.cycle%3==0:
				if hp<life: hp=mini(life,hp+2)
				else: shield+=2
				fx(2,hero,hero,Color("75ebac"),0.35,"",1.4)
			zones.append({fire=false,p=e.p,v=Vector2(r,0),t=3.0,w=w})
			burst(e.p,Color("7ee2ff"),7,0,1.6,4.5,3.2,5.5,0.34)
			var nail=w.nail
			var steamed=false
			if w.k==113:
				zones.append({fire=true,p=e.p,v=dir.orthogonal()*1.6,t=2.0,w=w})
			for a in [e]+enemies.filter(func(q):return q!=e):
				if a.h>0 and e.p.distance_to(a.p)<=r:
					var soaked=a.wet>0 and w.k in [3,20]
					if w.k==79: poison(a,w,4 if a.wet>0 else 2)
					a.wet=1.5
					var direct_hit=damage(a,w,w.power*(2 if soaked else 1)+nail)
					if not steamed and (w.k==113 or a.burn>0) and steam_ready(a):
						steamed=true
						trigger_steam(a.p,w,direct_hit)
					nail=0
			sound(425)
		4:
			var ang=PI if w.k==87 else deg_to_rad(80 if w.k in [21,80] else (75 if w.k==58 else (70 if w.k==88 else 60)))
			fx(3,hero,dir,Color("77edff") if w.k==58 else c,0.22,ang,w.reach)
			burst_cone(hero+dir*1.0,dir,ang,Color("aef6ff") if w.k==58 else Color("ffd878"),6,1,3.0,6.5)
			add_decal(0,hero+dir*1.3,1.25,Color(0.18,0.13,0.09,0.38),1.4)
			var nail=w.nail
			var shattered=false
			var hits=0
			var frozen=0
			for a in near+enemies.filter(func(q):return q not in near):
				if a.h<=0 or hero.distance_to(a.p)>w.reach or abs(dir.angle_to(a.p-hero))>ang: continue
				hits+=1
				var ice=a.cold>0
				var direct_hit=damage(a,w,w.power+nail+(mini(24,spikes) if w.k==87 else 0),0.0,"ice",SHATTER_HIT if ice else 1.0)
				nail=0
				if w.k==58:
					a.wet=max(a.wet,0.8)
					arc(a,w,direct_hit)
				if w.k==88 and not ice and a.h>0 and a.immune<=0 and frozen<3:
					a.cold=1.6
					a.immune=3.6
					frozen+=1
					fx_star_hit(a.p,Color("9ef5ff"))
				if ice:
					shattered=true
					a.cold=0
					a.immune=2.0
					data.ice+=1
					fx(2,a.p,a.p,Color("9ef5ff"),0.38,"",2.2)
					fx_star_hit(a.p,Color("b8fbff"),1.1,0.28)
					burst(a.p,Color("a8f6ff"),10,1,2.8,7.2,3.8,6.8,0.42)
					add_decal(2,a.p,1.6,Color(0.55,0.92,1.0,0.45),1.8)
					fx(0,a.p+Vector2(0,-0.3),a.p,Color("a8f6ff"),0.52,"碎冰!",0.0,true)
					for b in enemies.duplicate():
						if b!=a and b.p.distance_to(a.p)<=2: damage(b,w,0,direct_hit*SHATTER_SPLASH,"ice")
			if w.k in [80,87] and (hits>=3 or shattered):
				hp=mini(life,hp+1)
				shield+=2 if w.k==87 else 1
				if w.k==87: add_buff("尖刺",1)
				fx(2,hero,hero,Color("ef9288"),0.25,"",1.4)
			if shattered: add_shake(0.24)
			sound(160)
		5:
			shoot(w,e)
			if w.k in [22,81]: shoot(w,near[1] if near.size()>1 else e)
		6:
			shoot(w,e)
			if w.k==118:
				fx(3,hero,dir,Color("ff9565"),0.2,PI/3,2.4)
				for q in enemies.duplicate():
					if q.h>0 and hero.distance_to(q.p)<=2.4 and abs(dir.angle_to(q.p-hero))<=PI/3:
						damage(q,w,w.power)
		7:
			var angles=[-20,-12,-4,4,12,20] if w.k==42 else ([-20,-10,0,10,20] if w.k in [63,114] else [-18,-6,6,18])
			var shell={spent=false}
			for a in angles:
				shoot(w,e,deg_to_rad(a))
				if w.k==114: bullets[-1].shell=shell
			burst_cone(hero+dir*0.5,dir,0.42,Color("ffaa42"),6,2,3.5,7.2)
			if w.k==63:
				w.casts=w.get("casts",0)+1
				if w.casts%3==0: add_buff("狂热",1)
		46:
			shoot(w,e,0.0,w.k==119,1 if w.k==66 else 2)
			if w.k==119 and w.cycle%4==0: add_buff("充能",1)
			burst_cone(hero+dir*0.45,dir,0.25,Color("76ff52"),4,0,2.2,4.8)
		47:
			var volleys=2 if w.k==56 else 1
			for vi in volleys:
				var tp=e.p if vi==0 else (near[1].p if near.size()>1 else bound(e.p+Vector2(1.4,0),0.5))
				var rad={56:2.5,75:2.2,116:2.4}.get(w.k,2.1)*w.area
				fx_boom(tp,rad,Color("ff7a30"),0.44)
				add_shake(0.22)
				if w.k==116:
					for axis in [Vector2.RIGHT,Vector2.DOWN]:
						zones.append({fire=true,p=tp,v=axis*2.4,t=3.0,w=w})
				else: zones.append({fire=true,p=tp,v=Vector2(1.4,0),t=2.0,w=w})
				var nail=w.nail if vi==0 else 0
				for q in enemies.duplicate():
					if q.h>0 and q.p.distance_to(tp)<=rad:
						var impact=1.5 if w.k==75 and q.p.distance_to(tp)<=1 else 1.0
						fire_hit(q,w,w.power*impact+nail)
						nail=0
			if w.k==56: add_buff("狂热",1)
			sound(160)
		48:
			var ang=PI if w.k==117 else deg_to_rad(80 if w.k==59 else 55)
			fx(3,hero,dir,Color("76c2ff") if w.k==59 else Color("ffaa66"),0.20,ang,w.reach)
			burst_cone(hero+dir*0.8,dir,ang,Color("8ee8ff") if w.k==59 else Color("ffaa66"),5,2,2.8,6.0)
			var gain=2 if w.k==59 else (3 if w.k==117 and near.size()>=3 else 1)
			shield+=gain
			if w.k in [59,73]: add_buff("尖刺",1)
			elif w.k==48:
				w.casts=w.get("casts",0)+1
				if w.casts%2==0: add_buff("尖刺",1)
			var nail=w.nail
			for q in near:
				if q.h<=0 or abs(dir.angle_to(q.p-hero))>ang: continue
				damage(q,w,w.power+nail+(minf(18,spikes*0.6) if w.k==73 else 0.0))
				nail=0
			sound(425)
		49:
			var bolts=3 if w.k==61 else (2 if w.k==74 else 1)
			for bi in bolts:
				shoot(w,near[bi%near.size()],deg_to_rad((bi-(bolts-1)*0.5)*22.0),true,0)
			burst_cone(hero+dir*0.4,dir,0.5,Color("9ee6ff"),4,0,2.0,4.5)
			w.casts=w.get("casts",0)+1
			if (w.k==61 and w.casts%2==0) or (w.k==49 and w.casts%4==0):
				add_buff("充能",1)
		30,31,32,33:
			if w.k==115:
				shoot(w,e,0.0,true)
				if w.cycle%4==0: add_buff("充能",1)
			var radius={38:2.4,72:2.0,82:2.5}.get(w.k,1.6)*w.area
			var swing=PI/2 if w.k==84 and moving else PI/4
			if w.k==82: zones.append({fire=true,p=e.p,v=dir.orthogonal()*1.8,t=2.0,w=w})
			if w.base==30:
				fx_boom(e.p,radius,Color("ff8f3a"),0.42)
				add_shake(0.20)
			if w.base==31:
				fx(3,hero,dir,Color("7cff5c") if w.k==60 else Color("8ef096"),0.18,swing,w.reach)
				burst_cone(hero+dir*0.7,dir,PI/4,Color("7cff5c") if w.k==60 else Color("a8ffb0"),4,2,3.0,6.2)
			if w.base==33:
				fx(6,hero,hero,Color("ff7e30") if w.k==64 else Color("ffca4b"),0.28,"",w.reach)
				burst(hero,Color("ff8833") if w.k==64 else Color("ffe078"),6,2,3.0,6.5,2.8,4.6,0.22)
			if w.k in [41,83]:
				for d in drops:
					if hero.distance_to(d.p)<4: d.p=hero
			var n=0
			var stars=4 if w.k==40 else (3 if w.k in [68,115] else 2)
			for q in (enemies.duplicate() if w.base==30 else near):
				if q.h<=0: continue
				if w.base==30 and q.p.distance_to(e.p)>radius: continue
				if w.base==31 and abs(dir.angle_to(q.p-hero))>swing: continue
				if w.base==32:
					if n>=stars: break
					fx_bolt(hero,q.p,Color("df9eff"),0.22)
				var direct=w.power+(w.nail if n==0 else 0)
				if w.k==64:
					fire_hit(q,w,direct)
					q.burn=0.5
				else:
					damage(q,w,direct)
				if w.k==60:
					poison(q,w,1)
					w.strikes=w.get("strikes",0)+1
					if w.strikes%10==0: add_buff("狂热",1)
				n+=1
				if w.k==91 and q.h>0 and abs(dir.angle_to(q.p-hero))<=PI/3:
					damage(q,w,0,w.power*0.65)
				if w.k==83: q.breach=maxf(q.breach,elapsed+2.0)
				if w.k in [39,84]:
					w.strikes=w.get("strikes",0)+1
					if w.strikes%(12 if w.k==84 else 14)==0: hp=min(life,hp+1)
			if w.base==32 and n<stars and e.h>0:
				fx_star_hit(e.p,Color("e0aeff"))
				damage(e,w,w.power*0.5*(stars-n))
			if w.k==82 and n>=3: add_buff("狂热",1)
			sound(425)

func projectiles(dt):
	for a in bullets:
		var w=a.w
		var old=a.p
		if a.back: a.v=(hero-a.p).normalized()
		elif a.get("homing",false):
			var best=null
			var bd=36.0
			for e in enemies:
				if e.h>0 and e not in a.hits:
					var d2=a.p.distance_squared_to(e.p)
					if d2<bd:
						bd=d2
						best=e
			if best: a.v=a.v.lerp((best.p-a.p).normalized(),min(1.0,dt*9.0)).normalized()
		var step=min(14.5*dt,a.left)
		a.p+=a.v*step
		a.left-=step
		a.trail.append(a.p)
		if a.trail.size()>6: a.trail.pop_front()
		if a.fire and randf()<0.38:
			emit_p(a.p,(-a.v)*1.2+Vector2(randf_range(-0.6,0.6),randf_range(-0.6,0.6)),Color("ffaa38"),3.2,0.20,0,3.5)
		if w.base in [0,6,7] and not a.fire and cross(old,a.p):
			a.fire=true
			fx_star_hit(a.p,Color("ffbb38"),0.72,0.18)
			burst(a.p,Color("ff9933"),5,2,2.2,5.0,2.8,4.6,0.22)
		for e in enemies.duplicate():
			if e.h<=0 or e in a.hits or a.p.distance_to(e.p)>e.r+0.12: continue
			var ignited=a.fire and e not in a.lit
			if ignited:
				if not a.lit: data.fire+=1
				a.lit.append(e)
			if a.get("venom",0)>0:
				var stacks=a.venom*(2 if (e.wet>0 or e.cold>0) else 1)
				poison(e,w,stacks)
			if w.base==5 and e.immune<=0 and e.cold<=0:
				e.cold=1.6
				e.immune=3.6
				burst(e.p,Color("aef6ff"),5,1,1.8,4.2,3.0,4.8,0.28)
				activate(w,"freeze")
				if w.k==81: zones.append({fire=false,p=e.p,v=Vector2(1.8*w.area,0),t=2.0,w=w})
			if w.k==112: poison(e,w,4 if e.cold>0 or e.wet>0 else 2)
			if w.k==67:
				for q in enemies:
					if q!=e and q.h>0 and q.k not in [6,7,13] and q.p.distance_to(e.p)<=2.0:
						q.p=q.p.move_toward(e.p,0.9)
				fx(2,e.p,e.p,Color("89ecff"),0.24,"",2.0)
			if w.k==71 and a.back and a.hits.size()<3: w.wait=maxf(0.0,w.wait-0.12)
			var power=w.power*(13.0/8.0 if w.k==23 and a.back else 1)
			if w.k==66: power+=4*a.hits.size()
			if a.get("half",false): power*=0.5
			if not a.used: power+=w.nail
			var direct_hit=fire_hit(e,w,power,true) if ignited else damage(e,w,power)
			if w.k==23 and a.back: arc(e,w,direct_hit)
			if a.has("shell") and not a.shell.spent:
				a.shell.spent=true
				fx_boom(e.p,1.6,Color("ff8830"))
				for q in enemies.duplicate():
					if q.h>0 and e.p.distance_to(q.p)<=1.6: damage(q,w,0,2*w.power,"fire")
			a.used=true
			a.hits.append(e)
			if w.k==0 and e.h<=0 and a.hits.size()==1: a.extra_hits=1
			var max_hits={5:2,17:3,22:2,81:2,46:2,57:2,65:2,66:4,67:3,85:3,112:3,119:2}.get(w.k,1)+w.pierce+a.get("extra_hits",0)
			if w.base!=6 and a.hits.size()>=max_hits:
				a.left=0
				break
		if w.base==6:
			if not a.back and a.left<=0:
				a.back=true
				a.left=24.0
				a.hits=[]
			elif a.back and a.p.distance_to(hero)<0.3: a.left=0
		if a.left<=0 and not a.used and w.base!=5: data.empty+=1
	bullets=bullets.filter(func(a):return a.left>0)

func step_battle(dt,input):
	elapsed+=dt
	shot_timer-=dt
	link_time-=dt
	pickup_glow=max(0.0,pickup_glow-dt*3.5)
	shield_flash=max(0.0,shield_flash-dt)
	shake=max(0.0,shake-dt*2.4)
	inv=max(0,inv-dt)
	spike_cd=max(0,spike_cd-dt)
	counter_cd=maxf(0,counter_cd-dt)
	moving=input.length()>0
	if input.x!=0: face=sign(input.x)
	hero=bound(hero+input.normalized()*speed*dt,0.4)
	if moving:
		step_dust_cd-=dt
		if step_dust_cd<=0:
			step_dust_cd=0.14
			emit_p(hero+Vector2(randf_range(-0.14,0.14),0.32),Vector2(randf_range(-0.4,0.4),-0.4),Color(0.92,0.86,0.72,0.45),4.5,0.34,3,2.5)
	groups(dt)
	update_mobs(dt)
	if hp<=0:
		finish("突围失败")
		return
	for z in zones:
		z.t-=dt
		if z.fire and randf()<dt*16.0:
			var fp=z.p+z.v*randf_range(-1.0,1.0)
			emit_p(fp,Vector2(randf_range(-0.5,0.5),-randf_range(1.2,2.8)),Color("ffca4b"),3.2,0.36,0,1.6)
		for e in enemies.duplicate():
			if z.fire:
				if e.h>0 and e.burn<=0 and e.p.distance_to(Geometry2D.get_closest_point_to_segment(e.p,z.p-z.v,z.p+z.v))<e.r+0.08:
					var burn=z.w.power if z.w.base==1 else z.w.power*0.12
					if z.w.k==69: burn+=mini(12,spikes)
					fire_hit(e,z.w,burn,false,z.w.k==76)
					e.burn=0.5
			elif e.p.distance_to(z.p)<=z.v.x: e.wet=1.5
	zones=zones.filter(func(z):return z.t>0)
	projectiles(dt)
	var heat_mult=heat_speed()
	for w in weapons:
		if w.wait>0: w.wait-=dt*heat_mult
		w.flash=max(0.0,w.get("flash",0.0)-dt)
		w.kick=max(0.0,w.get("kick",0.0)-dt*5.5)
		while w.followups and w.followups[0]<=elapsed:
			w.followups.pop_front()
			var aim=target(w)
			if aim: shoot(w,aim[0],0.0,false,2 if w.k==57 else 0)
		if w.wait<=0:
			# Carry time past the cooldown boundary, but never bank idle attacks.
			while w.wait<=0:
				var near=target(w)
				if not near:
					w.wait=0.0
					break
				attack(w,near)
				w.wait+=w.cd
				activate(w,"attack")
				if w.salvo:
					w.rounds+=1
					if w.rounds%5==0:
						var again=target(w)
						if again:
							attack(w,again)
							hero_procs+=1
							fx(0,hero+Vector2(0,-0.6),hero,Color("ffba63"),0.46,"追加齐射",0.0,true)
		else:
			var look=target(w,true)
			if look:
				var d=(look[0].p-hero).normalized()
				if d!=Vector2.ZERO: w.aim=w.aim.lerp(d,min(1.0,dt*10.0)).normalized()
	resolve_links()
	for d in drops.duplicate():
		var dist=d.p.distance_to(hero)
		var grab_r=pickup_range+(1.0 if d.get("crate",false) else 0.0)
		if dist>grab_r or (d.med and hp>=life): continue
		d.pull=true
		d.p=d.p.move_toward(hero,14.5*dt)
		if dist<0.5:
			pickup_glow=1.0
			if d.get("crate",false):
				crate_queue.append(roll_crate_item(d.get("tier",0)))
				fx_star_hit(hero,Color("ffd24c"),1.2,0.34)
				burst(hero,Color("ffe066"),12,0,2.5,6.5,3.5,6.0,0.42)
				fx(0,hero+Vector2(0,-0.4),hero,Color("ffd24c"),0.65,"获得宝箱!",0.0,true)
				sound(1200)
			elif d.med:
				hp=min(life,hp+4)
				fx(2,hero,hero,Color("6ee08a"),0.28,"",1.1)
				fx(0,hero+Vector2(0,-0.3),hero,Color("6ee08a"),0.45,"+4 生命",0.0,true)
				sound(910)
			else:
				var add=2 if missed>0 else 1
				gained+=add
				if hero_id==0 and gained/12>(gained-add)/12: patch_up()
				if missed>0: missed-=1
				sound(1420)
			drops.erase(d)
	if bandage and hp<life:
		heal+=dt
		if heal>=5:
			hp=min(life,hp+bandage*2)
			fx(2,hero,hero,Color("6ee08a"),0.26,"",1.0)
			fx(0,hero+Vector2(0,-0.3),hero,Color("6ee08a"),0.45,"+%d"%(bandage*2),0.0,true)
			heal=0
	else: heal=0
	enemies=enemies.filter(func(e):return e.h>0)
	for f in effects: f.t-=dt
	effects=effects.filter(func(f):return f.t>0)
	for dc in decals: dc.t-=dt
	decals=decals.filter(func(dc):return dc.t>0)
	for pt in particles:
		pt.p+=pt.v*dt
		pt.v*=max(0.0,1.0-dt*pt.drag)
		pt.rot+=pt.spin*dt
		pt.t-=dt
	particles=particles.filter(func(pt):return pt.t>0)
	if wave==9 and bosses.size()>0 and bosses.all(func(b):return b.h<=0): finish("击破双巨兽" if diff_info().dual else "击破巨兽")
	elif elapsed>=TIME[wave]: finish("坚守成功" if wave==9 else "")
