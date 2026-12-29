extends Node2D

# Stable IDs. 65–76 add branches, 77–84 second forge, 85–87 third forge, 88–119 same-category fusions, 120–127 shield pouch and large accessories.
const NAMES=[
	"折弩","火栅炉","电叉","喷壶","重锤","霜针","回旋刃","散钉枪",
	"簧片","铜环","透镜","水囊","铁钉","圆盾","疾风靴","绷带",
	"连弩","穿甲弩","烈焰栅","雷链叉","暴雨壶","裂地锤","双霜针","雷旋刃",
	"腰袋","方袋","长箭匣","弹药包","熔炉","主背囊",
	"炸药束","弧刃","星杖","轮锯","磁石","心晶","幸运草","怀表",
	"集束雷","嗜血刃","落星杖","磁轨锯","排钉炮",
	"三叉包","月牙包","救援包",
	"毒镖枪","迫击炮","尖刺盾刃","魔能法珠",
	"存钱罐","辣椒瓶","毒液瓶","尖刺甲","充能核","商贩徽",
	"炽焰迫击炮","瘟疫连弩","雷暴战锤","荆棘堡垒","蚀骨毒爪","过载魔球","极寒电叉","狂热钉炮","烈焰轮锯",
	"翠运毒镖","倒刺毒枪","磁暴冰针","鎏金星杖","棘焰栅","甘霖壶","逐风刃","赏金雷","棘锋盾刃","祈星珠","鹰眼迫击炮","电弧熔炉",
	"蜂巢连弩","风暴电叉","蚀骨雨壶","撼魂锤","雾凇双针","熔核集束雷","破甲轮锯","疾风血刃",
	"蜂皇穿云弩","瀚海雷叉","不灭山锤",
	"冰河巨锤","霰箭弩","星雷叉","双刃轮","钟摆机芯","复苏心石","双相电池","幸运金猪",
	"瞄准机芯","磁流瓶","破甲锥","救护徽","风磁石","血棘晶","旅商印","双擒怀表",
	"聚宝匣","沸血药剂","蚀水瓶","钉刺护符","雷鸣环","议价怀表","剧毒心晶","火运草",
	"寒毒针","蒸汽壶","爆钉炮","流星杖","熔岩炮","轮刃盾","赤月飞刃","灵毒枪",
	"护盾袋","扳机匣","引雷线圈","钢制胸甲","连发机匣","雷暴线圈","壁垒重甲","焰行靴"
]
const COST=[
	6,6,6,4,6,5,7,7,
	3,3,2,2,3,4,4,2,
	0,0,0,0,0,0,0,0,
	3,5,6,6,14,0,
	8,5,8,7,2,3,4,5,
	0,0,0,0,0,
	6,7,6,
	7,9,6,5,
	4,4,4,5,5,5,
	0,0,0,0,0,0,0,0,0,
	0,0,0,0,0,0,0,0,0,0,0,0,
	0,0,0,0,0,0,0,0,
	0,0,0,
	0,0,0,0,0,0,0,0,
	0,0,0,0,0,0,0,0,
	0,0,0,0,0,0,0,0,
	0,0,0,0,0,0,0,0,
	3,5,5,7,0,0,0,0
]
const DESC=[
	"弩箭击杀首个目标后可再穿透 1 敌。穿火后每个目标首次命中造成 1.5 倍伤害。",
	"立起火墙时灼烧前方敌人。火墙持续 2.4 秒，可点燃弹幕。",
	"雷击干燥目标时弹向附近 1 敌，造成半伤。湿敌可导电，冻敌触发超导。",
	"泼出半径 2 格的水洼，持续 3 秒。再次泼中湿敌时直伤翻倍。",
	"攻击时：前方 120° 重击；击碎冻结目标造成 2 倍伤害，周围溅射 0.85 倍。",
	"贯穿 2 敌，优先冻结最近的可冻目标 1.6 秒。首领减速。",
	"攻击时：往返穿透敌群，去程与回程各伤一次，可穿火点燃。",
	"攻击时：扇形齐射 4 枚铁钉，每枚都可穿过火墙点燃。",
	"左右星位武器攻速 +30%。",
	"上下星位直击武器伤害 +20%。",
	"星位武器射程 +35%。命中 4 格外敌人时，直伤 +30%。",
	"上下星位火墙与水洼范围 +35%。",
	"星位武器每次攻击首次命中额外造成 7 伤害。",
	"最大生命 +7。星位近战合计每攻 4 次获得 2 盾。",
	"移速 +10%。星位近战每攻 3 次吸取附近零件。",
	"受伤后每 5 秒回 2 血。星位放防具，最大生命 +5。",
	"攻击时：连射 2 支弩箭，每支均可穿过火墙点燃。",
	"攻击时：发射重箭穿透 3 名敌人，可穿过火墙点燃。",
	"立起 6 格宽火墙时灼烧前方敌人。持续 3 秒，可点燃弹幕。",
	"雷击干燥目标时向附近 2 敌弹射半伤雷电。湿敌可传导 3 敌。",
	"向密集处泼出半径 3 格的水洼。再次泼中湿敌时直伤翻倍。",
	"攻击时：160° 阔幅横扫，重锤震碎范围内所有冻结敌人。",
	"同时射出 2 枚冰针，各贯穿 2 敌。只有一个目标时两针集中。",
	"攻击时：穿透折返；回程伤害大增且命中潮湿目标触发导电。",
	"增加 2 格背包槽位。\n包内武器攻击速度 +14%。",
	"增加 4 格背包槽位。\n包内每件配件提供 +2 最大生命。",
	"增加 4 格背包槽位。\n包内武器射程 +20%；弩箭、霜针、铁钉、毒镖穿透 +1。",
	"增加 4 格背包槽位。\n包内投射武器每攻 4 次，额外多射 1 发。",
	"增加 12 格背包槽位。\n相邻材料各占 1 格即可立即锻造（1 次）；成品武器伤害 +15%。",
	"初始 12 格行囊（不可出售）。\n包内每把武器提供 +1 最大生命。",
	"攻击时：投掷炸药，引爆半径 1.6 格内的虫群。",
	"攻击时：极速挥砍前方 90° 范围，出招迅猛。",
	"星芒打击 2 敌。多余星芒集中攻击最近敌人，造成半伤。",
	"攻击时：360° 贴身高速环切周围所有敌人。",
	"拾取范围 +1 格。星位投射武器射程 +18%。",
	"每击杀 14 敌回 1 血。星位近战每攻 4 次回 1 血。",
	"暴击率 +6%。星位放配件，收获 +12%。",
	"全武器攻速 +10%。星位成品武器攻速再加 20%。",
	"攻击时：投掷集束炸药，爆炸半径扩大至 2.4 格。",
	"攻击时：疾风连斩，每命中 14 次回复 1 点生命。",
	"群星打击 4 敌。多余星芒集中攻击最近敌人，造成半伤。",
	"攻击时：360° 环切敌人，同时吸附周围 4 格内所有零件。",
	"攻击时：扇形齐射 6 枚铁钉，每枚均可穿过火墙点燃。",
	"增加 4 格背包槽位。\n包内武器合计每攻 4 次，全袋武器冷却减少 0.7 秒。每包触发间隔 0.7 秒。",
	"增加 5 格背包槽位。\n包内武器合计攻击 5 次，获得 2 点护盾。",
	"增加 4 格背包槽位。\n包内近战合计击杀 4 名敌人，回复 1 点生命。",
	"攻击时：射出穿透毒镖，为目标叠加 2 层剧毒（持续扣血）。",
	"攻击时：抛射重型榴弹，大范围爆破并留下 2 秒灼热火域。",
	"攻击时：前方 110° 盾击获得 1 点护盾，每 2 击获得 1 层尖刺。",
	"射出追踪秘法弹，每 4 攻获得 1 层充能。",
	"每波结算额外获得 3 金。",
	"开局 +3 狂热。星位武器合计每攻 7 次再得 1 层。",
	"星位武器每攻 2 次，向最近敌人施加 2 层剧毒。",
	"护甲 +1，开局 +3 尖刺。星位近战合计每攻 6 次叠 1 刺。",
	"开局 +3 充能。星位武器每攻 4 次再得 1 层。",
	"商店折扣 +15%。超过 35% 后收益递减，最高 80%。",
	"攻击时：连轰 2 发烈焰榴弹，生成火域并叠加 1 层狂热。",
	"攻击时：连射 2 支穿透毒箭，附带 2 层剧毒且可穿火点燃。",
	"攻击时：150° 雷霆重砸，同时释放 3 道连锁闪电，触发碎冰与超导。",
	"攻击时：160° 荆棘震击，获得 2 点护盾与 1 层尖刺，双倍尖刺反伤。",
	"攻击时：极速连斩并叠加 1 层剧毒，每 10 击获得 1 层狂热。",
	"齐射 3 枚追踪星弹，每 2 轮获得 1 层充能。",
	"攻击时：极寒电击并溅射冰霜水雾，单器自循环导电与超导。",
	"攻击时：扇射 5 枚炙热铁钉（可穿火），每 3 轮叠加 1 层狂热。",
	"攻击时：360° 烈焰环切，点燃周围敌群并可触发融化与蒸汽。",
	"毒镖可贯穿 2 敌，自带 20% 暴击率。命中叠 2 层毒，暴击再叠 3 层。",
	"贯穿 4 敌，每命中一人叠 1 层毒。每穿过一人，下一击多造成 4 点伤害。",
	"穿透 3 敌并冻结。命中时将周围 2 格内的小怪拉向落点。",
	"三星轰击，余星半伤集火。每 5 金伤害 +5%，上限 +30%。过关 +2 金。",
	"立起 5 格火墙灼烧前方，持续 3 秒。灼烧附加尖刺伤害，最多 +12。开局 +3 刺。",
	"泼出半径 2.5 格的水洼。每 3 次泼水回复 2 生命，满血时改为 +2 护盾。",
	"移速 +8%。折返时命中每个敌人都能缩短自身冷却 0.12 秒，每次折返最多 3 次。",
	"爆破半径 2 格。每击杀 3 敌获得 1 金，每波最多 5 金。",
	"盾击获得 1 护盾与 1 层尖刺，额外造成尖刺层数 × 0.6 的伤害，最多 +18。护甲 +1。",
	"追踪双弹，自带 20% 暴击率。自身每暴击 4 次获得 1 层充能。",
	"优先轰击射程内生命最高的敌人，爆炸半径 2.2 格。中心 1 格内额外造成 50% 伤害。",
	"立起 5 格火墙灼烧前方，持续 3 秒。灼烧可导电或超导。开局 +3 充能。",
	"连射两箭。每 3 轮额外扇射 3 支蜂刺箭，所有箭矢都能穿火。",
	"命中湿敌传导 3 敌。每 3 击向周围最多 4 敌释放半伤雷暴，并获得 1 层充能。",
	"向密集处泼出半径 3 格的毒雨。落地叠 2 层毒，原本已潮湿的敌人再叠 2 层。",
	"160° 重击。命中至少 3 敌或触发碎冰，回复 1 点生命并获得 1 护盾。",
	"双针各贯穿 2 敌，可集火。冻结时留下半径 1.8 格的水洼，持续 2 秒。",
	"爆破半径 2.5 格，留下持续 2 秒的火带。单次炸中至少 3 敌时获得 1 层狂热。",
	"360° 环切并吸取 4 格内零件。命中敌人使其受到的直伤 +20%，持续 2 秒，不叠加。",
	"移速 +8%。移动中斩击弧度扩大到 180°，每命中 12 次回复 1 生命。",
	"连射两箭，每 3 轮额外扇射 5 支蜂刺箭。每箭可穿火并贯穿 3 敌。",
	"命中前浸湿周围 3 格，导电传至 5 敌。每 3 击向附近 4 敌释放半伤雷暴并 +1 充能。",
	"360° 碎冰重击。命中至少 3 敌或碎冰时回 1 血、获得 2 盾和 1 刺，附加尖刺伤害最多 24。",
	"140° 碎冰重击。每次挥击后冻结前方最近的 3 个可冻敌人 1.6 秒，方便追击。",
	"发射 5 支可穿火弩箭。中间一箭穿透 3 敌，近身时可集中命中。",
	"雷击主目标，再向附近两敌各发射一枚半伤追踪弹。每 4 轮获得 1 层充能。",
	"360° 环切后，向前方 120° 再挥一刀，造成 65% 直伤。",
	"左右武器攻速 +30%，上下武器伤害 +22%。转动机芯可交换方向。",
	"最大生命 +9。星位近战合计每攻 5 次回 1 血。",
	"上方武器每攻 4 次叠 1 充能，右方武器每攻 4 次叠 1 狂热。",
	"每波结算 +3 金。两颗星各放一把武器，收获 +25%。",
	"前方投射射程 +35%，命中 4 格外敌人直伤 +30%。后方投射攻速 +30%。",
	"拾取范围 +1.5 格。星位火墙与水洼范围 +45%。",
	"前方直击武器首击 +9，后方近战伤害 +25%。",
	"最大生命 +14。星位近战合计每攻 4 次获得 2 盾。",
	"移速 +12%，拾取范围 +2 格。星位近战每攻 2 次吸取附近零件。",
	"护甲 +1，开局 +4 尖刺。斜角近战合计每攻 5 次回复 1 生命。",
	"商店折扣 15%。两颗星各放一件配件，每波结算 +2 金。",
	"全武器攻速 +15%。星位成品武器攻速再加 25%。",
	"每波结算 +5 金，商店折扣 15%。",
	"受伤后每 5 秒回 2 血。星位武器合计每攻 6 次叠 1 狂热。",
	"星位地面武器范围 +25%。菱形位投射合计每攻 2 次向最近敌人施加 2 层毒。",
	"护甲 +1。星位近战首击 +7，菱形位近战合计每攻 4 次叠 1 尖刺。",
	"星位雷电伤害 +32%。菱形位武器每攻 6 次获得 1 充能。",
	"全武器攻速 +12%，商店折扣 20%。",
	"每击杀 14 敌回复 1 生命。星位近战合计每攻 2 次向最近敌人施加 2 层毒。",
	"暴击 +8%。星位投射武器合计每攻 5 次得 1 狂热。",
	"贯穿 3 敌，先冻结再叠 2 层剧毒，冻结或潮湿时毒层翻倍。",
	"泼出半径 2.5 格的水洼，并在落点引爆一次蒸汽，留下 2 秒火带。",
	"扇射 5 枚可穿火铁钉，首枚命中时引爆半径 1.6 格的区域，造成 2 倍钉伤。",
	"三星轰击，余星半伤集火。向主目标追加追踪弹，每 4 轮获得 1 充能。",
	"爆破半径 2.4 格，落点生成十字火墙，持续 3 秒，可点燃穿墙弹幕。",
	"360° 环击，获得 1 护盾。同时击中至少 3 敌时改为获得 3 护盾。",
	"飞刃往返穿透，投出时向前方 120° 补一刀，造成自身伤害，范围 2.4 格。",
	"追踪毒镖穿透 2 敌，命中叠 2 层毒，每 4 轮获得 1 层充能。",
	"增加 1 格背包空间。每波开场获得 3 点护盾，空袋生效，可无限叠加。",
	"上方武器攻速 +28%。下方投射合计每攻 3 次，上方武器冷却 -0.4 秒。",
	"开局 +4 充能。星位雷电武器伤害 +32%。",
	"护甲 +2，最大生命 +13。星位近战合计每攻 5 次获得 2 护盾。",
	"上方武器攻速 +40%。下方投射合计每攻 2 次，上方武器冷却 -0.4 秒。",
	"星位雷电伤害 +40%。左右武器合计每攻 5 次获 1 充能。",
	"护甲 +2，最大生命 +20，开场护盾 +4。星位近战合计每攻 3 次获得 2 护盾。",
	"移动速度 +14%。星位近战合计每攻 4 次获得 1 狂热。"
]
const SHORT_DESC=[
	"击杀穿透 · 可穿火","立墙灼烧 · 点燃弹幕","雷电弹射 · 导电/超导","水洼 · 湿敌双倍伤害",
	"重击横扫 · 碎冰溅射","穿透冰封 · 控场","穿透折返 · 可穿火","4发扇射 · 可穿火",
	"左右攻速 +30%","上下伤害 +20%","射程 +35% · 远射增伤","火墙与水洼范围 +35%",
	"单星首击 +7 伤","生命 +7 · 近战加盾","移速 +10% · 近战吸取","每5秒回2血 · 防具加血",
	"连射两箭 · 可穿火","穿透3敌 · 可穿火","超长火墙 · 持续3秒","双弹射 · 湿敌传导",
	"瞄准怪群 · 大片水洼","160°重击 · 强力碎冰","双针贯穿 · 可集火","高伤回程 · 回程导电",
	"武器攻速 +14%","每配件生命 +2","射程+20% · 穿透+1","投射每4击多射1发","炉内速合 · 成品+15%伤","每武器生命 +1",
	"范围爆破虫群","极速90°斩击","双星 · 余星集火","360°贴身环切",
	"拾取+1 · 投射+射程","14杀回1血 · 近战回血","暴击 +6% · 单星收获 +12%","全攻速 +10% · 成品加速",
	"超大范围爆破","14击回1生命","四星 · 余星集火","环切并吸零件","6发暴雨铁钉",
	"4击全袋减0.7s冷却","5击获得2点护盾","近战4杀回复1生命",
	"射出毒镖 · 叠2层剧毒","重型榴弹 · 落地火域","盾击加盾 · 叠1层尖刺","追踪秘法弹 · 4击充能",
	"每波 +3 金","开局3狂热 · 7击叠层","单星每2击施毒","护甲+1 · 开局3层尖刺","开局3充能 · 4击叠层","商店全商品 -15% 折扣",
	"双发烈焰榴弹+狂热","双发穿透毒箭·可穿火","重锤带3道闪电·超导","巨盾震击+双倍尖刺","极速剧毒双斩+狂热","3发追踪星弹+充能","寒雾电叉·自循环超导","5发灼热铁钉+狂热","360°烈焰环切·融化",
	"暴击追加剧毒","贯穿四敌 · 逐次增伤","冰封贯穿 · 磁力聚怪","存金增伤 · 三星齐落","尖刺强化灼烧","三泼回血 · 满血加盾","折返减冷 · 移速 +8%","爆破解敌 · 收取赏金","叠刺重击 · 护甲 +1","追踪双星 · 暴击充能","瞄准强敌 · 中心增伤","电火双栅 · 开局充能",
	"两连射 · 每三轮扇射","三击雷暴 · 叠加充能","聚群毒雨 · 潮湿增毒","群击或碎冰 · 吸血护盾","双针冰封 · 落点成洼","爆破留火 · 群击狂热","群体破甲 · 吸取零件","移动半圆斩 · 吸血",
	"穿透连弩 · 蜂群齐射","潮涌导电 · 雷暴充能","环击碎冰 · 血盾叠刺",
	"挥锤冰封 · 下击碎冰","五发散射 · 中箭贯穿","电击连锁 · 星弹追踪","环切 · 前方追加斩","横向加速 · 纵向增伤","生命 +9 · 近战回血","攻速和伤害双蓄能","每波 +3 金 · 双星收获 +25%",
	"远射增伤 · 攻速","拾取 · 扩域","首击 · 近战增伤","生命 · 近战护盾","疾行拾取","棘甲汲血","折扣 · 双星产金","全攻速 +15% · 成品加速",
	"每波 +5 金 · 折扣","狂热再生","扩域 · 投射施毒","近战叠刺","雷电增伤 · 蓄能","折扣 · 攻速","近战毒雾 · 击杀回血","暴击 · 狂热",
	"穿透冰毒","水火双域","五发爆破","三星追击","十字火墙","环击格挡","远投近斩","追踪施毒",
	"开场获得 3 护盾","双格联动上弦","初始充能 · 雷电增伤","护甲生命 · 近战护盾","强力上弦","高压蓄能","厚甲 · 开场护盾","移速 · 近战狂热"
]
const PAIRS=[
	[0,8],[0,10],[1,11],[2,9],[3,10],[4,12],[5,8],[6,9],[30,12],[31,35],[32,37],[33,34],[7,8],
	[47,51],[0,52],[4,9],[48,13],[31,52],[49,54],[2,11],[7,51],[33,51],
	[46, 36],[46, 12],[5, 34],[32, 50],[1, 53],[3, 15],[6, 14],[30, 55],[48, 53],[49, 36],[47, 10],[1, 54],
	[16, 12],[19, 34],[20, 52],[21, 35],[22, 11],[38, 51],[41, 9],[39, 14],
	[77, 10],[78, 11],[80, 53],
	[4, 5],[0, 7],[2, 49],[33, 31],[8, 9],[15, 35],[51, 54],[36, 50],
	[10, 8],[11, 34],[12, 9],[13, 15],[34, 14],[35, 53],[36, 55],[37, 8],
	[50, 55],[51, 15],[52, 11],[53, 12],[54, 9],[55, 37],[52, 35],[36, 51],
	[5, 46],[3, 1],[7, 30],[32, 49],[47, 1],[48, 33],[6, 31],[46, 49],
	[121, 8],[122, 54],[123, 13],[14, 51]
]
const PRODUCT=[
	16,17,18,19,20,21,22,23,38,39,40,41,42,
	56,57,58,59,60,61,62,63,64,
	65,66,67,68,69,70,71,72,73,74,75,76,
	77,78,79,80,81,82,83,84,
	85,86,87,
	88,89,90,91,92,93,94,95,
	96,97,98,99,100,101,102,103,
	104,105,106,107,108,109,110,111,
	112,113,114,115,116,117,118,119,
	124,125,126,127
]
const POWER=[
	12,5,14,8,18,11,10,5, 0,0,0,0,0,0,0,0,
	12,19,7,19,10,29,14,13, 0,0,0,0,0,0,
	26,7,15,13, 0,0,0,0, 34,9,18,16,6,
	0,0,0,
	7,25,12,9, 0,0,0,0,0,0,
	23,8,28,18,8,8,15,6.5,15,
	11,14,15,19,7,11,13,35,17,10,37,7,
	13,24,10,35,17,42,21,12,
	14,28,42,
	25,8,21,16,0,0,0,0,
	0,0,0,0,0,0,0,0,
	0,0,0,0,0,0,0,0,
	13,10,6,17,43,22,14,14,
	0,0,0,0,0,0,0,0
]
const CD=[
	0.75,3.2,0.75,2.1,1.2,0.98,1.4,1.1, 0,0,0,0,0,0,0,0,
	0.76,0.76,3,0.7,2.05,1.12,0.95,1.35, 0,0,0,0,0,0,
	2.1,0.48,1.1,1, 0,0,0,0, 1.85,0.46,1.1,0.85,1,
	0,0,0,
	0.8,2.15,1.05,1.05, 0,0,0,0,0,0,
	2.15,0.9,1.12,0.95,0.48,1.1,0.72,0.95,0.9,
	0.76,0.84,0.9,1.04,3,1.95,1.15,1.85,1,1.02,2,3,
	0.82,0.68,2.25,1.1,0.9,1.8,0.85,0.44,
	0.76,0.65,1.06,
	1.15,0.92,0.78,0.86,0,0,0,0,
	0,0,0,0,0,0,0,0,
	0,0,0,0,0,0,0,0,
	0.95,2.35,1.1,1.1,2.1,1.05,1.25,0.75,
	0,0,0,0,0,0,0,0
]
const RANGE=[
	8,8,6.5,7,2.6,6,6,5, 0,0,0,0,0,0,0,0,
	8,8,8,6.8,7,2.6,6,6, 0,0,0,0,0,0,
	7,2.5,7,2.0, 0,0,0,0, 7,2.7,8,2.4,5,
	0,0,0,
	7.5,8.5,2.4,7.5, 0,0,0,0,0,0,
	9.0,8.2,2.9,2.8,2.7,8.5,6.8,5.8,2.5,
	8,8,6,8,8,7,6,7,2.6,8,10,8,
	8,7,7,2.9,6.5,7.5,2.5,2.9,
	10,7.5,3.1,
	2.8,7,7,2.4,0,0,0,0,
	0,0,0,0,0,0,0,0,
	0,0,0,0,0,0,0,0,
	7,7,5.5,8,8.5,2.5,6,8,
	0,0,0,0,0,0,0,0
]
const TIME=[14,18,22,28,36,44,48,54,60,75]
# [Chasers, Chargers, Shooters, Splitters, Armored, Spiral(8), Bomber(9), Sniper(10), Venom(11)]
const COUNT=[
	[34],
	[50,0,4],
	[78,11,9],
	[118,15,16,0,0,5],
	[136,11,17,0,0,6,4],
	[186,15,24,22,0,10,8,6],
	[220,24,32,14,18,15,12,9,12],
	[245,22,36,22,16,17,13,10,14],
	[305,34,44,28,28,22,18,15,22],
	[320,30,46,24,26,24,18,15,22]
]
const HEALTH=[5,10,15,26,44,72,140,260,460,750]
const SWARM_BONUS=[-8,-8,-8,-8,-8,0,10,14,18,22]
# Elites take chaser slots. Their health follows ordinary wave, gear and difficulty modifiers.
enum Elite { RAM=14, HORNET, SCORPION, SNAIL }
const ELITES={
	Elite.RAM:{title="赤角犀甲",frame=0,hp=8.0,r=0.56,speed=1.85,range=0.0,windup=0.78,rest=3.4},
	Elite.HORNET:{title="连弩蜂",frame=1,hp=5.0,r=0.48,speed=2.65,range=5.6,windup=0.62,rest=2.45},
	Elite.SCORPION:{title="紫晶蝎",frame=2,hp=7.0,r=0.54,speed=1.85,range=3.8,windup=0.72,rest=3.15},
	Elite.SNAIL:{title="熔壳蜗",frame=3,hp=6.0,r=0.52,speed=1.35,range=7.5,windup=0.60,rest=4.1}
}
const ELITE_COUNTS=[0,0,0,4,7,10,15,20,26,34]

