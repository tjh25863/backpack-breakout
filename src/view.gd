extends "res://src/battle.gd"

const COVER=preload("res://assets/cover.png")
const FIELD=preload("res://assets/field.png")
const SHOP_BG=preload("res://assets/workbench.png")
const PARCHMENT=preload("res://assets/vellum.png")
const UI_ICONS=preload("res://assets/workshop_icons.png")
const HERO_SHEET=preload("res://assets/wayfarers.png")
const FORGE_SHEET=preload("res://assets/forge.png")
const ELEMENTS=preload("res://assets/elements.png")
const ACTORS=preload("res://assets/actors.png")
const GEAR=preload("res://assets/gear.png")
const MORE=preload("res://assets/more.png")
const SWARM_ELITES=preload("res://assets/swarm_elites.png")
const ELITE_REGIONS=[Rect2(36,104,557,461),Rect2(640,33,572,539),Rect2(29,651,567,585),Rect2(659,672,561,532)]
const EXTRA_MOBS=preload("res://assets/extra_mobs.png")
const TRINKETS=preload("res://assets/trinkets.png")
const NEW_ELITES=preload("res://assets/new_elites.png")

# Hand-crafted parchment, leather, walnut & gilded rarity palette (inspired by Backpack Battles).
const BG=Color("1d150f")
const PANEL=Color("2a1f17")
const CARD=Color("211711")
const SOFT=Color("3e2e22")
const INK=Color("140d09")
const BRASS=Color("7b5b3d")
const BRASS_HI=Color("c79759")
const PALE=Color("fff6e5")
const MUTED=Color("c2ae95")
const GOLD=Color("ffd24c")
const MINT=Color("7be67e")
const CYAN=Color("72ddff")
const FIRE=Color("ff9442")
const RED=Color("ff6b5e")

const GRADE_COLORS=[Color("e5dac7"),Color("86e370"),Color("6ec6ff"),Color("e182f5"),Color("ffb742")]
const CARD_BG=[Color("4b3b2f"),Color("234626"),Color("233b66"),Color("4c2758"),Color("4f2d1b")]
const CARD_TRIM=[Color("b8a287"),Color("84cc5c"),Color("66b6f2"),Color("d462e3"),Color("e5a336")]
const CARD_LINE=[Color("8f7b65"),Color("568f45"),Color("4c84bd"),Color("994ba8"),Color("a87228")]

const FULL=Rect2(0,0,1440,900)
const ARENA_ORIGIN=Vector2(108,68)
const ARENA_SCALE=51.0

const FONT_REG=preload("res://assets/fonts/NotoSansSC-Medium.ttf")
const FONT_BOLD=preload("res://assets/fonts/NotoSansSC-ExtraBold.ttf")
const FONT_TITLE=preload("res://assets/fonts/NotoSerifSC-Black.ttf")
var font=FontVariation.new()
var bold=FontVariation.new()
var title_font=FontVariation.new()
var buttons=[]
var mouse=Vector2.ZERO
var page=""
var clock=0.0
var shake_off=Vector2.ZERO
var sel_hero=0
var sel_weapon=0
var sel_diff=0
var book_page=0

func _enter_tree():
	# Inventory art also appears at 14–28 px in the HUD and quick previews.
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func draw_grain(rect,tint=Color(1,1,1,0.34)):
	# Inset the short edge strips so grain stays inside the rounded card corners.
	var inset=4.0
	for piece in [Rect2(rect.position+Vector2(inset,0),Vector2(rect.size.x-2*inset,inset)),
			Rect2(rect.position+Vector2(0,inset),rect.size-Vector2(0,2*inset)),
			Rect2(rect.position+Vector2(inset,rect.size.y-inset),Vector2(rect.size.x-2*inset,inset))]:
		draw_texture_rect_region(PARCHMENT,piece,Rect2(piece.position*0.8,piece.size*0.8),Color(tint,tint.a*0.74))

func draw_god_rays(center,radius,col=GOLD,ray_count=12,alpha=0.14):
	var rot=clock*0.18
	for i in ray_count:
		var a0=rot+i*TAU/ray_count
		var a1=a0+TAU/(ray_count*2.3)
		var pts=PackedVector2Array([center,center+Vector2.from_angle(a0)*radius,center+Vector2.from_angle(a1)*radius])
		var cols=PackedColorArray([Color(col.r,col.g,col.b,alpha),Color(col.r,col.g,col.b,0.0),Color(col.r,col.g,col.b,0.0)])
		draw_polygon(pts,cols)
	for i in 16:
		var p=Vector2(fmod(i*197+clock*11,1440),900-fmod(i*131+clock*22,900))
		draw_circle(p,1.6+(i%3),Color(col.r,col.g,col.b,0.32+0.25*sin(clock*2.2+i)))

func draw_stitched_rect(rect,col=Color(0.92,0.82,0.66,0.42),step=12.0,dash=6.0):
	var pts=[rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)]
	for i in 4:
		var a=pts[i]
		var b=pts[(i+1)%4]
		var dist=a.distance_to(b)
		var dir=(b-a)/max(1.0,dist)
		var d=6.0
		while d<dist-6.0:
			draw_line(a+dir*d,a+dir*min(dist-6.0,d+dash),col,1.5,true)
			d+=step

func draw_brass_corners(rect,arm=16.0):
	var corners=[
		[rect.position,Vector2(1,0),Vector2(0,1)],
		[Vector2(rect.end.x,rect.position.y),Vector2(-1,0),Vector2(0,1)],
		[Vector2(rect.position.x,rect.end.y),Vector2(1,0),Vector2(0,-1)],
		[rect.end,Vector2(-1,0),Vector2(0,-1)]
	]
	for c in corners:
		var p=c[0]
		draw_line(p,p+c[1]*arm,INK,7.0,true)
		draw_line(p,p+c[2]*arm,INK,7.0,true)
		draw_line(p,p+c[1]*(arm-1),BRASS_HI,3.6,true)
		draw_line(p,p+c[2]*(arm-1),BRASS_HI,3.6,true)
		draw_circle(p+(c[1]+c[2])*4.5,2.8,INK)
		draw_circle(p+(c[1]+c[2])*4.5-Vector2(0.4,0.4),1.8,GOLD)

func fmt(v):
	var s="%.2f"%float(v)
	while s.ends_with("0"): s=s.left(s.length()-1)
	if s.ends_with("."): s=s.left(s.length()-1)
	return s

func fmt1(v):
	var s="%.1f"%float(v)
	if s.ends_with(".0"): s=s.left(s.length()-2)
	return s

func box(rect,col,edge=Color.TRANSPARENT,r=12,stroke=2):
	var style=StyleBoxFlat.new()
	style.bg_color=col
	style.set_corner_radius_all(r)
	if edge.a>0:
		style.border_color=edge
		style.set_border_width_all(stroke)
	draw_style_box(style,rect)

