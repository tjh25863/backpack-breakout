extends SceneTree
var g
func _initialize():
	call_deferred("run")

func layout(rows):
	g.fresh(0,0)
	g.items=[]
	for row in rows:
		var o=g.create(row[0],Vector2i(row[1],row[2]))
		if row.size()>3: o.rot=row[3]
		g.items.append(o)
	assert(g.valid()=="")
	g.begin()
	g.queue.clear()

func run():
	seed(4)
	g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.sfx=false
	g.bgm.stop()
	# Bow touches speed pouch, magazine, starter; check 3-bag overlap + craft set speed (+10%)
	layout([[24,1,1],[27,3,0,2],[29,1,2],[0,1,1],[1,2,3]])
	var bow=g.weapons[0]
	assert(g.life==32 and g.bags_for(g.items[3]).size()==3)
	var foe=g.spawn(5,Vector2(16,8))
	g.step_battle(0.01,Vector2.ZERO)
	assert(g.bullets.size()==2 and g.data.star_hits==1 and g.data.bag_hits==0)
	for i in 3: g.activate(bow,"attack")
	g.resolve_links()
	assert(g.bullets.size()==3 and g.data.bag_hits==1)
	g.items[3].rot=1
	assert(not g.star_rows(g.items[3],g.board_map())[1].ready)
	print("Fire follow-up, magazine, rotation and three-bag overlap OK")
	# Wet discharge & Superconduct (electric + frozen)
	layout([[29,0,0],[2,0,0],[3,3,0],[24,4,0,1]])
	g.weapons[0].wait=1
	foe=g.spawn(5,Vector2(15,8))
	var wet=g.spawn(5,Vector2(15,9))
	g.step_battle(0.01,Vector2.ZERO)
	assert(foe.wet>0 and wet.wet>0 and g.data.arc>=1 and g.data.star_hits==1)
	var icy=g.spawn(5,Vector2(14,8))
	icy.cold=2.0
	g.arc(icy,g.weapons[0])
	assert(g.data.super_c>=1)
	print("Wet discharge and Superconduct OK")
	# Steam reaction (fire + wet) & Spikes + short invincibility
	layout([[29,0,0],[48,0,0],[53,2,0]])
	assert(g.spikes==3 and g.armor>=1)
	var close_mob=g.spawn(5,Vector2(13,8))
	var h0=close_mob.h
	g.hurt(10)
	assert(is_equal_approx(g.inv,0.24) and close_mob.h<h0)
	print("Spikes thorns & 0.24s invincibility OK")
	# Shield stacking, reset, healing and multi-cell accessory counted once
	layout([[44,0,0],[31,0,1]])
	for n in 25: g.activate(g.weapons[0],"attack")
	g.resolve_links()
	assert(g.shield==10)
	g.hurt(12)
	assert(g.hp==g.life-2 and g.data.blocked==10)
	g.begin()
	assert(g.shield==0)
	layout([[45,0,0],[31,0,0]])
	g.hp-=2
	for n in 4: g.damage(g.spawn(1,Vector2(14,8)),g.weapons[0],100)
	g.resolve_links()
	assert(g.hp==g.life-1)
	layout([[25,0,0],[13,0,0],[24,2,0],[31,2,0]])
	assert(g.life==39)
	print("Shield stacking, reset, healing and multi-cell accessory counted once OK")
	# Boss 3-phase check
	g.fresh(0,0)
	g.wave=9
	g.begin()
	assert(g.boss.maxh==52000)
	g.boss.h=g.boss.maxh*0.25
	g.boss.cd=0
	g.update_mobs(0.01)
	assert(g.boss.ring and g.boss.warning>0)
	for n in 50: g.update_mobs(1/60.0)
	assert(g.hazards.size()==28)
	print("3-phase 52000 HP boss OK")
	# Hell Difficulty Dual-Boss & Multi-Beetle check
	for w_idx in [4,7,9]:
		g.fresh(0,0,2)
		g.wave=w_idx
		g.begin()
		assert(g.bosses.size()==2 and g.bosses[0].twin==1 and g.bosses[1].twin==2)
		assert(g.beetle_times.size()>=3)
	g.fresh(0,0,2)
	g.wave=9
	g.begin()
	assert(g.bosses.size()==2 and g.bosses[0].maxh==70200)
	g.bosses[0].h=0
	g.step_battle(0.01,Vector2.ZERO)
	assert(g.state=="field")
	g.bosses[1].h=0
	g.step_battle(0.01,Vector2.ZERO)
	assert(g.state=="end" and g.result=="击破双巨兽")
	print("Hell dual-boss & treasure beetles OK")
	# Uncapped buffs & initial accessory stacks check
	layout([[29,0,0],[0,0,0],[51,0,1],[54,2,1]])
	assert(g.heat==3 and g.empower==3)
	g.add_buff("狂热",60)
	g.add_buff("充能",45)
	g.add_buff("尖刺",50)
	assert(g.heat==63 and g.empower==48 and g.spikes==50)
	print("Uncapped buffs & initial stacks OK")
	# Rich Boss / Elite defeat rewards check (W5 Breaker, W8 Queen, W10 Hell Twin I clutch boost)
	g.fresh(0,0,0)
	g.wave=4
	g.begin()
	g.damage(g.boss,g.weapons[0],99999)
	assert(g.data.elite==12 and g.crate_queue.size()==1 and g.GRADES[g.crate_queue[0].k]>=g.Grade.RARE)
	g.fresh(0,0,0)
	g.wave=7
	g.begin()
	g.shield=125
	g.damage(g.boss,g.weapons[0],99999)
	assert(g.data.elite==20 and g.crate_queue.size()==2 and g.GRADES[g.crate_queue[0].k]>=g.Grade.EPIC and g.shield==133)
	g.fresh(0,0,2)
	g.wave=9
	g.begin()
	g.hp=10
	g.damage(g.bosses[0],g.weapons[0],99999)
	assert(g.hp>10 and g.shield==8 and g.heat>=10 and g.empower>=8 and g.spikes>=6)
	print("Rich boss/elite jackpot rewards OK")
	print("PASS")
	quit()