func elite_kinds():
	if wave<3: return []
	var kinds=[Elite.RAM,Elite.HORNET]
	if wave>=4: kinds.append(Elite.SCORPION)
	if wave>=5: kinds.append(Elite.SNAIL)
	return kinds

func elite_count():
	return roundi(ELITE_COUNTS[wave]*diff_info().cnt)

const BOSS_HP={6:1250,13:11500,7:52000}
const FINAL_HEALTH=1200

func swarm_health(seconds):
	if wave!=9: return HEALTH[wave]
	return lerpf(HEALTH[wave],FINAL_HEALTH,clampf(float(seconds)/TIME[wave],0.0,1.0))

const WAVE_GOLD=[8,8,8,7,6,5,4,3,2,0]
const PARTS_PER_GOLD=8
# Store fractional gold in 1/800 units so new harvest bonuses never revalue old pickups.
const GOLD_UNIT=PARTS_PER_GOLD*100
const EXTRA_ENEMIES={50:8,104:12}
const EXTRA_HEALTH={37:8,103:10}

func swarm_counts(bonus):
	var counts=[]
	var previous=0
	var scale=diff_info().cnt*(1.0+SWARM_BONUS[wave]*0.01)
	for n in COUNT[wave]:
		var amount=roundi(n*scale)
		if wave<5:
			# Round the running totals to cut the previous wave budget by 10% exactly.
			var old_total=previous
			previous+=amount
			amount=roundi(previous*0.9)-roundi(old_total*0.9)
		counts.append(roundi(amount*(1.0+bonus*0.01)))
	return counts