func draw_bp_card(rect,grade,crest=true):
	var g=clampi(grade,0,4)
	var bg_c=CARD_BG[g]
	var trim_c=CARD_TRIM[g]
	var cx=rect.position.x+rect.size.x*0.5
	# Soft double ambient drop shadow
	box(Rect2(rect.position+Vector2(0,7),rect.size),Color(0.02,0.01,0.005,0.48),Color.TRANSPARENT,18)
	box(Rect2(rect.position+Vector2(0,3),rect.size),Color(0.02,0.01,0.005,0.42),Color.TRANSPARENT,17)
	# Signature arched top crown silhouette for Rare / Epic / Legendary (Backpack Battles look!)
	if crest and g>=2:
		var aw=48.0 if g==2 else (64.0 if g==3 else 78.0)
		var ah=11.0 if g==2 else (14.5 if g==3 else 16.0)
		var arch=PackedVector2Array()
		for si in 21:
			var u=float(si)/20.0
			var ax=cx+(u*2.0-1.0)*aw
			var ay=rect.position.y+4.0-sin(u*PI)*ah
			arch.append(Vector2(ax,ay))
		arch.append(Vector2(cx+aw,rect.position.y+13.0))
		arch.append(Vector2(cx-aw,rect.position.y+13.0))
		draw_colored_polygon(arch,INK)
		var arch_in=PackedVector2Array()
		for si in 21:
			var u=float(si)/20.0
			var ax=cx+(u*2.0-1.0)*(aw-4.0)
			var ay=rect.position.y+5.0-sin(u*PI)*(ah-3.5)
			arch_in.append(Vector2(ax,ay))
		arch_in.append(Vector2(cx+aw-4.0,rect.position.y+13.0))
		arch_in.append(Vector2(cx-aw+4.0,rect.position.y+13.0))
		draw_colored_polygon(arch_in,bg_c)
	# Base colored parchment/velvet fill + chunky espresso ink outer contour
	box(rect,bg_c,INK,16,3.5)
	# Rich seamless mottled watercolor parchment texture overlay
	draw_grain(Rect2(rect.position+Vector2(4,4),rect.size-Vector2(8,8)),Color(1.0,0.97,0.92,0.34))
	# Soft inner vignette & top warm highlight sheen
	box(Rect2(rect.position+Vector2(4,4),rect.size-Vector2(8,8)),Color.TRANSPARENT,Color(0,0,0,0.28),13,5)
	draw_polygon(
		PackedVector2Array([rect.position+Vector2(8,6),Vector2(rect.end.x-8,rect.position.y+6),Vector2(rect.end.x-8,rect.position.y+88),rect.position+Vector2(8,88)]),
		PackedColorArray([Color(1,0.96,0.88,0.10),Color(1,0.96,0.88,0.10),Color(1,0.96,0.88,0.0),Color(1,0.96,0.88,0.0)])
	)
	# Hand-drawn inner rarity trim border
	var inner=Rect2(rect.position+Vector2(7,7),rect.size-Vector2(14,14))
	box(inner,Color.TRANSPARENT,trim_c,11,2)
	if not crest: return
	var ty=rect.position.y+16
	match g:
		0:
			# Common aged parchment line + corner ticks
			draw_line(Vector2(cx-92,ty),Vector2(cx+92,ty),Color(trim_c,0.68),2,true)
			for side in [-1,1]:
				draw_circle(Vector2(cx+side*92,ty),2.5,trim_c)
				draw_line(Vector2(rect.position.x+13,rect.position.y+22),Vector2(rect.position.x+22,rect.position.y+13),Color(trim_c,0.45),1.5,true)
				draw_line(Vector2(rect.end.x-13,rect.position.y+22),Vector2(rect.end.x-22,rect.position.y+13),Color(trim_c,0.45),1.5,true)
		1:
			# Uncommon botanical twin-leaf crest
			draw_line(Vector2(cx-112,ty+1),Vector2(cx-24,ty+1),trim_c,2.2,true)
			draw_line(Vector2(cx+24,ty+1),Vector2(cx+112,ty+1),trim_c,2.2,true)
			for side in [-1,1]:
				var leaf=PackedVector2Array([Vector2(cx+side*4,ty+1),Vector2(cx+side*14,ty-6),Vector2(cx+side*26,ty+1),Vector2(cx+side*14,ty+5)])
				draw_colored_polygon(leaf,trim_c)
				draw_circle(Vector2(cx+side*112,ty+1),2.8,trim_c)
			draw_circle(Vector2(cx,ty),4.4,Color("c8ffad"))
		2:
			# Rare azure chevron crown + frost jewel + sparkle dots
			draw_line(Vector2(cx-124,ty+3),Vector2(cx-20,ty+3),trim_c,2.4,true)
			draw_line(Vector2(cx+20,ty+3),Vector2(cx+124,ty+3),trim_c,2.4,true)
			var crown=PackedVector2Array([Vector2(cx-22,ty+3),Vector2(cx,ty-10),Vector2(cx+22,ty+3),Vector2(cx,ty+8)])
			draw_colored_polygon(crown,Color(trim_c,0.35))
			draw_polyline(PackedVector2Array([Vector2(cx-22,ty+3),Vector2(cx,ty-10),Vector2(cx+22,ty+3)]),trim_c,2.8,true)
			draw_circle(Vector2(cx,ty+1),4.5,Color("d8f4ff"))
			for side in [-1,1]:
				draw_circle(Vector2(cx+side*14,ty+4),2.4,Color("bce8ff"))
				draw_circle(Vector2(cx+side*124,ty+3),2.8,trim_c)
		3:
			# Epic layered 5-petal magenta lotus crest + sweeping wing flourishes!
			draw_line(Vector2(cx-136,ty+6),Vector2(cx+136,ty+6),trim_c,2.2,true)
			var wings=PackedVector2Array([Vector2(cx-46,ty+6),Vector2(cx-26,ty-2),Vector2(cx-10,ty+3),Vector2(cx+10,ty+3),Vector2(cx+26,ty-2),Vector2(cx+46,ty+6)])
			draw_colored_polygon(wings,Color(trim_c,0.88))
			var mid_petals=PackedVector2Array([Vector2(cx-26,ty+5),Vector2(cx-16,ty-7),Vector2(cx-4,ty+1),Vector2(cx+4,ty+1),Vector2(cx+16,ty-7),Vector2(cx+26,ty+5)])
			draw_colored_polygon(mid_petals,Color("ec86ff"))
			var tip=PackedVector2Array([Vector2(cx-10,ty+5),Vector2(cx,ty-14),Vector2(cx+10,ty+5)])
			draw_colored_polygon(tip,Color("ffb8ff"))
			draw_circle(Vector2(cx,ty-1),3.4,Color.WHITE)
			for side in [-1,1]:
				var fl=PackedVector2Array([Vector2(cx+side*136,ty+6),Vector2(cx+side*122,ty-3),Vector2(cx+side*116,ty+6)])
				draw_colored_polygon(fl,trim_c)
		4:
			# Legendary symmetrical baroque gold scrolls + central sun gem!
			draw_line(Vector2(cx-140,ty+7),Vector2(cx+140,ty+7),GOLD,2.4,true)
			draw_circle(Vector2(cx,ty-1),7.5,INK)
			draw_circle(Vector2(cx,ty-1),5.5,GOLD)
			draw_circle(Vector2(cx-1,ty-2.5),2.2,Color("fff8cc"))
			for side in [-1,1]:
				draw_arc(Vector2(cx+side*22,ty),10.0,0,TAU,20,GOLD,3.0,true)
				draw_arc(Vector2(cx+side*22,ty),5.0,0,TAU,14,trim_c,1.8,true)
				draw_arc(Vector2(cx+side*46,ty+1),8.0,-PI*0.3 if side>0 else PI*0.3,PI*1.3 if side>0 else PI*1.7,16,GOLD,2.6,true)
				draw_line(Vector2(cx+side*54,ty+7),Vector2(cx+side*134,ty+7),GOLD,2.6,true)
				draw_circle(Vector2(cx+side*134,ty+7),3.4,GOLD)
				draw_circle(Vector2(rect.position.x+16 if side<0 else rect.end.x-16,rect.position.y+16),3.0,GOLD)

func panel(rect,col=PANEL,edge=BRASS,r=14,rivets=false):
	box(Rect2(rect.position+Vector2(0,5),rect.size),Color(0.02,0.01,0.005,0.56),Color.TRANSPARENT,r)
	box(rect,col,INK,r,3.5)
	draw_grain(Rect2(rect.position+Vector2(4,4),rect.size-Vector2(8,8)),Color(1,0.95,0.88,0.16))
	box(Rect2(rect.position+Vector2(3,3),rect.size-Vector2(6,6)),Color.TRANSPARENT,edge,max(2,r-2),2)
	draw_line(rect.position+Vector2(14,5),Vector2(rect.end.x-14,rect.position.y+5),Color(1,0.94,0.82,0.11),1.5)
	if rivets:
		for corner in [Vector2(12,12),Vector2(rect.size.x-12,12),Vector2(12,rect.size.y-12),Vector2(rect.size.x-12,rect.size.y-12)]:
			var p=rect.position+corner
			draw_circle(p,3.8,INK)
			draw_circle(p-Vector2(0.5,0.5),2.4,BRASS_HI)
			draw_circle(p-Vector2(1.1,1.1),0.9,GOLD)

func wood_bg():
	draw_texture_rect(SHOP_BG,FULL,false,Color(0.84,0.81,0.80))

const UI_MAP={
	"sword":0,"clock":1,"target":2,"star":3,
	"star_off":4,"diamond":5,"fire":6,"bolt":7,
	"ice":8,"shield":9,"heart":10,"poison":11,
	"spikes":12,"lock":13,"anvil":14,"orb":15
}

func ui_icon(id,p,size,tint=Color.WHITE):
	sprite(UI_ICONS,id,4,p,size,tint)

func draw_star(center,radius,fill_col,outline_col=INK):
	var is_gold=fill_col.r>0.85 and fill_col.g>0.72
	ui_icon(3 if is_gold else 4,center,radius*2.35)

func draw_diamond(center,radius,fill_col,outline_col=INK):
	var bright=fill_col.b>0.9 and fill_col.g>0.8
	ui_icon(5,center,radius*2.35,Color.WHITE if bright else Color(0.84,0.90,0.96,0.86))

func draw_coin_icon(p,r=9.0):
	draw_texture_rect_region(TRINKETS,Rect2(p-Vector2.ONE*r*1.1,Vector2.ONE*r*2.2),COIN_RECT)

func draw_parts(p,size):
	draw_texture_rect_region(TRINKETS,Rect2(p-Vector2.ONE*size*0.5,Vector2.ONE*size),PARTS_RECT)

func draw_mini(kind,p,s=16):
	if UI_MAP.has(kind):
		ui_icon(UI_MAP[kind],p,s*1.22)
		return
	match kind:
		"boot": icon(14,p,s*1.14)
		"coin": draw_coin_icon(p,s*0.50)
		"bag": draw_parts(p,s)
		"chest": sprite(EXTRA_MOBS,6,3,p,s*1.35)
		_: ui_icon(15,p,s*1.2)

func title_label(s,x,y,size=36,col=GOLD,w=0,outline=8):
	var f=title_font
	var align=HORIZONTAL_ALIGNMENT_CENTER if w else HORIZONTAL_ALIGNMENT_LEFT
	var p=Vector2(x,y+(f.get_ascent(size)-f.get_descent(size))*0.5)
	draw_string_outline(f,p+Vector2(0,3),str(s),align,w if w else -1,size,outline+2,Color(0.05,0.02,0.01,0.75))
	draw_string_outline(f,p,str(s),align,w if w else -1,size,outline,INK)
	draw_string(f,p,str(s),align,w if w else -1,size,col)

func label(s,x,y,size=20,col=PALE,w=0,heavy=false,outline=0):
	var f=bold if heavy else font
	var align=HORIZONTAL_ALIGNMENT_CENTER if w else HORIZONTAL_ALIGNMENT_LEFT
	var p=Vector2(x,y+(f.get_ascent(size)-f.get_descent(size))*0.5)
	if outline: draw_string_outline(f,p,str(s),align,w if w else -1,size,outline,INK)
	draw_string(f,p,str(s),align,w if w else -1,size,col)

func label_right(s,right_x,y,size=18,col=PALE,heavy=false,outline=0):
	var f=bold if heavy else font
	var tw=f.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	label(s,right_x-tw,y,size,col,0,heavy,outline)

const NO_HEAD_PUNCT="。，！？；：、）】》…·"

