extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	seed(712)
	var g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	g.sfx=false
	g.bgm.stop()
	assert(g.GRADES.size()==g.NAMES.size())
	assert(g.COST.size()==g.NAMES.size())
	assert(g.DESC.size()==g.NAMES.size())
	assert(g.SHORT_DESC.size()==g.NAMES.size())
	assert(g.POWER.size()==g.NAMES.size())
	assert(g.CD.size()==g.NAMES.size())
	assert(g.RANGE.size()==g.NAMES.size())
	var counts=[0,0,0,0,0]
	for k in g.NAMES.size():
		var rank=g.GRADES[k]
		counts[rank]+=1
		if rank==g.Grade.LEGENDARY: assert(k in g.PRODUCT)
	for i in g.PRODUCT.size():
		for source in g.PAIRS[i]: assert(g.GRADES[g.PRODUCT[i]]>g.GRADES[source])
	# Verify per-rarity weapon power ladder: lower rarity weaker, higher rarity stronger
	assert(g.GRADE_POWER_PCT==[75,90,100,115,135])
	for rank in 4: assert(g.GRADE_POWER_PCT[rank]<g.GRADE_POWER_PCT[rank+1])
	for k in g.NAMES.size():
		if g.weapon(k):
			var expected_p=g.POWER[k]*(1.0+g.size_bonus(k)*0.01)*g.GRADE_POWER_PCT[g.GRADES[k]]*0.01
			assert(is_equal_approx(g.base_power(k),expected_p))
	for i in g.PRODUCT.size():
		var k=g.PRODUCT[i]
		var src=g.PAIRS[i][0]
		if g.weapon(k) and g.weapon(src):
			var dps_k=g.direct_dps(k,g.base_power(k),g.CD[k])
			var dps_s=g.direct_dps(src,g.base_power(src),g.CD[src])
			assert(dps_k>=dps_s,"Crafted DPS drop: "+g.NAMES[k])
	print("Designs per grade (",g.NAMES.size()," total): ",counts)
	# Verify locking up to 3 items preserves offers & products never spawn in shop
	g.fresh(0,0)
	g.wave=1
	g.roll=0
	g.refill()
	g.toggle_offer(1)
	g.toggle_offer(2)
	g.toggle_offer(3)
	assert(g.offers[1].held and g.offers[2].held and g.offers[3].held)
	var saved=g.offers.duplicate(true)
	for j in 30:
		g.roll+=1
		g.wave=1+j%9
		g.refill()
		assert(g.offers[1]==saved[1] and g.offers[2]==saved[2] and g.offers[3]==saved[3])
		for o in g.offers: assert(o.k not in g.PRODUCT)
	# Verify free shop distribution: 0-bag rolls, 2+-bag rolls, and duplicate items all occur naturally!
	g.fresh(0,0)
	g.wave=1
	var zero_bags=0
	var multi_bags=0
	var dup_shelves=0
	for n in 400:
		g.refill()
		var bags_n=0
		var seen=[]
		var has_dup=false
		for o in g.offers:
			assert(o.k not in g.PRODUCT)
			if g.bag(o.k): bags_n+=1
			if o.k in seen: has_dup=true
			seen.append(o.k)
		if bags_n==0: zero_bags+=1
		if bags_n>=2: multi_bags+=1
		if has_dup: dup_shelves+=1
	assert(zero_bags>40 and multi_bags>40 and dup_shelves>20)
	print("Free shop check (400 rolls): 0-bag=",zero_bags," 2+-bag=",multi_bags," duplicate_shelves=",dup_shelves)
	# Verify wave inflation pricing
	g.fresh(0,0)
	var prev_p=0
	for w in [1,3,5,7,9]:
		g.wave=w
		var p=g.shop_price(30)
		assert(p>=prev_p)
		prev_p=p
	print("Shop wave inflation OK, 炸药束 Wave 9 price=",prev_p)
	assert(g.pick_stock([28])==28)
	print("PASS")
	quit()