func exchange_units(picked_up,harvest_pct):
	return gold_credit+picked_up*(100+harvest_pct)

func risk_text(k):
	if k in EXTRA_ENEMIES: return "普通怪数量 +%d%%"%EXTRA_ENEMIES[k]
	if k in EXTRA_HEALTH: return "普通怪生命 +%d%%"%EXTRA_HEALTH[k]
	return ""

# 3 Difficulty Tiers: Normal (baseline), Hard, Hell (Dual Bosses on elite & finale waves!)
const DIFFS=[
	{id=0,name="普通",tag="标准体验",col="7be67e",hp=1.0,dmg=1.0,cnt=1.0,spd=1.0,dual=false,desc="十波虫潮，击破宝藏金虫获得宝箱。终战追虫每击 13 点。"},
	{id=1,name="困难",tag="高压挑战",col="ff9442",hp=1.50,dmg=1.18,cnt=1.22,spd=1.08,dual=false,desc="生命 +50%、数量 +22%，宝箱怪更多。终战追虫每击 19 点。"},
	{id=2,name="地狱",tag="双BOSS",col="ff5c5c",hp=1.85,dmg=1.32,cnt=1.38,spd=1.14,dual=true,desc="生命 +85%、数量 +38%，双首领同时登场。终战追虫每击 22 点。"}
]
const THREAT=["初探峡谷","射手现身","甲虫冲锋","螺旋弹阵","首领 · 破门者","激光狙击","毒囊轰炸","首领 · 炮台女皇","虫海总攻","首领 · 铆钉巨兽"]
const WAVE_TIPS=[
	"躲开红色落点，拾取零件升级。每 8 零件基础兑换 1 金。",
	"紫色射手会发射粉色弹幕，留意虚线预警",
	"黄色甲虫会直线冲锋；击败逃跑的宝藏金虫可爆宝箱！",
	"金色菱标是高血量精英，注意冲锋和扇射。",
	"破门者冲锋时会甩出尖刺弹。击破得宝箱和 12 金。",
	"激光狙击虫登场！红线锁定变白时立刻侧移躲开射线",
	"轰炸虫与自爆毒囊袭来，远离红圈落点与地面毒池",
	"炮台女皇会交替轰炸和扫射。击破得双宝箱和 20 金。",
	"终战前最后整备！物价已大幅上涨，善用锁定与锻造",
	"新生虫群血量随时间提高。穿过弹环绿弧，半血后留意激光！"
]