func label_wrap(s,x,y,max_w,size=16,col=PALE,line_h=22,heavy=false,max_lines=4,outline=0):
	var f=bold if heavy else font
	var lines=[]
	var cur=""
	for ch in str(s):
		if ch=="\n":
			lines.append(cur)
			cur=""
			continue
		var test=cur+ch
		var allow_punct=NO_HEAD_PUNCT.contains(ch)
		if not allow_punct and f.get_string_size(test,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>max_w and cur!="":
			lines.append(cur)
			cur=ch
		else:
			cur=test
	if cur!="": lines.append(cur)
	if lines.size()>max_lines:
		lines.resize(max_lines)
		var last=lines[max_lines-1]
		if last.length()>1: lines[max_lines-1]=last.left(last.length()-1)+"…"
	for i in lines.size():
		label(lines[i],x,y+i*line_h,size,col,0,heavy,outline)
	return y+max(1,lines.size())*line_h

func draw_rich_wrap(s,x,y,max_w,size=15,base_col=PALE,line_h=22,max_lines=4):
	var f=bold
	var tokens=[]
	var raw=str(s)
	var i=0
	while i<raw.length():
		var ch=raw[i]
		if ch=="\n":
			tokens.append(["\n",base_col])
			i+=1
			continue
		if ch=="★":
			tokens.append(["★",GOLD])
			i+=1
			continue
		if ch=="◆":
			tokens.append(["◆",CYAN])
			i+=1
			continue
		var is_num=(ch>="0" and ch<="9") or (ch in ["+","-"] and i+1<raw.length() and raw[i+1]>="0" and raw[i+1]<="9")
		if is_num:
			var j=i+1
			while j<raw.length() and ((raw[j]>="0" and raw[j]<="9") or raw[j] in [".","%","°","×"]): j+=1
			if j<raw.length() and raw[j] in ["秒","次","格","点","名","敌","枚","支","发","件","把","金","层","倍"]: j+=1
			tokens.append([raw.substr(i,j-i),GOLD])
			i=j
			continue
		var matched_kw=false
		for kw in [["穿火",FIRE],["火焰",FIRE],["火墙",FIRE],["灼烧",FIRE],["狂热",FIRE],["导电",CYAN],["潮湿",CYAN],["雷电",CYAN],["水洼",CYAN],["超导",CYAN],["充能",CYAN],["碎冰",Color("99f3ff")],["冻结",Color("99f3ff")],["冰封",Color("99f3ff")],["融化",Color("ff7de8")],["蒸汽",Color("e6f4ff")],["剧毒",Color("7eff66")],["尖刺",Color("ff9268")],["护盾",Color("76c2ff")],["护甲",Color("a8c6d8")],["生命",MINT],["暴击",GOLD],["金币",GOLD]]:
			if raw.substr(i,kw[0].length())==kw[0]:
				tokens.append([kw[0],kw[1]])
				i+=kw[0].length()
				matched_kw=true
				break
		if matched_kw: continue
		tokens.append([ch,base_col])
		i+=1
	var cx=x
	var cy=y
	var line_no=0
	var asc=(f.get_ascent(size)-f.get_descent(size))*0.5
	var out_w=2 if size<=13 else 4
	for tok in tokens:
		var t=tok[0]
		var col=tok[1]
		if t=="\n":
			line_no+=1
			if line_no>=max_lines: break
			cx=x
			cy+=line_h
			continue
		var tw=size+3.0 if t in ["★","◆"] else f.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
		var no_break=t.length()==1 and NO_HEAD_PUNCT.contains(t)
		if not no_break and cx+tw>x+max_w and cx>x:
			line_no+=1
			if line_no>=max_lines: break
			cx=x
			cy+=line_h
		if t=="★": draw_star(Vector2(cx+size*0.5,cy),size*0.44,GOLD)
		elif t=="◆": draw_diamond(Vector2(cx+size*0.5,cy),size*0.44,CYAN)
		else:
			var p=Vector2(cx,cy+asc)
			draw_string_outline(f,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,size,out_w,INK)
			draw_string(f,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)
		cx+=tw
	return cy+line_h

func pill(x,y,text,col,size=13,fill=Color.TRANSPARENT):
	var w=ceilf(bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)+16
	var h=size+9
	var bg=fill if fill.a>0 else INK.lerp(col,0.20)
	box(Rect2(x,y-h*0.5,w,h),bg,Color(col,0.55),6,1)
	label(text,x,y,size,col,w,true,2)
	return w

func grade_color(k):
	return GRADE_COLORS[GRADES[k]]

func grade_badge(k,x,y):
	var col=grade_color(k)
	draw_mini("orb",Vector2(x+8,y),14)
	label(GRADE_NAMES[GRADES[k]],x+20,y,14,col,0,true,3)
	return 20+ceilf(bold.get_string_size(GRADE_NAMES[GRADES[k]],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x)

func hit(rect,action):
	buttons.append([rect,action])
	return rect.has_point(mouse)

func button(x,y,w,h,s,action,primary=false,size=20,disabled=false):
	var rect=Rect2(x,y,w,h)
	var hover=false if disabled else hit(rect,action)
	var base_c=Color("4b3c31") if disabled else (Color("e39d28") if primary else Color("3e2e22"))
	var lip_c=Color("221914") if disabled else (Color("7d410c") if primary else INK)
	var edge_c=Color("594739") if disabled else (Color("fff0ad") if (primary and hover) else (BRASS_HI if hover else (Color("ffd470") if primary else BRASS)))
	var draw_r=rect if not hover else Rect2(x,y-1.5,w,h)
	if hover and not disabled:
		box(Rect2(draw_r.position-Vector2(3,3),draw_r.size+Vector2(6,6)),Color(GOLD if primary else BRASS_HI,0.18),Color.TRANSPARENT,14)
	box(Rect2(x,y+4.5,w,h),lip_c,INK,12,2.5)
	box(draw_r,base_c.lightened(0.11) if hover else base_c,INK,12,3)
	box(Rect2(draw_r.position+Vector2(2.5,2.5),draw_r.size-Vector2(5,5)),Color.TRANSPARENT,edge_c,10,1.5)
	if not disabled:
		# Soft glossy upper bevel band
		box(Rect2(draw_r.position+Vector2(6,4),Vector2(w-12,h*0.34)),Color(1,0.97,0.86,0.22 if primary else 0.08),Color.TRANSPARENT,6)
		if primary and w>=180:
			for sx in [draw_r.position.x+16,draw_r.end.x-16]:
				var sy=draw_r.position.y+h*0.5
				draw_circle(Vector2(sx,sy),3.8,INK)
				draw_circle(Vector2(sx,sy-0.4),2.4,Color("ffe9a6"))
	var tc=MUTED if disabled else (INK if primary else PALE)
	label(s,draw_r.position.x,draw_r.position.y+h*0.5,size,tc,w,true,0 if primary else 3)

func sprite(tex,id,n,p,size,tint=Color.WHITE):
	var unit=tex.get_width()/float(n)
	var region=Rect2(Vector2(id%n,id/n)*unit+Vector2.ONE,Vector2.ONE*(unit-2))
	draw_texture_rect_region(tex,Rect2(p-Vector2.ONE*size*0.5,Vector2.ONE*size),region,tint)

const TOOLS=preload("res://assets/shapes.png")
const ADVANCED=preload("res://assets/elite.png")
const TOOL_RECTS=[
	Rect2(24,45,274,204),Rect2(333,85,277,135),Rect2(649,60,263,190),Rect2(943,22,293,262),
	Rect2(24,332,274,274),Rect2(332,421,282,108),Rect2(647,334,266,266),Rect2(943,370,295,218),
	Rect2(16,683,287,192),Rect2(317,703,305,153),Rect2(633,736,302,95),Rect2(944,635,304,287),
	Rect2(18,959,280,270),Rect2(328,1019,287,148),Rect2(635,1045,290,101),Rect2(942,963,295,263)]
const ELITE_RECTS=[
	Rect2(12,27,289,233),Rect2(325,34,293,230),Rect2(639,90,291,158),Rect2(955,18,281,245),
	Rect2(15,315,291,281),Rect2(323,315,294,297),Rect2(637,410,290,125),Rect2(940,315,304,288),
	Rect2(6,642,299,244),Rect2(319,695,301,164),Rect2(635,702,295,136),Rect2(943,631,306,300),
	Rect2(4,973,304,261),Rect2(316,950,303,287),Rect2(631,962,297,279),Rect2(944,951,304,285)]

const LINERS=preload("res://assets/packs.png")
const RECT_PACKS=preload("res://assets/rect_packs.png")
const RECT_BAGS={27:Rect2(44,55,575,602),28:Rect2(666,80,835,568),45:Rect2(1550,53,582,605)}
const BAG_SPLITS={43:1050,44:1031}
const BAG_RECTS=[
	Rect2(13,111,391,191),Rect2(430,17,390,379),Rect2(842,151,402,116),
	Rect2(12,488,392,273),Rect2(427,475,394,292),Rect2(835,475,412,292),
	Rect2(17,907,383,268),Rect2(431,909,388,268),Rect2(843,907,397,270)]

# Sheet order follows tests/forge_guide.gd. The source cuts follow the painted
# barrel/handle joins so the actual per-cell masks can also be used for drawing.
const CHARMS=preload("res://assets/charms.png")
const DUALS=preload("res://assets/duals.png")
const SATCHEL=preload("res://assets/satchel.png")
const RELICS=preload("res://assets/relics.png")
const FUSIONS=preload("res://assets/fusion.png")
const BRANCHES=preload("res://assets/branches.png")
const MASTERWORK=preload("res://assets/masterwork.png")
const BRANCH_RECTS=[
	Rect2(2,96,352,156),Rect2(366,99,355,153),Rect2(726,101,353,138),Rect2(1088,104,356,133),
	Rect2(0,392,359,270),Rect2(363,385,352,285),Rect2(725,367,357,292),Rect2(1084,401,364,258),
	Rect2(3,715,354,350),Rect2(367,713,349,351),Rect2(723,755,361,275),Rect2(1086,753,362,276),
	Rect2(4,39,440,377),Rect2(466,16,397,418),Rect2(883,28,442,384),Rect2(1335,20,435,415),
	Rect2(1,565,441,176),Rect2(459,457,396,409),Rect2(892,451,429,412),Rect2(1328,536,446,232),
	Rect2(0,30,724,653),Rect2(768,78,634,600),Rect2(1448,20,720,674),
	Rect2(9,13,422,418),Rect2(450,9,431,424),Rect2(929,14,359,420),Rect2(1347,23,410,406),
	Rect2(13,457,418,414),Rect2(453,459,420,413),Rect2(901,472,412,384),Rect2(1332,446,433,423),
	Rect2(5,54,307,232),Rect2(323,9,292,303),Rect2(625,78,312,192),Rect2(953,9,286,304),
	Rect2(0,353,313,253),Rect2(315,320,311,295),Rect2(632,318,297,294),Rect2(948,315,302,305),
	Rect2(3,658,309,259),Rect2(345,625,273,311),Rect2(642,625,286,311),Rect2(942,625,306,311),
	Rect2(8,940,302,307),Rect2(314,940,311,307),Rect2(634,940,300,306),Rect2(954,948,287,299),
	Rect2(4,100,431,178),Rect2(440,13,449,391),Rect2(891,96,428,292),Rect2(1334,121,440,140),
	Rect2(0,479,441,375),Rect2(452,440,428,426),Rect2(888,447,432,398),Rect2(1328,569,446,142),
	Rect2(9,15,423,418),Rect2(445,83,439,263),Rect2(885,162,448,142),Rect2(1335,40,433,388),
	Rect2(3,564,439,222),Rect2(443,585,445,165),Rect2(899,464,423,410),Rect2(1344,461,417,407)]
const BRANCH_SPLITS={70:493,71:566,72:531,75:936,77:248,78:278,79:186,80:197,85:372,86:403,87:339,88:236,89:246,90:257,114:264,116:708,118:704,127:662}
const FORGE_IDS=[46,47,56,57,58,62,63,60,64,49,52,61]
const FORGE_RECTS=[
	Rect2(12,87,348,165),Rect2(364,64,353,259),Rect2(725,48,356,275),Rect2(1088,27,355,301),
	Rect2(4,380,355,321),Rect2(368,398,348,281),Rect2(726,434,355,240),Rect2(1088,455,357,173),
	Rect2(9,730,348,340),Rect2(368,734,349,334),Rect2(750,730,306,337),Rect2(1085,729,350,338)]
const FORGE_SPLITS={47:204,56:217,57:197,58:542,62:562,63:561}
const GEAR_RECTS={
	48:Rect2(18,6,406,412),50:Rect2(441,12,381,396),51:Rect2(909,9,236,404),
	53:Rect2(14,421,404,381),54:Rect2(430,421,392,390),55:Rect2(824,418,415,406),
	59:Rect2(22,803,379,442)}
const PARTS_RECT=Rect2(426,819,380,411)
const COIN_RECT=Rect2(843,835,375,383)
const PORTRAITS=[
	Rect2(24,374,294,274),Rect2(360,363,303,296),Rect2(699,374,307,274),
	Rect2(22,717,296,271),Rect2(368,708,287,288),Rect2(714,713,277,278)]
const HERO_RECTS=[
	Rect2(91,37,355,456),Rect2(550,21,412,472),Rect2(1069,31,375,462),
	Rect2(72,534,366,473),Rect2(574,517,411,490),Rect2(1079,527,365,480)]

func draw_masked(k,tex,src,unit,tint,split_y=0):
	var size=Vector2(bounds(k))
	var stride=src.size/size
	for c in shape(k):
		var dest=Rect2((Vector2(c)-size*0.5)*unit,Vector2.ONE*unit)
		var part=Rect2(src.position+Vector2(c)*stride,stride)
		if split_y:
			var top=src.position.y
			var height=split_y-top
			if c.y>0:
				height=(src.end.y-split_y)/(size.y-1)
				top=split_y+(c.y-1)*height
			part.position.y=top
			part.size.y=height
		draw_texture_rect_region(tex,dest,part,tint)

func draw_aspect_region(tex,src,box_size,tint):
	var sc=min(box_size.x/max(1.0,src.size.x),box_size.y/max(1.0,src.size.y))
	var sz=src.size*sc
	draw_texture_rect_region(tex,Rect2(-sz*0.5,sz),src,tint)

func draw_item_local(k,unit,alpha=1.0):
	var size=Vector2(bounds(k))
	var tint=Color(1,1,1,alpha)
	if k>=65:
		var tex=BRANCHES
		if k>=120: tex=SATCHEL
		elif k>=112: tex=DUALS
		elif k>=96: tex=CHARMS
		elif k>=88: tex=FUSIONS
		elif k>=85: tex=RELICS
		elif k>=77: tex=MASTERWORK
		var src=BRANCH_RECTS[k-65]
		if k==113:
			# The steam kettle's handle is under its left half. Flip the whole guide
			# horizontally so its handle sits on the occupied bottom-right tile.
			draw_texture_rect_region(tex,Rect2(-unit,-unit,-2*unit,unit),Rect2(440,13,449,253),tint)
			draw_texture_rect_region(tex,Rect2(0,0,-unit,unit),Rect2(440,266,224,138),tint)
		elif k==82:
			# Offset the two halves of the grenade cluster to match its Z footprint.
			for row in 2:
				var part=Rect2(src.position+Vector2(0,row*src.size.y/2),Vector2(src.size.x,src.size.y/2))
				draw_texture_rect_region(tex,Rect2((row-1.5)*unit,(row-1)*unit,unit*2,unit),part,tint)
		else:
			draw_masked(k,tex,src,unit,tint,BRANCH_SPLITS.get(k,0))
		return
	if k>=46:
		if GEAR_RECTS.has(k):
			draw_aspect_region(TRINKETS,GEAR_RECTS[k],size*unit*0.94,tint)
		else:
			var src=FORGE_RECTS[FORGE_IDS.find(k)]
			if FORGE_SPLITS.has(k):
				draw_masked(k,FORGE_SHEET,src,unit,tint,FORGE_SPLITS[k])
			else:
				draw_texture_rect_region(FORGE_SHEET,Rect2(-size*unit/2,size*unit),src,tint)
		return
	var elite=ELITE_IDS.has(k)
	var idx=ELITE_IDS.find(k) if elite else ATLAS_IDS.find(k)
	if bag(k):
		var src=BAG_RECTS[BAG_IDS.find(k)]
		if RECT_BAGS.has(k):
			draw_texture_rect_region(RECT_PACKS,Rect2(-size*unit/2,size*unit),RECT_BAGS[k],tint)
		elif BAG_SPLITS.has(k):
			draw_masked(k,LINERS,src,unit,tint,BAG_SPLITS[k])
		else:
			draw_texture_rect_region(LINERS,Rect2(-size*unit/2,size*unit),src,tint)
	elif idx<0:
		sprite(GEAR if k<16 else MORE,k if k<16 else k-30,4,Vector2.ZERO,unit*size.x*0.91,tint)
	else:
		var tex=ADVANCED if elite else TOOLS
		var src=ELITE_RECTS[idx] if elite else TOOL_RECTS[idx]
		draw_masked(k,tex,src,unit,tint)

func draw_hero(id,p,size,dir,tint=Color.WHITE):
	draw_set_transform(p,0.0,Vector2(dir,1))
	draw_aspect_region(HERO_SHEET,HERO_RECTS[id],Vector2.ONE*size,tint)
	draw_set_transform(Vector2.ZERO)

func hero_avatar(h_id,p,size):
	var src=PORTRAITS[clampi(h_id,0,5)]
	draw_set_transform(p)
	draw_aspect_region(NEW_ELITES,src,Vector2(size,size),Color.WHITE)
	draw_set_transform(Vector2.ZERO)

func item_art(k,center,unit,r=0,alpha=1.0):
	draw_set_transform(center,r*PI/2)
	draw_item_local(k,unit,alpha)
	draw_set_transform(Vector2.ZERO)

func icon(k,p,size,rot_rad=0.0,alpha=1.0):
	var span=bounds(k)
	var unit=size/max(span.x,span.y)
	draw_set_transform(p,rot_rad)
	draw_item_local(k,unit,alpha)
	draw_set_transform(Vector2.ZERO)

func actor(k,p,size,dir=1,tint=Color.WHITE,angle=0.0):
	draw_set_transform(p,angle,Vector2(dir,1))
	sprite(ACTORS,k,3,Vector2.ZERO,size,tint)
	draw_set_transform(Vector2.ZERO)

func bar(x,y,w,h,t,col,bg_col=INK):
	box(Rect2(x,y,w,h),bg_col,Color(BRASS,0.55),h*0.5,1)
	if t>0:
		var fw=max(h-4.0,(w-4.0)*min(1.0,t))
		box(Rect2(x+2,y+2,fw,h-4),col,Color.TRANSPARENT,(h-4)*0.5)
		draw_line(Vector2(x+6,y+3.5),Vector2(x+fw-2,y+3.5),Color(1,1,1,0.26),1.5)

func backdrop():
	draw_texture_rect(COVER,Rect2(-80,0,1600,900),false)
	draw_rect(FULL,Color(0.08,0.055,0.04,0.82))

func menu():
	draw_texture_rect(COVER,Rect2(-80,0,1600,900),false)
	draw_polygon(
		PackedVector2Array([Vector2(0,0),Vector2(860,0),Vector2(860,900),Vector2(0,900)]),
		PackedColorArray([Color(0.06,0.038,0.024,0.82),Color(0.06,0.038,0.024,0.0),Color(0.06,0.038,0.024,0.0),Color(0.06,0.038,0.024,0.82)])
	)
	for i in 24:
		var p=Vector2(fmod(i*317+clock*12,1440),900-fmod(i*139+clock*18,880))
		draw_circle(p,1.4+i%3,Color(1,0.83,0.42,0.38+0.32*sin(i+clock*1.4)))
	pill(104,164,"齿轮峡谷 · 十波高压生存",GOLD,16,Color(0.14,0.09,0.06,0.85))
	title_label("背包突围",98,256,104,GOLD,0,18)
	label("自由构筑神装，杀穿十波高压虫潮",106,348,24,PALE,0,true,6)
	button(104,436,336,76,"开始冒险   ›","choose",true,28)
	button(104,532,336,58,"冒险图鉴与配方","help",false,21)
	if not OS.has_feature("web"): button(104,608,336,58,"退出游戏","exit",false,21)
	label("WASD / 方向键移动   ·   武器自动瞄准开火",106,826,18,PALE,0,false,5)
	audio_controls()

func audio_controls():
	button(1136,22,134,42,"音乐："+("开" if music else "关"),"music",false,17)
	button(1282,22,134,42,"音效："+("开" if sfx else "关"),"sfx",false,17)

# Brotato-inspired Open 6 Heroes × 6 Low-Rarity Starter Weapons × 3 Difficulties Screen!
func choose():
	backdrop()
	if sel_weapon not in START_WEAPONS: sel_weapon=START_WEAPONS[0]
	title_label("自由组合开局",0,38,38,GOLD,1440,8)
	label("任意搭配角色、初始武器与挑战难度，商店自由构筑、不锁死流派",0,76,15,PALE,1440,false,4)

	# Row 1: 6 Playable Heroes with Hand-Painted Chibi Portraits!
	label("1. 选择冒险者特性",88,108,17,GOLD,0,true,4)
	for i in HEROES.size():
		var h=HEROES[i]
		var col_i=i%3
		var row_i=i/3
		var x=88+col_i*432
		var y=124+row_i*128
		var rect=Rect2(x,y,408,118)
		var hover=hit(rect,["pick_hero",i])
		var chosen=sel_hero==i
		var accent=Color(h.col)
		panel(rect,SOFT if (chosen or hover) else PANEL,GOLD if chosen else (accent if hover else BRASS),14,chosen)
		box(Rect2(x+3,y+8,5,102),accent,Color.TRANSPARENT,3)
		var avp=Vector2(x+54,y+59)
		draw_circle(avp,39,Color(accent,0.16 if chosen else 0.08))
		draw_circle(avp,36,CARD)
		draw_arc(avp,36,0,TAU,32,GOLD if chosen else accent,2.5,true)
		hero_avatar(i,avp,66)
		label(h.name,x+102,y+23,19,GOLD if chosen else PALE,0,true,4)
		pill(x+186,y+23,h.tag,accent,11)
		if chosen: label_right("✓",x+392,y+23,16,GOLD,true,3)
		draw_rich_wrap(h.desc,x+102,y+51,294,12,PALE,16,3)
		label(h.perk,x+102,y+101,11,MUTED,0,false,2)

	# Row 2: 6 Low-Rarity Starting Weapons (Common / Fine only)
	label("2. 自由挑选初始武器",88,396,17,GOLD,0,true,4)
	for i in START_WEAPONS.size():
		var wk=START_WEAPONS[i]
		var x=88+i*215
		var y=412
		var rect=Rect2(x,y,198,198)
		var hover=hit(rect,["pick_weapon",wk])
		var chosen=sel_weapon==wk
		draw_bp_card(rect,GRADES[wk],false)
		if chosen:
			box(Rect2(rect.position-Vector2(3,3),rect.size+Vector2(6,6)),Color(GOLD,0.22),Color.TRANSPARENT,18)
			box(rect,Color(0.14,0.09,0.03,0.42),GOLD,16,3.5)
		elif hover:
			box(rect,Color(1,0.96,0.86,0.07),PALE,16,2)
		var wp=Vector2(x+99,y+56)
		draw_circle(wp,40,Color(GOLD if chosen else PALE,0.14 if chosen else 0.08))
		draw_circle(wp,31,Color(INK,0.26))
		icon(wk,wp+Vector2(0,sin(clock*2.4+i)*3),80)
		label(NAMES[wk],x,y+110,19,GOLD if chosen else PALE,198,true,4)
		var mult=VOLLEY_SIZE.get(wk,1)
		var dps=direct_dps(wk,base_power(wk),CD[wk])
		var dmg_lbl=("伤%s×%d"%[fmt(base_power(wk)),int(mult)]) if mult>1 else ("伤%s"%fmt(base_power(wk)))
		label("%s · %s/s"%[dmg_lbl,fmt1(dps)],x,y+134,13,GOLD,198,true,3)
		var show_tags=item_tags(wk).filter(func(t):return t!="武器")
		label(" · ".join(show_tags.slice(0,min(2,show_tags.size()))),x,y+157,12,CYAN,198,true,2)
		label(("%d 格 · "%shape(wk).size())+("✓ 已选" if chosen else GRADE_NAMES[GRADES[wk]]),x,y+180,13,GOLD if chosen else grade_color(wk),198,true,2)

	# Row 3: 3 Difficulty Tiers (Normal / Hard / Hell - Dual Bosses!)
	label("3. 选择挑战难度",88,634,17,GOLD,0,true,4)
	for i in DIFFS.size():
		var df=DIFFS[i]
		var x=88+i*432
		var y=650
		var rect=Rect2(x,y,408,96)
		var hover=hit(rect,["pick_diff",i])
		var chosen=sel_diff==i
		var accent=Color(df.col)
		if chosen:
			box(Rect2(rect.position-Vector2(3,3),rect.size+Vector2(6,6)),Color(accent,0.20),Color.TRANSPARENT,16)
		var fill_c=Color("3b1a18") if (i==2 and (chosen or hover)) else (SOFT if (chosen or hover) else PANEL)
		panel(rect,fill_c,GOLD if chosen else (accent if hover else BRASS),14,chosen)
		box(Rect2(x+3,y+8,5,80),accent,Color.TRANSPARENT,3)
		label(df.name+"难度",x+20,y+26,20,accent if (chosen or i==2) else PALE,0,true,4)
		if i==2:
			box(Rect2(x+114,y+14,72,24),Color("9e1f1c"),GOLD,12,1.5)
			label("双BOSS",x+114,y+26,12,Color("fff2c4"),72,true,2)
		else:
			pill(x+114,y+26,df.tag,accent,12)
		if chosen: label_right("✓ 已选",x+392,y+26,13,GOLD,true,3)
		draw_rich_wrap(df.desc,x+20,y+56,372,12,PALE,17,2)

	# Bottom Launch Bar
	var cur_h=HEROES[sel_hero]
	var cur_d=DIFFS[sel_diff]
	panel(Rect2(88,766,1264,108),PANEL,Color(cur_d.col) if sel_diff==2 else BRASS_HI,16,true)
	hero_avatar(sel_hero,Vector2(146,820),72)
	label("当前开局：",196,796,14,MUTED,0,true,2)
	var combo_txt=cur_h.name+"  +  "+NAMES[sel_weapon]
	label(combo_txt,274,796,22,GOLD,0,true,4)
	var cw=bold.get_string_size(combo_txt,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x
	pill(288+cw,796,cur_d.name+(" · 双BOSS" if cur_d.dual else ""),Color(cur_d.col),12)
	draw_rich_wrap(cur_h.desc,196,832,580,13,PALE,18,2)
	button(794,792,158,56,"随机开局","pick_random",false,18)
	button(968,788,236,64,"出发突围   ›",["start",sel_weapon,sel_hero,sel_diff],true,24)
	button(1220,792,112,56,"返回","menu",false,18)

func arena(p):
	return p*ARENA_SCALE+ARENA_ORIGIN+shake_off

func line(a,b,c,width):
	draw_line(arena(a),arena(b),c,width,true)

# The atlas is hand painted. Sample the visible part of each frame so that
# the edge of a pool stays aligned with its actual gameplay radius.
const FX_REGIONS=[
	Rect2(42,38,335,339),Rect2(468,5,297,374),Rect2(867,38,345,339),
	Rect2(23,429,380,363),Rect2(451,439,351,347),Rect2(851,438,374,356),
	Rect2(9,828,397,399),Rect2(419,839,414,382),Rect2(855,830,388,387)]

func paint_fx(id,p,size,alpha,angle=0.0):
	draw_set_transform(p,angle)
	draw_texture_rect_region(ELEMENTS,Rect2(-size*0.5,size),FX_REGIONS[id],Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)

func elite_portrait(k,p,size,right=false,tint=Color.WHITE,tilt=0.0):
	var frame=ELITE_REGIONS[ELITES[k].frame]
	var extent=frame.size*size/maxf(frame.size.x,frame.size.y)
	draw_set_transform(p,tilt,Vector2(-1 if right else 1,1))
	draw_texture_rect_region(SWARM_ELITES,Rect2(-extent*0.5,extent),frame,tint)
	draw_set_transform(Vector2.ZERO)

func elite_diamond(p):
	var d=PackedVector2Array([p+Vector2(0,-8),p+Vector2(7,0),p+Vector2(0,8),p+Vector2(-7,0)])
	draw_colored_polygon(d,GOLD)
	d.append(d[0])
	draw_polyline(d,INK,2.3,true)
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,-4),p+Vector2(3,0),p+Vector2(0,4),p+Vector2(-3,0)]),Color("a33416"))