# 6 Playable Characters (Brotato-inspired open-ended traits, zero elemental lock-in!)
const HEROES=[
	{id=0,name="拾荒匠",tag="废料急救",col="ffca4b",desc="伤害 +10%，每波首刷免费。波内每拾取 12 零件，回复 1 生命并获得 2 护盾。",perk="沿掉落路线游走，补领零件也计入"},
	{id=1,name="行囊客",tag="跨包拼接",col="7be67e",desc="初始 26 血，额外带腰袋。每个包 +3% 攻速（最多 24%）。武器每多跨一个包 +12% 伤害（最多 36%）。",perk="用长条武器横穿多包，保留拼接缝"},
	{id=2,name="重装铁匠",tag="格挡反击",col="72ddff",desc="护甲 +1，开局 4 盾、2 刺。护盾吸收伤害时近战冷却 -0.45 秒（间隔 1 秒）。射程 -12%。",perk="集中堆盾，在近身包围中反击"},
	{id=3,name="军火贩",tag="第五轮齐射",col="ff9442",desc="投射与爆破攻速 +12%，各自每攻 5 次额外齐射一轮。刷新费 -1 金，商品贵 10%。",perk="追射不重复计数，适合多弹和爆破"},
	{id=4,name="炼金学徒",tag="随身锻炉",col="e182f5",desc="开局 +6 金。每波整备可免费速合 1 次，仍消耗相邻材料。前 6 次锻造各永久 +2 生命、+4% 伤害。",perk="可连续锻造，优先消耗随身次数"},
	{id=5,name="贪婪游侠",tag="藏金暴击",col="ff6b5e",desc="每波 +4 金，暴击 +10%，倍率 1.95 倍。每留 2 金再加 1% 暴击（最多 +20%）。初始 26 血，受伤 +15%。",perk="留金提高暴击，花钱补强装备"}
]
const START_WEAPONS=[0,2,4,31,48,7] # 折弩、电叉、重锤、弧刃、尖刺盾刃、散钉枪（仅普通/精良）

enum Upgrade { HP, DAMAGE, SPEED, MOVE, CRIT, HARVEST, ARMOR }
const UP_NAMES=["最大生命","全武器伤害","攻击速度","移动速度","暴击率","收获","护甲减伤"]
const UP_ICONS=[35,9,8,14,12,36,13]
const UP_TIERS=[
	[5,8,12,16],
	[8,13,19,26],
	[6,10,15,22],
	[5,8,12,16],
	[6,10,16,22],
	[12,20,30,45],
	[1,2,3,4]
]
const UP_UNITS=["","%","%","%","%","%",""]
const UP_NOTES=[
	"提高生存容错，每波开场回满生命",
	"所有武器的基础攻击伤害同步提高",
	"前 100% 全额生效，接下来 100% 按 75% 计，超过 200% 的部分按 50% 计。",
	"前 45% 全额生效，接下来的 45% 按 75% 计，超过 90% 的部分按 50% 计。",
	"暴击率最高 100%，包含武器自带的暴击加成。",
	"每 8 零件基础兑换 1 金。收获提高兑换收益，零头留到下波。",
	"每次受击抵消等量伤害（最多减免 70%，最低受到 1 点伤害）"
]

const POCKET=Vector2i(-10,-10)
var state="menu"
var items=[]
var offers=[]
var wave=0
var gold=0
var xp=0
var lvl=0
var gold_credit=0
var missed=0
var roll=0
var start=0
var hero_id=0
var diff=0
var upgrades=[0,0,0,0,0,0,0]
var upgrade_totals=[0,0,0,0,0,0,0]
var options=[]
var option_grades=[0,0,0]
var up_rerolls=0
var crate_queue=[]
var next_id=0
var picked=[]
var history=[]
var message=""
var toast_time=0.0
var tally={}
var pending=[]
var report=[]
var alchemy_used=false
const BOARD=Rect2i(0,0,8,9)
const START_POS=Vector2i(2,3)