func render_field():
	shake_off=Vector2(randf_range(-1,1),randf_range(-1,1))*shake*11.0 if shake>0.01 else Vector2.ZERO
	draw_texture_rect(FIELD,Rect2(shake_off-Vector2(12,12),Vector2(1464,924)),false)
	var bounds_r=Rect2(ARENA_ORIGIN+shake_off-Vector2(4,4),Vector2(24,16)*ARENA_SCALE+Vector2(8,8))
	draw_rect(bounds_r,Color(0.98,0.88,0.62,0.08),false,1.5)
	for corner in [[bounds_r.position,Vector2(1,0),Vector2(0,1)],[Vector2(bounds_r.end.x,bounds_r.position.y),Vector2(-1,0),Vector2(0,1)],[Vector2(bounds_r.position.x,bounds_r.end.y),Vector2(1,0),Vector2(0,-1)],[bounds_r.end,Vector2(-1,0),Vector2(0,-1)]]:
		draw_line(corner[0],corner[0]+corner[1]*22,Color(GOLD,0.45),2.5,true)
		draw_line(corner[0],corner[0]+corner[2]*22,Color(GOLD,0.45),2.5,true)

	# Ground decals (scorch marks, shatter frost cracks, splatter)
	for dc in decals:
		var dp=arena(dc.p)
		var dr=dc.r*ARENA_SCALE
		var a=min(1.0,dc.t/max(0.4,dc.life*0.5))
		if dc.kind==0:
			paint_fx(5,dp,Vector2.ONE*dr*2.0,0.54*a,dc.seed)
		elif dc.kind==2:
			paint_fx(6,dp,Vector2.ONE*dr*2.0,0.54*a,dc.seed)
		else:
			draw_circle(dp,dr,Color(dc.col.r,dc.col.g,dc.col.b,dc.col.a*a))

	# Toxic enemy ground pools with bubbling acid blisters!
	for ap in acid_pools:
		var pp=arena(ap.p)
		var r=ap.r*ARENA_SCALE
		var a=min(1.0,ap.t)
		paint_fx(4,pp,Vector2.ONE*r*2.04,0.76*a)
		draw_arc(pp,r,0,TAU,36,Color(0.58,1.0,0.34,0.84*a),3,true)
		for bi in 4:
			var ph=fmod(elapsed*1.8+bi*0.27+ap.p.x,1.0)
			var bp=pp+Vector2.from_angle(bi*1.7+ap.p.y)*r*0.55
			draw_arc(bp,3.0+ph*8.0,0,TAU,12,Color(0.76,1.0,0.52,(1.0-ph)*0.75*a),1.8,true)

	# Friendly Fire & Water zones with ripples and dancing multi-layer flames!
	for z in zones:
		var p=arena(z.p)
		if z.fire:
			var end=z.v*ARENA_SCALE
			var count=maxi(2,ceili(2.0*end.length()/16))
			draw_line(p-end,p+end,Color(0.93,0.29,0.07,0.33),12,true)
			draw_line(p-end,p+end,Color("ffb133"),4,true)
			for i in count:
				var a=p+end*((i+0.5)*2.0/count-1.0)
				var h=34+7*sin(elapsed*13+i*2.7)
				var frame=[0,1,2,1][(int(elapsed*8.0)+i*3)%4]
				paint_fx(frame,a+Vector2(0,5-h*0.5),Vector2(32,h),0.96)
		else:
			var wr=z.v.x*ARENA_SCALE
			paint_fx(3,p,Vector2.ONE*wr*2.04,0.60)
			draw_arc(p,wr,0,TAU,56,Color("8ee8ff"),3.0,true)
			for ri in 2:
				var rph=fmod(elapsed*0.85+ri*0.5,1.0)
				draw_arc(p,wr*(0.2+0.78*rph),0,TAU,32,Color(0.84,0.97,1.0,(1.0-rph)*0.55),2.0,true)
			draw_arc(p,wr*0.68,-2.5,-1.6,12,Color(1,1,1,0.38),3.5,true)

	# Artillery danger bomb circles + incoming fiery parabolic shell!
	for bz in bomb_zones:
		var bp=arena(bz.p)
		var r=bz.r*ARENA_SCALE
		var prog=1.0-bz.t/bz.max_t
		draw_circle(bp,r,Color(0.95,0.15,0.10,0.18))
		draw_circle(bp,r*prog,Color(1.0,0.32,0.16,0.36))
		draw_arc(bp,r,0,TAU,36,Color("ff5538"),3.0,true)
		draw_line(bp-Vector2(10,0),bp+Vector2(10,0),Color("ffd0c0"),2)
		draw_line(bp-Vector2(0,10),bp+Vector2(0,10),Color("ffd0c0"),2)
		# Falling glowing artillery shell overhead!
		var fall_h=(1.0-prog)*(1.0-prog)*170.0
		var sp=bp-Vector2(0,fall_h)
		draw_line(sp,sp-Vector2(0,22),Color(1.0,0.48,0.14,0.72),6.0,true)
		draw_circle(sp,7.5,Color("ff6228"))
		draw_circle(sp,4.0,Color("fff2a6"))

	# Drops (nuts with golden pull trails, medkits, glowing crates!)
	for d in drops:
		var dp=arena(d.p)
		if d.get("pull",false):
			var tail=dp.move_toward(arena(hero),-16.0)
			draw_line(dp,tail,Color(GOLD,0.55),3.5,true)
		if d.get("crate",false):
			var glow=18.0+4.0*sin(elapsed*7.0)
			draw_circle(dp,glow+6,Color(GOLD,0.20))
			draw_circle(dp,glow,Color(GOLD,0.38))
			draw_arc(dp,glow+3,0,TAU,24,GOLD,2.5,true)
			sprite(EXTRA_MOBS,6,3,dp,38)
		elif d.med:
			draw_circle(dp,16,Color(0.42,0.95,0.55,0.26))
			icon(15,dp,28)
		else:
			draw_circle(dp+Vector2(0,6),7,Color(0,0,0,0.24))
			sprite(ACTORS,8,3,dp,21)

	# Red X spawn markers
	for a in warns:
		var p=arena(a.p)
		var pulse=1.0+0.28*(a.t/WARNING)
		var arm=11.0*pulse
		if a.k in ELITES:
			draw_arc(p,27.0+5.0*a.t,0,TAU,32,GOLD,3.0,true)
			elite_diamond(p-Vector2(0,27))
		draw_arc(p,14.0+16.0*a.t,0,TAU,24,Color(1.0,0.35,0.28,0.55),2.2,true)
		for diag in [[Vector2(-arm,-arm),Vector2(arm,arm)],[Vector2(arm,-arm),Vector2(-arm,arm)]]:
			draw_line(p+diag[0],p+diag[1],INK,7.5,true)
			draw_line(p+diag[0],p+diag[1],Color("ff4d42"),4.2,true)

	# Enemies & their special telegraphs
	for e in enemies:
		var p=arena(e.p)
		if e.warning>0:
			if e.k==Elite.HORNET:
				for angle in HORNET_FAN:
					var ray=e.aim.rotated(angle)
					line(e.p+ray*0.64,e.p+ray*2.6,Color("bcffff"),2.5)
			elif e.k==Elite.SCORPION:
				for j in SCORPION_SPOKES:
					var ray=Vector2.from_angle(e.spin+j*TAU/SCORPION_SPOKES)
					line(e.p+ray*0.72,e.p+ray*1.94,Color("ffa8ff"),3.0)
			elif e.k==Elite.SNAIL:
				draw_arc(p,39,0,TAU,32,FIRE,3.0,true)
			elif e.k==3:
				var pink=Color("ffb1e9")
				draw_arc(p,22,0,TAU,24,pink,2.7,true)
				for angle in (FAN if e.fan else STRAIGHT):
					var ray=e.aim.rotated(angle)
					for tick in 4:
						line(e.p+ray*(0.5+tick*0.45),e.p+ray*(0.77+tick*0.45),Color(pink,0.9-tick*0.14),3)
			elif e.k==8:
				var spokes=8 if wave>=8 else (6 if wave>=6 else 4)
				var ang0=e.spin+PI/spokes
				draw_arc(p,26,0,TAU,24,Color("e08aff"),2.8,true)
				for j in spokes:
					var ray=Vector2.from_angle(ang0+j*TAU/spokes)
					line(e.p+ray*0.4,e.p+ray*1.7,Color("e89eff"),3.2)
			elif e.k==9:
				draw_arc(p,28,0,TAU,24,FIRE,3.0,true)
			elif e.k==10:
				# Sniper laser single tracking sightline (turns white-crimson when locked!)
				var locked=e.warning<=0.30
				var lcol=Color("ffffff") if locked else Color(1.0,0.25,0.32,0.75)
				line(e.p,e.p+e.aim*28.0,Color(1.0,0.12,0.22,0.45),7.0 if locked else 3.5)
				line(e.p,e.p+e.aim*28.0,lcol,2.6 if locked else 1.6)
			elif e.k==13:
				if e.phase%3==2:
					var nl=6 if e.h<=e.maxh*0.5 else 4
					for j in nl:
						var ray=e.aim.rotated(j*TAU/float(nl))
						line(e.p,e.p+ray*26.0,Color(1.0,0.2,0.35,0.55),5.0)
				else:
					draw_arc(p,66,0,TAU,32,Color("e86aff"),4.0,true)
			elif e.k==7 and e.phase%4==3:
				draw_arc(p,74,0,TAU,32,Color("e86aff"),4.0,true)
				var p3=e.h<=e.maxh*0.32
				var p2=e.h<=e.maxh*0.65
				var l_angs=[-0.42,-0.14,0.14,0.42] if p3 else ([-0.28,0.0,0.28] if p2 else [-0.22,0.22])
				for la in l_angs:
					var ray=e.aim.rotated(la)
					line(e.p,e.p+ray*28.0,Color(1.0,0.16,0.30,0.52),6.0)
					line(e.p,e.p+ray*28.0,Color("ffe0e8"),2.0)
			elif e.ring:
				draw_arc(p,90,0,TAU,36,RED,4)
				for j in range(2,18):
					var ray=e.aim.rotated(j*TAU/19.0)
					draw_line(p+ray*72,p+ray*(122+45*(1-e.warning)),Color(1,0.35,0.35,0.82),4,true)
				if e.k==7:
					draw_arc(p,100,e.aim.angle()-0.44,e.aim.angle()+0.44,14,MINT,8,true)
					label("安全缺口",p.x-50,p.y-88,18,MINT,100,true,5)
			else:
				var end=bound(e.p+e.aim*(RAM_DISTANCE if e.k==Elite.RAM else (5 if e.k==2 else 10)),e.r)
				line(e.p,end,Color(1,0.12,0.06,0.40),e.r*90)
				line(e.p,end,Color("ffdfc8"),2.8)
				for j in 4:
					var center=arena(e.p.lerp(end,(j+fmod(elapsed*4,1.0))/4.0))
					for side in [-1,1]:
						draw_line(center,center-e.aim*12+e.aim.orthogonal()*side*9,Color.WHITE,3,true)
		var s=e.r*138
		draw_circle(p+Vector2(0,s*0.27),s*0.32,Color(0.05,0.09,0.08,0.28))
		# Special enemy visual auras so every archetype is instantly recognizable!
		if e.k==8: draw_arc(p,s*0.42,elapsed*4,elapsed*4+PI*1.4,20,Color("df82ff"),3,true)
		elif e.k==9: draw_arc(p,s*0.44,0,TAU,20,Color("ff7c38"),3,true)
		elif e.k==10: draw_arc(p,s*0.40,0,TAU,20,Color("ff3b6b"),2.5,true)
		elif e.k==11: draw_circle(p,s*0.42,Color(0.45,1.0,0.25,0.32+0.15*sin(elapsed*12)))
		elif e.k==12:
			draw_circle(p,s*0.52,Color(GOLD,0.35))
			label("宝箱虫",p.x-36,p.y-s*0.56,13,GOLD,72,true,4)
		elif e.k==13: draw_arc(p,s*0.52,0,TAU,32,Color("e86aff"),4.5,true)
		if e.get("twin",0)==2:
			draw_arc(p,s*0.58,elapsed*3.0,elapsed*3.0+PI*1.5,28,Color("ff44aa"),4.0,true)
			draw_arc(p,s*0.58,elapsed*3.0+PI,elapsed*3.0+PI*2.1,20,Color("ffd24c"),2.2,true)
		if e.cold>0:
			var hex=PackedVector2Array()
			var hr=e.r*66.0
			for hi in 6: hex.append(p+Vector2.from_angle(hi*TAU/6.0-PI/6.0)*hr)
			draw_colored_polygon(hex,Color(0.46,0.94,1.0,0.44))
			hex.append(hex[0])
			draw_polyline(hex,Color("d0fbff"),2.4,true)
		var right=hero.x>e.p.x
		var tint=Color(2,2,2) if e.flash>0 else (Color("77ddff") if e.cold>0 else Color.WHITE)
		var tilt=0.06*sin(elapsed*13+p.x*0.01)
		if e.k in ELITES:
			var bob=sin(elapsed*10.0)*3.0 if e.k==Elite.HORNET else 0.0
			elite_portrait(e.k,p+Vector2(0,bob),s,right,tint,tilt)
		elif e.k>=8:
			var extra_id={8:0,9:1,10:2,11:3,12:4,13:5}.get(e.k,0)
			var flip_e=-1 if right!=(e.k in [8,9,10,11,12]) else 1
			draw_set_transform(p,tilt,Vector2(flip_e,1))
			sprite(EXTRA_MOBS,extra_id,3,Vector2.ZERO,s*1.08,tint)
			draw_set_transform(Vector2.ZERO)
		else:
			var flip=-1 if right!=(e.k in [3,6]) else 1
			actor(max(1,e.k) if e.k else 4,p,s,flip,tint,tilt)
		if e.steam_until>elapsed:
			draw_arc(p+Vector2(0,s*0.26),s*0.29,0.12*PI,0.88*PI,12,Color("daeaff"),2.0,true)
		if e.breach>elapsed:
			var mark=p+Vector2(s*0.26,-s*0.36)
			draw_polyline(PackedVector2Array([mark+Vector2(-5,-3),mark+Vector2(0,3),mark+Vector2(5,-3)]),Color("d09aff"),3.0,true)
		if e.wet>0: draw_circle(p-Vector2(0,s*0.46),5,CYAN)
		if e.poison>0:
			label("毒%d"%e.poison,p.x-22,p.y-s*0.50,12,Color("7eff66"),44,true,3)
		if e.k in ELITES:
			var foot=p+Vector2(0,s*0.46+4)
			bar(foot.x-23,foot.y,50,9,e.h/e.maxh,GOLD)
			elite_diamond(foot+Vector2(-24,4))
		elif e.k not in [6,7,13] and e.h<e.maxh: bar(p.x-17,p.y+s*0.42,34,6,e.h/e.maxh,RED)

	# Active piercing sniper laser beams with outer glow!
	for lz in lasers:
		var a=lz.t/lz.max_t
		line(lz.p,lz.p+lz.dir*28.0,Color(1.0,0.15,0.28,0.35*a),28.0*a)
		line(lz.p,lz.p+lz.dir*28.0,Color(1.0,0.22,0.36,0.88*a),14.0*a)
		line(lz.p,lz.p+lz.dir*28.0,Color(1.0,0.96,0.98,a),5.5*a)

	# Hero + Pickup Glow + Shield Barrier + Orbiting Weapons
	var me=arena(hero)
	draw_circle(me+Vector2(0,22),21,Color(0.04,0.07,0.05,0.34))
	if pickup_glow>0.01:
		draw_arc(me,24.0+(1.0-pickup_glow)*22.0,0,TAU,24,Color(GOLD,pickup_glow*0.65),3.0,true)
	if shield>0:
		draw_arc(me,30,0,TAU,48,Color(CYAN,0.55+0.35*minf(1,shield_flash*4)),2.8,true)
	if shield_flash>0:
		var sa=shield_flash/0.28
		var shex=PackedVector2Array()
		for hi in 6: shex.append(me+Vector2.from_angle(hi*TAU/6.0)*36.0)
		draw_colored_polygon(shex,Color(0.42,0.86,1.0,0.26*sa))
		shex.append(shex[0])
		draw_polyline(shex,Color(0.78,0.96,1.0,0.9*sa),3.2,true)
	if spikes>0:
		for si in 8:
			var ang=elapsed*2.2+si*TAU/8.0
			draw_line(me+Vector2.from_angle(ang)*24,me+Vector2.from_angle(ang)*32,Color("ff945c"),2.2,true)
	var orbit_count=min(weapons.size(),10)
	for i in orbit_count:
		var w=weapons[i]
		var slot_ang=-PI*0.5+i*TAU/max(1,orbit_count)
		var orbit_r=38.0 if orbit_count<=6 else 44.0
		var bob=sin(elapsed*4.5+i*1.15)*3.0
		var kick_v=w.aim*(w.kick*15.0)
		var wp=me+Vector2.from_angle(slot_ang)*orbit_r+Vector2(0,bob)+kick_v
		if w.get("flash",0)>0:
			draw_line(me,wp,Color(GOLD,0.55),2.5,true)
			draw_circle(wp,18,Color(GOLD,0.42))
		if w.kick>0.42:
			var mf=wp+w.aim*14.0
			draw_circle(mf,9.0*w.kick,Color(1.0,0.88,0.48,0.55*w.kick))
			draw_circle(mf,4.5*w.kick,Color(1,1,1,0.8*w.kick))
		icon(w.k,wp,28.0+w.kick*5.0,w.aim.angle()*0.25)
	# Rich Typed Particles (0=glow orb, 1=rotating shard, 2=velocity spark, 3=soft cloud)
	for pt in particles:
		var a=pt.t/pt.life
		var pp=arena(pt.p)
		match pt.get("kind",0):
			0:
				var r=pt.size*a
				draw_circle(pp,r*1.8,Color(pt.col.r,pt.col.g,pt.col.b,0.28*a))
				draw_circle(pp,r,Color(pt.col.r,pt.col.g,pt.col.b,a))
				draw_circle(pp,r*0.45,Color(1,1,1,0.75*a))
			1:
				var r=pt.size*(0.55+0.45*a)
				var d0=Vector2.from_angle(pt.rot)
				var d1=d0.orthogonal()
				var poly=PackedVector2Array([pp+d0*r*1.35,pp+d1*r*0.72,pp-d0*r*1.35,pp-d1*r*0.72])
				draw_colored_polygon(poly,Color(pt.col.r,pt.col.g,pt.col.b,a))
				poly.append(poly[0])
				draw_polyline(poly,Color(INK.r,INK.g,INK.b,0.72*a),1.4,true)
			2:
				var vdir=pt.v.normalized() if pt.v.length_squared()>0.001 else Vector2.RIGHT
				var len_px=pt.size*3.0*a
				draw_line(pp-vdir*len_px,pp+vdir*len_px*0.35,Color(pt.col.r,pt.col.g,pt.col.b,a),max(1.5,pt.size*0.65*a),true)
				draw_line(pp-vdir*len_px*0.45,pp+vdir*len_px*0.25,Color(1,1,1,0.85*a),max(1.0,pt.size*0.3*a),true)
			3:
				var r=pt.size*(1.0+(1.0-a)*0.85)
				draw_circle(pp,r,Color(pt.col.r,pt.col.g,pt.col.b,pt.col.a*a*0.72))

	# Player Projectiles with Smooth Tapered Trails & Distinct Elemental Styling!
	for a in bullets:
		var venom=a.get("venom",0)>0
		var homing=a.get("homing",false)
		var c=Color("7eff66") if venom else (Color("c88aff") if homing else (FIRE if a.fire else (Color("a6f6ff") if a.w.base==5 else Color("93eeff"))))
		var ap=arena(a.p)
		var tr=a.get("trail",[])
		if tr.size()>=2:
			for ti in range(tr.size()-1):
				var frac=float(ti+1)/tr.size()
				draw_line(arena(tr[ti]),arena(tr[ti+1]),Color(c.r,c.g,c.b,frac*0.58),2.0+frac*(9.0 if a.fire else 5.5),true)
		if a.w.base==6:
			draw_arc(ap,21,elapsed*14.0,elapsed*14.0+PI*1.3,14,Color(c.r,c.g,c.b,0.62),4.0,true)
			icon(a.w.k,ap,39,elapsed*14.0)
		elif homing:
			draw_circle(ap,13,Color(c.r,c.g,c.b,0.34))
			draw_circle(ap,7.5,c)
			draw_circle(ap,3.8,Color.WHITE)
			draw_diamond(ap,9.5,Color("f5e0ff"),Color(c.r,c.g,c.b,0.75))
		elif a.w.base==5:
			var fdir=a.v.normalized()
			var perp=fdir.orthogonal()
			var dart=PackedVector2Array([ap+fdir*13,ap+perp*4.5,ap-fdir*11,ap-perp*4.5])
			draw_colored_polygon(dart,Color("a6f6ff"))
			draw_line(ap-fdir*9,ap+fdir*11,Color.WHITE,2.2,true)
		else:
			if a.fire:
				draw_circle(ap,12,Color(1.0,0.42,0.08,0.42))
				draw_circle(ap,6.5,GOLD)
			line(a.p-a.v*0.44,a.p,c,7.5)
			line(a.p-a.v*0.35,a.p,PALE,2.5)

	# Layered Combat Effects (0=pop text, 1=jagged 3-layer lightning, 2=double shockwave, 3=3-layer slash, 4=cartoon boom, 5=star flash, 6=spiked whirl)
	for f in effects:
		var p=arena(f.p)
		var t=1.0-f.t/f.length
		var inv_t=1.0-t
		match f.k:
			0:
				var big_f=f.get("big",false)
				var pop=1.22 if (big_f and t<0.18) else 1.0
				var fsize=int((23 if big_f else 17)*pop)
				var rise=t*(48.0 if big_f else 34.0)
				var alpha=1.0 if t<0.65 else max(0.0,1.0-(t-0.65)/0.35)
				var baseline=p.y-18-rise
				if absf(p.x-me.x)<40 and absf(baseline-me.y)<50:
					baseline=me.y-52-rise*0.35
				label(f.txt,p.x-60,baseline,fsize,Color(f.color,alpha),120,true,5)
			1:
				var pts=f.get("pts",[f.p,f.to])
				var scr=PackedVector2Array()
				for pt_w in pts: scr.append(arena(pt_w))
				if scr.size()>=2:
					draw_polyline(scr,Color(f.color.r,f.color.g,f.color.b,0.35*inv_t),12.0*inv_t,true)
					draw_polyline(scr,Color(f.color.r,f.color.g,f.color.b,0.95*inv_t),5.2*inv_t,true)
					draw_polyline(scr,Color(1,1,1,0.95*inv_t),2.0*inv_t,true)
				var br=f.get("branch",[])
				if br.size()>=2:
					draw_line(arena(br[0]),arena(br[1]),Color(f.color.r,f.color.g,f.color.b,0.75*inv_t),2.6*inv_t,true)
			2:
				var r_now=max(2.0,(0.22+0.78*t)*f.rad*ARENA_SCALE)
				draw_arc(p,r_now,0,TAU,32,Color(f.color.r,f.color.g,f.color.b,0.35*inv_t),11.0*inv_t,true)
				draw_arc(p,r_now,0,TAU,32,Color(f.color.r,f.color.g,f.color.b,0.95*inv_t),4.5*inv_t,true)
			3:
				var ang0=f.to.angle()
				var span=f.txt
				var rad_px=f.rad*ARENA_SCALE*(0.76+0.18*t)
				draw_arc(p,rad_px,ang0-span,ang0+span,28,Color(f.color.r,f.color.g,f.color.b,0.30*inv_t),26.0*inv_t,true)
				draw_arc(p,rad_px+2.0,ang0-span,ang0+span,28,Color(f.color.r,f.color.g,f.color.b,0.88*inv_t),13.0*inv_t,true)
				draw_arc(p,rad_px+6.0,ang0-span*0.92,ang0+span*0.92,24,Color(1,1,1,0.92*inv_t),4.0*inv_t,true)
			4:
				var max_r=f.rad*ARENA_SCALE
				if t<0.76:
					var ft=t/0.76
					paint_fx(7,p,Vector2.ONE*max_r*(0.50+1.36*sqrt(ft)),0.85*(1.0-ft*ft))
				draw_arc(p,max_r*(0.28+0.76*t),0,TAU,36,Color(f.color.r,f.color.g,f.color.b,0.92*inv_t),8.0*inv_t,true)
				draw_arc(p,max_r*(0.15+0.62*t),0,TAU,28,Color(1.0,0.92,0.62,0.72*inv_t),3.5*inv_t,true)
			5:
				var sr=f.rad*ARENA_SCALE*(0.45+0.7*t)
				paint_fx(8,p,Vector2.ONE*sr*2.2,inv_t,t*0.28)
			6:
				var rr=f.rad*ARENA_SCALE*(0.55+0.48*t)
				draw_arc(p,rr,0,TAU,32,Color(f.color.r,f.color.g,f.color.b,0.85*inv_t),6.5*inv_t,true)
				draw_arc(p,rr*0.84,0,TAU,24,Color(1,0.95,0.82,0.7*inv_t),2.5*inv_t,true)
				for si in 12:
					var sa=elapsed*9.0+si*TAU/12.0
					var p0=p+Vector2.from_angle(sa)*rr*0.82
					var p1=p+Vector2.from_angle(sa+0.12)*rr*1.12
					draw_line(p0,p1,Color(f.color.r,f.color.g,f.color.b,0.92*inv_t),3.5*inv_t,true)

	draw_hero(hero_id,me-Vector2(0,7+abs(sin(elapsed*10))*4*int(moving)),59,face,Color(1.45,1.36,1.14,0.87) if inv>0 else Color.WHITE)
	bar(me.x-26,me.y+30,52,7,float(hp)/life,MINT)

	# Enemy Bullets with Distinct Silhouettes & Glowing Trails
	for a in hazards:
		var kind=a.get("kind","normal")
		var outer_c=Color("225918") if kind=="poison" else (Color("5a1f7a") if kind=="spiral" else (Color("7a2a0c") if kind=="quill" else Color("66114a")))
		var inner_c=Color("7cff5c") if kind=="poison" else (Color("d978ff") if kind=="spiral" else (Color("ff9242") if kind=="quill" else (Color("fa79eb") if a.get("fan",false) else Color("ff6191"))))
		var hp_pos=arena(a.p)
		draw_line(hp_pos-a.v*4.5,hp_pos,Color(inner_c.r,inner_c.g,inner_c.b,0.38),8,true)
		draw_circle(hp_pos,11.5,Color(inner_c.r,inner_c.g,inner_c.b,0.22))
		draw_circle(hp_pos,9.5,outer_c)
		draw_circle(hp_pos,6.8,inner_c)
		draw_circle(hp_pos,3.0,Color.WHITE)

	# Soft afternoon forest sunbeams & drifting golden light motes (atmosphere without clutter!)
	for bi in 3:
		var bx=940.0+bi*170.0+sin(elapsed*0.4+bi)*18.0
		var beam=PackedVector2Array([Vector2(bx,0),Vector2(bx+95,0),Vector2(bx-320,900),Vector2(bx-415,900)])
		var bcol=PackedColorArray([Color(1.0,0.92,0.62,0.065),Color(1.0,0.92,0.62,0.045),Color(1.0,0.92,0.62,0.0),Color(1.0,0.92,0.62,0.0)])
		draw_polygon(beam,bcol)
	for mi in 14:
		var mp=Vector2(fmod(mi*211+elapsed*14,1440),fmod(mi*149+elapsed*9+sin(elapsed+mi)*12,900))
		var ma=0.18+0.14*sin(elapsed*2.0+mi)
		draw_circle(mp,2.4,Color(1.0,0.94,0.65,ma))

	# Smooth 4-edge crimson hurt vignette (replaces harsh rectangle border!)
	if inv>0.06:
		var ha=min(1.0,(inv-0.06)/0.18)*0.42
		var c_in=Color(0.85,0.10,0.08,0.0)
		var c_out=Color(0.85,0.10,0.08,ha)
		var d=78.0
		draw_polygon(PackedVector2Array([Vector2(0,0),Vector2(1440,0),Vector2(1440-d,d),Vector2(d,d)]),PackedColorArray([c_out,c_out,c_in,c_in]))
		draw_polygon(PackedVector2Array([Vector2(0,900),Vector2(1440,900),Vector2(1440-d,900-d),Vector2(d,900-d)]),PackedColorArray([c_out,c_out,c_in,c_in]))
		draw_polygon(PackedVector2Array([Vector2(0,0),Vector2(d,d),Vector2(d,900-d),Vector2(0,900)]),PackedColorArray([c_out,c_in,c_in,c_out]))
		draw_polygon(PackedVector2Array([Vector2(1440,0),Vector2(1440-d,d),Vector2(1440-d,900-d),Vector2(1440,900)]),PackedColorArray([c_out,c_in,c_in,c_out]))

	if elapsed<2.0:
		var a=1.0 if elapsed<1.4 else (2.0-elapsed)/0.6
		var dinfo=diff_info()
		var b_title="第 %d 波  ·  %s"%[wave+1,THREAT[wave]]
		if dinfo.dual and wave in [4,7,9]: b_title+="  [双首领]"
		panel(Rect2(410,256,620,86),Color(PANEL.r,PANEL.g,PANEL.b,0.88*a),Color(RED if (dinfo.dual and wave in [4,7,9]) else GOLD,0.84*a),16,true)
		title_label(b_title,410,288,27,Color(RED if (dinfo.dual and wave in [4,7,9]) else GOLD,a),620,6)
		label(WAVE_TIPS[wave],410,322,15,Color(PALE,a),620,false,3)

	# --- Crafted Tactile Floating HUD ---
	panel(Rect2(16,10,318,98),Color(PANEL.r,PANEL.g,PANEL.b,0.90),BRASS_HI,14,true)
	bar(54,22,264,24,float(hp)/life,Color("d94848"))
	if shield>0:
		# The number is authoritative. The cyan edge only signals protection.
		draw_line(Vector2(59,44),Vector2(313,44),CYAN,3.0,true)
	ui_icon(9 if shield>0 else 10,Vector2(38,34),28)
	var hp_txt="%d / %d"%[hp,life]+("  (+%d盾)"%shield if shield>0 else "")
	label(hp_txt,54,34,14 if hp_txt.length()>19 else 16,PALE,264,true,4)
	var need_xp=20+10*lvl
	bar(28,55,232,12,float(xp+gained)/need_xp,MINT)
	label("Lv.%d"%(lvl+1),266,61,14,GOLD,54,true,3)
	sprite(ACTORS,8,3,Vector2(42,88),22)
	label("%d"%gained,58,88,16,GOLD,0,true,3)
	var gx=126
	if missed>0:
		draw_parts(Vector2(114,88),22)
		label("×%d"%missed,130,88,15,FIRE,0,true,3)
		gx=190
	draw_coin_icon(Vector2(gx,88),9.0)
	var wallet="%d 金"%gold
	if wave<9: wallet+="  兑+%d"%(exchange_units(gained,wave_stats.harvest)/GOLD_UNIT)
	label(wallet,gx+14,88,14,PALE,0,true,3)

	# Active Combat Buff Stacks Bar with Hand-Crafted Icons (dynamic width for uncapped 3-digit stacks!)
	var trait_text=hero_feedback()
	if trait_text!="":
		pill(22,159,trait_text,Color(HEROES[hero_id].col),13,Color(INK,0.90))
	if heat>0 or empower>0 or spikes>0:
		var bx=20.0
		var buffs=[]
		if heat>0: buffs.append([6,"狂热 %d"%heat,FIRE])
		if empower>0: buffs.append([7,"充能 %d"%empower,CYAN])
		if spikes>0: buffs.append([12,"尖刺 %d"%spikes,Color("ff9268")])
		for bf in buffs:
			var bw=max(84.0,36.0+ceilf(bold.get_string_size(bf[1],HORIZONTAL_ALIGNMENT_LEFT,-1,13).x))
			box(Rect2(bx,115,bw,26),Color(INK,0.86),bf[2],8,1.5)
			ui_icon(bf[0],Vector2(bx+15,128),18)
			label(bf[1],bx+26,128,13,bf[2],0,true,2)
			bx+=bw+6.0

	# Top-Center Brass-Riveted Wave Signboard
	var cur_d=diff_info()
	panel(Rect2(566,8,308,78),Color(PANEL.r,PANEL.g,PANEL.b,0.92),GOLD if elapsed>TIME[wave]-5 else (Color(cur_d.col) if diff==2 else BRASS_HI),14,true)
	var sign_top=("["+cur_d.name+"] " if diff>0 else "")+"第 %d / 10 波 · %s"%[wave+1,THREAT[wave]]
	label(sign_top,566,28,14 if diff>0 else 15,Color(cur_d.col) if diff>0 else GOLD,308,true,3)
	if wave==9:
		var growth=roundi((swarm_health(elapsed)/float(HEALTH[wave])-1.0)*100)
		pill(884,32,"新生虫群生命 +%d%%"%growth,FIRE,13,Color(INK,0.90))
	var left=ceili(TIME[wave]-elapsed)
	title_label("%02d:%02d"%[left/60,left%60],566,58,34,RED if left<=5 else PALE,308,6)
	if bosses.size()==1 and bosses[0].h>0:
		draw_boss_bar(bosses[0],440,92,560,"")
	elif bosses.size()>=2 and bosses.any(func(b):return b.h>0):
		draw_boss_bar(bosses[0],214,92,490," I")
		draw_boss_bar(bosses[1],736,92,490," II")
	panel(Rect2(1134,10,152,50),Color(PANEL.r,PANEL.g,PANEL.b,0.88),BRASS,12,false)
	ui_icon(0,Vector2(1156,35),22)
	label("击杀 %d"%data.kills,1172,35,17,PALE,0,true,3)
	button(1298,10,126,50,"暂停 Esc","pause",false,17)
	# Bottom-Center Saddle-Stitched Leather Weapon Belt
	var show_n=min(weapons.size(),14)
	if show_n>0:
		var tray_w=show_n*46+26
		var tray_x=720-tray_w*0.5
		var belt_r=Rect2(tray_x,828,tray_w,60)
		panel(belt_r,Color("2e1e14"),BRASS,13,false)
		draw_stitched_rect(Rect2(belt_r.position+Vector2(5,5),belt_r.size-Vector2(10,10)),Color(0.95,0.82,0.62,0.28),10.0,5.0)
		for i in show_n:
			var wp=Vector2(tray_x+36+i*46,854)
			var lit=weapons[i].get("flash",0)>0
			box(Rect2(wp-Vector2(19,19),Vector2(38,38)),Color(GOLD,0.28) if lit else Color("1a120d"),GOLD if lit else Color(BRASS,0.65),8,2 if lit else 1)
			icon(weapons[i].k,wp,32)
			bar(wp.x-17,wp.y+21,34,5,1.0-weapons[i].wait/weapons[i].cd,GOLD if lit else MINT)
	if link_time>0:
		var a=min(1.0,link_time*2.2)
		panel(Rect2(540,786,360,34),Color(INK.r,INK.g,INK.b,0.88*a),Color(GOLD,0.85*a),10,false)
		ui_icon(3,Vector2(562,803),18,Color(1,1,1,a))
		label(link_note,540,803,15,Color(GOLD,a),360,true,3)