func say(s):
	message=s
	toast_time=2.4

enum Grade { COMMON, FINE, RARE, EPIC, LEGENDARY }
const GRADE_NAMES=["普通","精良","稀有","史诗","传说"]
# Fixed per-rarity weapon power, before character, star and backpack bonuses.
const GRADE_POWER_PCT=[75,90,100,115,135]
const GRADES=[
	0,1,0,1,0,1,2,1, # 0–7
	0,0,0,1,0,1,1,0, # 8–15
	2,3,2,2,2,2,2,4, # 16–23
	0,0,1,1,3,0,     # 24–29
	2,0,3,2,1,2,2,3, # 30–37
	3,3,4,3,4,       # 38–42
	2,2,2,           # 43–45
	2,3,0,2,         # 46–49 new weapons (尖刺盾刃为普通，适合开局)
	0,1,1,2,3,2,     # 50–55 new accessories
	4,3,4,4,4,4,3,3,3,
	3,3,2,4,3,2,3,3,3,3,4,4,
	3,3,4,3,4,4,4,4,
	4,4,4,
	3,3,3,3,2,3,4,3,
	2,2,2,2,2,3,3,4,
	3,2,2,3,4,4,3,3,
	3,3,3,4,4,3,3,3,
	1,1,2,2,3,4,4,3
]
const SHOP_WEIGHTS=[[55,30,13,2],[40,33,21,6],[30,32,27,11],[22,30,32,16]]
const SHOP_WEAPONS=[0,1,2,3,4,5,6,7,30,31,32,33,46,47,48,49]
const SHOP_ACCESSORIES=[8,9,10,11,12,13,14,15,34,35,36,37,50,51,52,53,54,55,121,122,123]
const SHOP_BAGS=[24,25,26,27,28,43,44,45,120]

func grade_weights():
	return SHOP_WEIGHTS[clampi((wave-1)/2,0,SHOP_WEIGHTS.size()-1)]

func roll_grade():
	var w=grade_weights()
	var total=w[0]+w[1]+w[2]+w[3]
	var ticket=randi_range(0,total-1)
	for g in 4:
		ticket-=w[g]
		if ticket<0: return g
	return 0

func pick_stock(pool):
	var weights=grade_weights()
	var groups=[[],[],[],[]]
	var total=0
	for k in pool:
		var grade=GRADES[k]
		if groups[grade].is_empty(): total+=weights[grade]
		groups[grade].append(k)
	var ticket=randi_range(0,total-1)
	for grade in groups.size():
		if groups[grade].is_empty(): continue
		ticket-=weights[grade]
		if ticket<0: return groups[grade].pick_random()
	return pool[0]

func roll_upgrades():
	var pool=range(UP_NAMES.size())
	if hero_stats().crit>=CRIT_CAP: pool.erase(Upgrade.CRIT)
	pool.shuffle()
	options=pool.slice(0,3)
	option_grades=[]
	for i in 3: option_grades.append(roll_grade())

func upgrade_val(stat,tier):
	return UP_TIERS[stat][clampi(tier,0,3)]

func apply_upgrade(stat):
	var idx=options.find(stat)
	var tier=option_grades[idx] if idx>=0 and idx<option_grades.size() else 0
	upgrades[stat]+=1
	upgrade_totals[stat]+=upgrade_val(stat,tier)

const BAG_IDS=[24,25,26,27,28,29,43,44,45,120]

func bag(k):
	return k in BAG_IDS

func count_gear(k):
	return active().filter(func(o):return o.k==k).size()

func forge_depth(k):
	var depth=0
	while k in PRODUCT:
		depth+=1
		k=PAIRS[PRODUCT.find(k)][0]
	return depth

# Occupied tiles only. Holes in an L, T or U never count.
const SIZE_BONUS=[0,0,12,26,44,65]
func size_bonus(k):
	return SIZE_BONUS[shape(k).size()] if weapon(k) else 0

func base_power(k):
	return POWER[k]*(1.0+size_bonus(k)*0.01)*GRADE_POWER_PCT[GRADES[k]]*0.01

# Direct output shown on the card. Effects, return trips and extra targets are separate.
const VOLLEY_SIZE={7:4,16:2,22:2,32:2,40:4,42:6,56:2,57:2,61:3,63:5,68:3,74:2,77:2,81:2,85:2,89:5,114:5,115:4}

func direct_dps(k,power,interval):
	return power*VOLLEY_SIZE.get(k,1)/(0.5 if base(k)==1 else interval)

func base(k):
	while k in PRODUCT: k=PAIRS[PRODUCT.find(k)][0]
	return k

func weapon(k):
	var b=base(k)
	return b<8 or b in [30,31,32,33,46,47,48,49]

func item_tags(k):
	if bag(k): return ["背包"]
	var tags=[]
	if k in PRODUCT: tags.append("成品")
	tags.append("武器" if weapon(k) else "配件")
	var b=base(k)
	if b in [0,5,6,7,46]: tags.append("投射")
	if b in [4,31,33,48]: tags.append("近战")
	if b in [0,6,7]: tags.append("可穿火")
	if b in [1,3]: tags.append("地面")
	if b in [2] or k in [23,58,62,76]: tags.append("雷电")
	if b in [30,47] or k==114: tags.append("爆破")
	if b in [46,49] or k in [35,36,52,57,60,79,90,93,95]: tags.append("秘法")
	if k in [13,14,35,48,53,59,73,93,99,100,101,107,117,123,126,127] and "防具" not in tags: tags.append("防具")
	return tags

func glossary_for(k):
	var t=base(k)
	if k in [46,52,57,60,65,66,79,106,110,112,119]: return ["fire","剧毒每 0.6 秒造成层数 ×1.5 的伤害，可持续叠加。"]
	if k in [48,53,59,69,73,87,101,107]: return ["shield","尖刺受击时反弹层数 ×2.5 的伤害并击退敌人。"]
	if k in [51,56,63,82,105,111,127]: return ["fire","狂热每层加 1.5% 攻速，超过 40 层后每层加 0.5%。"]
	if k in [49,54,61,74,76,78,86,90,94,108,115,122,125]: return ["bolt","充能前 12 层每层 +1 直伤，之后 +0.35，多发折算。"]
	if t in [0,1,6,7,47]: return ["fire","穿火 ×1.5 · 融化 ×3.5 · 蒸汽溅射 ×0.65 并减速。"]
	if t in [2,3] or k in [23,58,62]: return ["bolt","导电传递 ×1 · 超导 ×1.6 并破甲 · 蒸汽 ×0.65。"]
	if t in [4,5]: return ["ice","碎冰 ×2，溅射 ×0.85 · 超导破甲 · 融化 ×3.5。"]
	if k in [92,93,99,100,103,121,124]: return []
	if k in [13,44,123,126]: return ["shield","护盾：每点抵消 1 点伤害，波内无上限，每波重新结算。"]
	if k in [55,102,104,109]: return ["coin","下次补货折扣 %s%% · 超过 35%% 递减，最高 80%%。" % str(shop_discount()).trim_suffix(".0")]
	if k in [36,95]: return ["coin","收获提高零件兑换收益。每 8 零件基础兑换 1 金。"]
	if k==28: return ["fire","速合：配方材料各占熔炉 1 格即可立即锻造，包内成品 +15% 伤害。"]
	if k==120: return ["shield","每点护盾抵消 1 点伤害，新一波重新结算。"]
	if bag(k): return ["bag","跨包叠加：物品占到 1 格即可生效，同时横跨多个皮包可叠加。"]
	return []

func shop_discount() -> float:
	var raw=15*(count_gear(55)+count_gear(102)+count_gear(104))+20*count_gear(109)
	return minf(80.0,scaled_bonus(raw,35.0))

func inflation_mult():
	var base_m=1.0+max(0,wave-1)*0.14+max(0,wave-5)*0.04
	if hero_id==3: base_m*=1.10
	return base_m*(1.0-shop_discount()*0.01)

func shop_price(k):
	return max(1,roundi(COST[k]*inflation_mult()))

func reroll_price():
	if hero_id==0 and roll==0: return 0
	var base_r=1+wave/3+roll*(1+wave/4)
	if hero_id==3: base_r=max(1,base_r-1)
	return base_r

func create(k,pos=POCKET,cost=0):
	next_id+=1
	return {id=next_id,k=k,pos=pos,rot=0,cost=cost,lock=false,used=false}

const ATLAS_IDS=[0,1,2,3,4,5,6,7,30,31,32,33,14,24,26,27]
const ELITE_IDS=[16,17,18,19,20,21,22,23,38,39,40,41,42,25,28,29]
const MASKS=["111/010","11","101/111","11/01","111/010/010","111","10/11","111/100","110/011","11","1111","11/11","10/11","11","1111","11/11"]
var outlines={}

func silhouette(k):
	var b=base(k)
	var i=ATLAS_IDS.find(b)
	if i!=-1: return MASKS[i]
	match b:
		13,25,48,123: return "11/11"
		121: return "11"
		122: return "111"
		28: return "1111/1111/1111"
		29: return "1111/1111/1111"
		43: return "111/010"
		44: return "101/111"
		45: return "11/11"
		46: return "111"
		47: return "111/100"
	return "1"

func bounds(k,r=0):
	var rows=silhouette(k).split("/")
	var size=Vector2i(rows[0].length(),rows.size())
	return size if r%2==0 else Vector2i(size.y,size.x)

func shape(k,r=0):
	var key=k*4+r
	if outlines.has(key): return outlines[key]
	var rows=silhouette(k).split("/")
	var a=[]
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x]=="1": a.append(Vector2i(x,y))
	for j in r:
		var h=bounds(k,j).y-1
		for i in a.size(): a[i]=Vector2i(h-a[i].y,a[i].x)
	outlines[key]=a
	return a

func cells(o):
	var a=shape(o.k,o.rot).duplicate()
	for i in a.size(): a[i]+=o.pos
	return a

func active(bags=false):
	return items.filter(func(o):return o.pos!=POCKET and bag(o.k)==bags)

func at(p,bags=false):
	for o in active(bags):
		if p in cells(o): return o
	return null

func fits(obj,p,r):
	var bags=bag(obj.k)
	for c in shape(obj.k,r):
		var t=p+c
		if not BOARD.has_point(t): return false
		var other=at(t,bags)
		if other and other.id!=obj.id: return false
		if not bags and not at(t,true): return false
	return true

const BAG_TARGETS={24:"武器",25:"配件",26:"武器",27:"投射",28:"成品",29:"武器",43:"武器",44:"武器",45:"近战",120:"空袋"}
func bag_targets(b,occupied,tag=""):
	if tag=="": tag=BAG_TARGETS[b.k]
	var members={}
	for p in cells(b):
		var a=occupied.get(p)
		if a and star_kind(a.k,tag): members[a.id]=a
	return members

func bags_for(o):
	var under=[]
	for c in cells(o):
		var b=at(c,true)
		if b and b not in under and star_kind(o.k,BAG_TARGETS[b.k]): under.append(b)
	return under

const STAR_RULES={
	0:[[[[0,1],[2,1]],"配件","自身","伤害",8,1],[[[1,-1],[1,2]],"火墙","触发","追击",1,1,"火墙出现时，自身立刻追射一次"]],
	1:[[[[-1,0],[2,0],[0,-1],[1,-1]],"火弹","触发","加速",5,1,"可穿火武器每攻 5 次，火墙冷却 -0.7秒"],[[[2,1]],"配件","自身","墙长",15,1]],
	2:[[[[1,0],[1,-1]],"配件","自身","伤害",15,1],[[[3,0],[1,2]],"水洼","触发","追击",1,1,"水洼生成时，自身立刻追加电击"]],
	3:[[[[0,1],[-1,0],[2,1]],"电击","触发","加速",3,1,"雷电武器每攻 3 次，喷壶冷却 -0.7秒"],[[[0,-1]],"配件","自身","水域",12,1]],
	4:[[[[0,1],[2,1],[0,2],[2,2]],"配件","自身","伤害",8,1],[[[-1,0],[1,-1]],"冰针","触发","就绪",1,1,"霜针冻住敌人时，自身立刻就绪"]],
	5:[[[[1,1]],"重锤","触发","加速",1,1,"重锤每次挥击，自身冷却 -0.7秒"]],
	6:[[[[1,0],[0,2],[2,1]],"配件","自身","攻速",9,1],[[[2,-1]],"火墙","触发","追击",1,1,"火墙出现时，自身立刻追击"]],
	7:[[[[1,1],[2,1]],"配件","自身","伤害",12,1],[[[3,0],[1,-1]],"火墙","触发","追击",1,1,"火墙出现时，自身立刻追射"]],
	8:[[[[-1,0],[1,0]],"武器","目标","攻速",30,1]],
	9:[[[[0,-1],[0,1]],"直击","目标","伤害",20,1]],
	10:[[[[1,0]],"武器","目标","射程",35,1,"武器射程 +35%，4 格外直伤 +30%"]],
	11:[[[[0,-1],[0,1]],"地面","目标","范围",35,1]],
	12:[[[[1,0]],"直击","目标","首击",7,1]],
	13:[[[[-1,0],[0,-1],[1,2],[2,1]],"近战","触发","护盾",4,1,"近战每攻 4 次，获得 2 点护盾"]],
	14:[[[[1,0]],"近战","触发","吸取",3,1,"近战每攻 3 次，吸附附近零件"]],
	15:[[[[0,-1]],"防具","角色","生命",5,1]],
	30:[[[[2,0],[0,1]],"配件","自身","伤害",12,1],[[[-1,0],[3,1]],"火墙","触发","追击",1,1,"火墙出现时，额外投掷引爆一次"]],
	31:[[[[0,-1]],"近战","自身","攻速",18,1]],
	32:[[[[0,1],[1,-1],[2,1]],"配件","自身","伤害",9,1],[[[-1,0],[4,0]],"电击","触发","追击",3,1,"雷电每攻 3 次，自身立刻追击"]],
	33:[[[[0,-1],[2,0],[1,2],[-1,1]],"近战","自身","射程",12,1]],
	34:[[[[-2,0],[2,0]],"投射","目标","射程",18,1]],
	35:[[[[1,-1]],"近战","触发","回复",4,1,"近战每攻 4 次，回复 1 点生命"]],
	36:[[[[0,-1]],"配件","角色","收获",12,1]],
	37:[[[[-1,1],[1,-1]],"成品","目标","攻速",20,1]],
	46:[[[[0,-1],[2,-1]],"配件","自身","攻速",10,1],[[[0,1],[2,1]],"秘法","自身","伤害",14,1]],
	47:[[[[1,1],[2,1]],"配件","自身","伤害",14,1],[[[0,-1],[2,-1]],"爆破","自身","攻速",12,1]],
	48:[[[[-1,0],[2,0],[0,-1],[1,2]],"防具","自身","伤害",14,1],[[[0,2]],"近战","触发","尖刺",6,1,"近战每攻 6 次，获得 1 层尖刺"]],
	49:[[[[-1,0]],"武器","自身","攻速",18,1]],
	51:[[[[-1,0],[1,0]],"武器","触发","狂热",7,1,"武器每攻 7 次，获得 1 层狂热"]],
	52:[[[[0,-1]],"武器","触发","剧毒",2,1,"武器每攻 2 次，施加 2 层剧毒"]],
	53:[[[[-1,0],[1,0]],"近战","触发","尖刺",6,1,"近战每攻 6 次，获得 1 层尖刺"]],
	54:[[[[1,0]],"武器","触发","充能",4,1,"武器每攻 4 次，获得 1 层充能"]],
	92:[[[[-1,0],[1,0]],"武器","目标","攻速",30,1],[[[0,-1],[0,1]],"直击","目标","伤害",22,1]],
	93:[[[[-1,-1],[1,-1],[-1,1],[1,1]],"近战","触发","回复",5,1,"近战每攻 5 次，回复 1 点生命"]],
	94:[[[[0,-1]],"武器","触发","充能",4,1,"武器每攻 4 次，获得 1 层充能"],[[[1,0]],"武器","触发","狂热",4,1,"武器每攻 4 次，获得 1 层狂热"]],
	95:[[[[-1,0],[1,0]],"武器","角色","收获",25,2]],
	96:[[[[1,0],[2,0]],"投射","目标","射程",35,1,"投射射程 +35%，4 格外直伤 +30%"],[[[-1,0],[-1,1]],"投射","目标","攻速",30,1]],
	97:[[[[0,-1],[0,1],[-1,-1],[1,1]],"地面","目标","范围",45,1]],
	98:[[[[1,0],[1,-1]],"直击","目标","首击",9,1],[[[-1,0]],"近战","目标","伤害",25,1]],
	99:[[[[-1,0],[0,-1],[1,2],[2,1]],"近战","触发","护盾",4,1,"近战每攻 4 次，获得 2 盾"]],
	100:[[[[-1,-1]],"近战","触发","吸取",2,1,"近战每攻 2 次，吸附附近零件"]],
	101:[[[[-1,-1],[1,-1],[-1,1],[1,1]],"近战","触发","回复",5,1,"近战每攻 5 次，回复 1 生命"]],
	102:[[[[-1,0],[1,0]],"配件","角色","金币",2,2]],
	103:[[[[-1,1],[1,-1],[0,-2]],"成品","目标","攻速",25,1]],
	105:[[[[-1,-1],[1,-1],[-1,1],[1,1]],"武器","触发","狂热",6,1,"武器每攻 6 次，叠 1 层狂热"]],
	106:[[[[-1,0]],"地面","目标","范围",25,1],[[[0,1],[0,-1]],"投射","触发","剧毒",2,1,"投射每攻 2 次，施加 2 层剧毒"]],
	107:[[[[1,0],[-1,0]],"近战","目标","首击",7,1],[[[0,1],[0,-1]],"近战","触发","尖刺",4,1,"近战每攻 4 次，获得 1 层尖刺"]],
	108:[[[[0,1],[0,-1]],"电击","目标","伤害",32,1],[[[-1,0]],"武器","触发","充能",6,1,"武器每攻 6 次，获得 1 层充能"]],
	110:[[[[-1,0],[1,0],[-1,-1],[1,1]],"近战","触发","剧毒",2,1,"近战每攻 2 次，施加 2 层剧毒"]],
	111:[[[[1,0],[-1,0],[0,1],[0,-1]],"投射","触发","狂热",5,1,"投射每攻 5 次，获得 1 层狂热"]],
	121:[[[[0,-1],[1,-1]],"武器","目标","攻速",28,1],[[[0,1],[1,1]],"投射","联动","上弦",3,1,"投射每攻 3 次，★武器冷却 -0.4 秒"]],
	122:[[[[0,-1],[2,-1],[1,1]],"电击","目标","伤害",32,1]],
	123:[[[[-1,0],[0,-1],[1,2],[2,1]],"近战","触发","护盾",5,1,"近战每攻 5 次，获得 2 护盾"]],
	124:[[[[0,-1],[1,-1]],"武器","目标","攻速",40,1],[[[0,1],[1,1]],"投射","联动","上弦",2,1,"投射每攻 2 次，★武器冷却 -0.4 秒"]],
	125:[[[[0,-1],[2,-1],[1,1]],"电击","目标","伤害",40,1],[[[-1,0],[3,0]],"武器","触发","充能",5,1,"武器每攻 5 次，获得 1 充能"]],
	126:[[[[-1,0],[0,-1],[1,2],[2,1]],"近战","触发","护盾",3,1,"近战每攻 3 次，获得 2 护盾"]],
	127:[[[[1,0],[-1,1],[1,2]],"近战","触发","狂热",4,1,"近战每攻 4 次，获得 1 狂热"]]
}