func draw_boss_bar(b,x,y,w,suffix=""):
	var alive=b.h>0
	var is_t2=b.get("twin",0)==2
	var edge_c=Color("6e6258") if not alive else (Color("e854b8") if is_t2 else RED)
	var fill_c=Color("443a34") if not alive else (Color("b83278") if is_t2 else Color("d94555"))
	panel(Rect2(x,y,w,34),Color(INK.r,INK.g,INK.b,0.90),edge_c,12,false)
	bar(x+26,y+7,w-36,20,max(0.0,b.h)/b.maxh,fill_c)
	if alive:
		var notches=[0.32,0.65] if b.k==7 else ([0.50] if b.k==13 else [])
		for frac in notches:
			var nx=x+28.0+(w-40.0)*frac
			draw_line(Vector2(nx,y+7),Vector2(nx,y+27),INK,3.0)
			draw_line(Vector2(nx,y+8),Vector2(nx,y+26),GOLD,1.4)
	var bm=Vector2(x+16,y+17)
	draw_circle(bm,14.5,INK)
	draw_circle(bm,12.0,Color("3c332d") if not alive else (Color("7a1f5c") if is_t2 else Color("8f212b")))
	draw_arc(bm,12.0,0,TAU,20,MUTED if not alive else GOLD,1.8,true)
	var cr=PackedVector2Array([bm+Vector2(-6,4),bm+Vector2(-7,-4),bm+Vector2(-2.5,0),bm+Vector2(0,-6),bm+Vector2(2.5,0),bm+Vector2(7,-4),bm+Vector2(6,4)])
	draw_colored_polygon(cr,MUTED if not alive else GOLD)
	var bname=("首领 · 破门者" if b.k==6 else ("首领 · 炮台女皇" if b.k==13 else "首领 · 铆钉巨兽"))+suffix
	var btxt=(bname+"   %d / %d"%[ceil(b.h),b.maxh]) if alive else (bname+"   已击破 ✓")
	label(btxt,x+26,y+17,14 if suffix!="" else 15,PALE if alive else MINT,w-36,true,4)