func star_kind(k,tag):
	var type=base(k)
	match tag:
		"武器": return weapon(k)
		"直击": return weapon(k) and type!=1
		"配件": return not weapon(k) and not bag(k)
		"近战": return type in [4,31,33,48]
		"防具": return k in [13,14,35,48,53,59,73,93,99,100,101,107,117,123,126,127]
		"投射": return type in [0,5,6,7,46]
		"火弹": return type in [0,6,7]
		"地面": return type in [1,3]
		"火墙": return type==1
		"水洼": return type==3
		"电击": return type==2 or k in [23,58,62,76]
		"重锤": return type==4
		"冰针": return type==5
		"成品": return k in PRODUCT and weapon(k)
		"秘法": return "秘法" in item_tags(k)
		"爆破": return "爆破" in item_tags(k)
	return false

func star_slots(o,rule):
	var points=[]
	for coord in rule[0]:
		var p=Vector2i(coord[0],coord[1])
		for turn in o.rot:
			p=Vector2i(bounds(o.k,turn).y-1-p.y,p.x)
		points.append(o.pos+p)
	return points

func star_rows(o,occupied):
	var out=[]
	for rule in STAR_RULES.get(o.k,STAR_RULES.get(base(o.k),[])):
		var targets={}
		var points=star_slots(o,rule)
		var matches=[]
		for p in points:
			var other=occupied.get(p)
			if other and other.id!=o.id and not targets.has(other.id) and star_kind(other.k,rule[1]):
				targets[other.id]=other
				matches.append(p)
		var ready=targets.size()>=rule[5]
		if rule[2]=="联动": ready=ready and out[0].ready
		out.append({rule=rule,points=points,matches=matches,targets=targets,ready=ready})
	return out

func board_map():
	var map={}
	for o in active():
		for p in cells(o): map[p]=o
	return map

func add_stat(result,id,key,amount):
	if not result.has(id): result[id]={}
	result[id][key]=result[id].get(key,0)+amount

func constellation(events=null):
	var occupied=board_map()
	var result={0:{}}
	if hero_id==1:
		var covered={}
		for b in active(true):
			for id in bag_targets(b,occupied,"武器"): covered[id]=covered.get(id,0)+1
		for id in covered:
			if covered[id]<=1: continue
			add_stat(result,id,"跨包",covered[id]-1)
			add_stat(result,id,"伤害",12*mini(3,covered[id]-1))
	for source in active():
		var rows=star_rows(source,occupied)
		for row in rows:
			if not row.ready: continue
			var rule=row.rule
			var recipients=row.targets.keys()
			var amount=rule[4]
			if rule[2] in ["触发","联动"]:
				if events!=null:
					var to=rows[0].targets.keys() if rule[2]=="联动" else [source.id]
					events.append({k=source.k,kind=rule[3],every=amount,from_ids=recipients,to_ids=to,count=0})
				continue
			if rule[2]=="自身":
				recipients=[source.id]
				amount*=row.targets.size()
			elif rule[2]=="角色":
				recipients=[0]
			for id in recipients:
				# star_rows already counts a multi-cell target once per source and rule.
				add_stat(result,id,rule[3],amount)
				if source.k in [10,96] and rule[3]=="射程": add_stat(result,id,"远射",30)
	for b in active(true):
		if b.k==120: add_stat(result,0,"开场护盾",3)
		var members=bag_targets(b,occupied)
		if not members: continue
		for id in members:
			match b.k:
				24: add_stat(result,id,"攻速",14)
				25: add_stat(result,0,"生命",2)
				26:
					add_stat(result,id,"射程",20)
					if base(members[id].k) in [0,5,7,46]: add_stat(result,id,"穿透",1)
				28: add_stat(result,id,"伤害",15)
				29: add_stat(result,0,"生命",1)
		if events==null: continue
		if b.k==27:
			for id in members:
				events.append({k=b.k,kind="补射",every=4,from_ids=[id],to_ids=[id],count=0})
		if b.k in [43,44,45]:
			var spec={43:["齐射",4],44:["护盾",5],45:["汲取",4]}[b.k]
			events.append({k=b.k,kind=spec[0],every=spec[1],from_ids=members.keys(),to_ids=members.keys(),count=0})
	return result

# Percentage points. Sum every source before applying the curve once.
func scaled_bonus(raw: float,band: float) -> float:
	if raw<=band: return raw
	if raw<=2.0*band: return band+(raw-band)*0.75
	return 1.75*band+(raw-2.0*band)*0.50

func effective_speed(raw: float) -> float:
	return scaled_bonus(raw,100.0)

const MOVE_BAND=45.0
const CRIT_CAP=100

func hero_stats(links=null):
	if links==null: links=constellation()
	var counts=PackedInt32Array()
	counts.resize(NAMES.size())
	for o in active(): counts[o.k]+=1
	var shields=counts[13]
	var boots=counts[14]
	var watch_speed=10*counts[37]+15*counts[103]+12*counts[109]
	var magnets=counts[34]+1.5*counts[97]+2*counts[100]
	var extra_enemies=0
	var extra_health=0
	for k in EXTRA_ENEMIES: extra_enemies+=EXTRA_ENEMIES[k]*counts[k]
	for k in EXTRA_HEALTH: extra_health+=EXTRA_HEALTH[k]*counts[k]
	var thorn_armors=counts[53]+counts[73]+counts[101]+counts[107]
	var crafted_n=mini(6,tally.get("crafted",0))

	var base_hp=26 if hero_id in [1,5] else 30
	var max_hp=base_hp+links[0].get("生命",0)+upgrade_totals[Upgrade.HP]+7*shields+9*counts[93]+14*counts[99]+13*counts[123]+20*counts[126]+(2*crafted_n if hero_id==4 else 0)

	var dmg_pct=upgrade_totals[Upgrade.DAMAGE]+(10 if hero_id==0 else 0)+(4*crafted_n if hero_id==4 else 0)
	var spd_pct=watch_speed+upgrade_totals[Upgrade.SPEED]
	if hero_id==1: spd_pct+=mini(24,3*active(true).size())

	var raw_move=upgrade_totals[Upgrade.MOVE]+10*boots+12*counts[100]+14*counts[127]+8*(counts[71]+counts[84])
	var pickup=1.5+magnets
	var crit_pct=min(CRIT_CAP,upgrade_totals[Upgrade.CRIT]+6*counts[36]+8*counts[111]+(10+mini(20,gold/2) if hero_id==5 else 0))
	var harvest=upgrade_totals[Upgrade.HARVEST]+links[0].get("收获",0)
	var bonus_gold=links[0].get("金币",0)+3*(counts[50]+counts[95])+5*counts[104]+2*counts[68]+(4 if hero_id==5 else 0)
	var armor=upgrade_totals[Upgrade.ARMOR]+thorn_armors+2*(counts[123]+counts[126])+(1 if hero_id==2 else 0)
	return {opening_shield=links[0].get("开场护盾",0)+(4 if hero_id==2 else 0)+4*counts[126],hp=max_hp,dmg=dmg_pct,raw_spd=spd_pct,spd=effective_speed(spd_pct),raw_move=raw_move,move=scaled_bonus(raw_move,MOVE_BAND),pickup=pickup,crit=crit_pct,harvest=harvest,bonus_gold=bonus_gold,extra_enemies=extra_enemies,extra_health=extra_health,armor=armor}

func stats(o,links=null):
	if links==null: links=constellation()
	var f=links.get(o.id,{})
	var k=o.k
	var hs=hero_stats(links)
	var tags_k=item_tags(k)

	var raw_spd=hs.raw_spd+f.get("攻速",0)
	if hero_id==3 and ("投射" in tags_k or "爆破" in tags_k): raw_spd+=12
	var spd=effective_speed(raw_spd)
	var raw_reach=f.get("射程",0)-(12 if hero_id==2 else 0)
	var reach=scaled_bonus(raw_reach,60.0)
	var raw_area=f.get("范围",0)+f.get("墙长",0)+f.get("水域",0)
	var area=scaled_bonus(raw_area,65.0)
	var dmg_bonus=hs.dmg*0.01+(f.get("伤害",0)+f.get("直伤",0))*0.01
	if k==68: dmg_bonus+=mini(6,gold/5)*0.05
	var extra_pierce=f.get("穿透",0)
	return {id=o.id,k=k,far_bonus=f.get("远射",0),pierce=extra_pierce,base=base(k),power=base_power(k)*(1.0+dmg_bonus),raw_spd=raw_spd,spd=spd,cd=CD[k]/(1.0+spd*0.01),reach=RANGE[k]*maxf(0.65,1.0+reach*0.01),raw_reach=raw_reach,reach_pct=reach,area=1.0+area*0.01,raw_area=raw_area,area_pct=area,nail=f.get("首击",0),wait=0.0,dmg=0.0,aim=Vector2.RIGHT,kick=0.0}

func recipe_tag(k):
	var ingredients=PAIRS[PRODUCT.find(k)]
	if not weapon(ingredients[0]): return "双配件"
	if weapon(ingredients[1]): return "双武器"
	return ["","一锻","二锻","三锻"][forge_depth(k)]

func pairs():
	var out=[]
	var occupied=board_map()
	var furnaces=active(true).filter(func(b):return b.k==28 and not b.used)
	for w in active():
		if w.lock: continue
		var adjacent={}
		var wcs=cells(w)
		for p in wcs:
			for delta in [Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN]:
				var other=occupied.get(p+delta)
				if other and other.id!=w.id and not other.lock: adjacent[other.id]=other
		for a in adjacent.values():
			var n=PAIRS.find([w.k,a.k])
			if n<0: continue
			var furnace=null
			for b in furnaces:
				var bcs=cells(b)
				if wcs.any(func(c):return c in bcs) and cells(a).any(func(c):return c in bcs):
					furnace=b
					break
			out.append({w=w,a=a,k=PRODUCT[n],key=[w.id,a.id],depth=forge_depth(PRODUCT[n]),oven=furnace,alchemy=hero_id==4 and not alchemy_used})
	return out

# A shop preview looks up both recipe directions, without moving or buying the item.
func backpack_matches(k):
	var matches=[]
	var gear=active()
	for i in PAIRS.size():
		var pair=PAIRS[i]
		if k not in pair: continue
		var mate=pair[1-pair.find(k)]
		var copies=gear.filter(func(o):return o.k==mate)
		if not copies: continue
		var available=copies.filter(func(o):return not o.lock).size()
		matches.append({mate=mate,product=PRODUCT[i],copies=copies,available=available})
	matches.sort_custom(func(a,b):return a.available>0 and b.available==0)
	return matches

func planned(all=null):
	if all==null: all=pairs()
	var chosen=[]
	var used={}
	for key in picked:
		for t in all:
			if t.key==key and not used.has(t.w.id) and not used.has(t.a.id):
				chosen.append(t)
				used[t.w.id]=true
				used[t.a.id]=true
	# Prefer materials with fewer alternatives, then deeper recipes, then board order.
	var remaining=all.filter(func(t):return not used.has(t.w.id) and not used.has(t.a.id))
	while remaining:
		var degree={}
		for t in remaining:
			for id in t.key: degree[id]=degree.get(id,0)+1
		var best=null
		var best_score=[]
		for t in remaining:
			var a=degree[t.w.id]
			var b=degree[t.a.id]
			var score=[mini(a,b),a+b,-t.depth,t.w.pos.y,t.w.pos.x,t.a.pos.y,t.a.pos.x]
			if best==null or score<best_score:
				best=t
				best_score=score
		chosen.append(best)
		remaining=remaining.filter(func(t):return best.w.id not in t.key and best.a.id not in t.key)
	return chosen

func combine(t):
	t.w.k=t.k
	t.w.cost+=t.a.cost
	items.erase(t.a)
	if state=="shop":
		if t.alchemy: alchemy_used=true
		elif t.oven: t.oven.used=true
	picked=picked.filter(func(key):return t.a.id not in key and t.w.id not in key)
	history.clear()

func forge_ready(t):
	return t.alchemy or t.oven!=null

func possible(k):
	var space=shape(k).size()
	for o in active(true): space+=shape(o.k).size()
	return space<=BOARD.get_area()

func refill():
	var avail_bags=SHOP_BAGS.filter(func(id):return possible(id))
	var bag_chance=0.22 if wave<=3 else 0.16
	for i in 5:
		if offers[i] and offers[i].held: continue
		var pool=[]
		if avail_bags and randf()<bag_chance:
			pool=avail_bags
		elif randf()<0.52:
			pool=SHOP_WEAPONS
		else:
			pool=SHOP_ACCESSORIES
		var k=pick_stock(pool)
		var full_price=shop_price(k)
		var on_sale=randf()<0.12
		offers[i]={k=k,price=ceili(full_price*0.5) if on_sale else full_price,base_price=full_price,held=false}

func diff_info():
	return DIFFS[clampi(diff,0,DIFFS.size()-1)]

func fresh(k,h=0,d=0):
	start=k
	hero_id=clampi(h,0,HEROES.size()-1)
	diff=clampi(d,0,DIFFS.size()-1)
	wave=0
	lvl=0
	xp=0
	gold=6 if hero_id==4 else 0
	missed=0
	gold_credit=0
	next_id=0
	upgrades=[0,0,0,0,0,0,0]
	upgrade_totals=[0,0,0,0,0,0,0]
	offers=[null,null,null,null,null]
	items=[create(29,START_POS),create(k,START_POS)]
	if hero_id==1: items.append(create(24,START_POS+Vector2i(0,3)))
	picked=[]
	alchemy_used=false
	crate_queue=[]
	tally={kills=0,dmg=0.0,fire=0,arc=0,ice=0,steam=0,super_c=0,melt=0,crafted=0}
	report=[]
	options=[]
	option_grades=[0,0,0]
	up_rerolls=0
	history.clear()

