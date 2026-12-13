extends Control
const INK=Color("0a1c30")
const PANEL=Color("091b2ff3")
const SOFT=Color("20364c")
const LIGHT=Color("eff8ff")
const MUTED=Color("afc8dc")
const AQUA=Color("50edd5")
const AMBER=Color("ffcc5b")
const RED=Color("ff805e")
var font=ThemeDB.fallback_font
var bold=FontVariation.new()
var zones={}
var g
var w
var h

func _ready():
	g=get_parent()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bold.base_font=font
	bold.variation_embolden=.65

func hit(point):
	for id in zones:
		if zones[id].has_point(point):return id
	return ""

func rect(x,y,b,d,col,r=14):
	var style=StyleBoxFlat.new()
	style.bg_color=col
	style.set_corner_radius_all(r)
	draw_style_box(style,Rect2(x,y,b,d))

func txt(x,y,s,px=18,col=LIGHT,b=0,strong=false):
	draw_string(bold if strong else font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER if b else HORIZONTAL_ALIGNMENT_LEFT,b if b else -1,px,col)

func btn(id,x,y,b,d,s,active=false,px=18,col=SOFT):
	zones[id]=Rect2(x,y,b,d)
	var lit=active or g.down(id)
	rect(x,y,b,d,AQUA if lit else col,12)
	txt(x,y+d*.5+px*.35,s,px,INK if lit else LIGHT,b,true)

func bus_icon(x,y):
	rect(x,y,56,56,AQUA,16)
	rect(x+13,y+10,30,33,INK,6)
	rect(x+16,y+17,24,12,AQUA,2)
	rect(x+23,y+13,10,2,AQUA,1)
	for i in [19,37]:
		rect(x+i-3,y+40,6,6,INK,2)
		draw_circle(Vector2(x+i,y+35),2.5,AQUA)

func _draw():
	if not g:return
	w=size.x
	h=size.y
	zones.clear()
	if g.help:
		guide()
	elif g.depot:
		depot()
	else:
		driving()

func sky_buttons(x,y):
	btn("time",x,y,93,46,g.climate.stamp(),false,18,PANEL)
	btn("weather",x+99,y,134,46,g.climate.TYPES[g.climate.kind],false,17,PANEL)

func depot():
	sky_buttons(w-339,33)
	txt(32,h-11,"© OpenStreetMap contributors  ·  ODbL  ·  openstreetmap.org/copyright",13,LIGHT)
	rect(28,24,363,84,PANEL,20)
	bus_icon(42,38)
	txt(114,61,"Невский маршрут",25,LIGHT,0,true)
	txt(115,86,"САНКТ-ПЕТЕРБУРГ   /   ПАРК № 1",14,AQUA)
	btn("help",w-90,26,60,60,"?",false,25,PANEL)
	var x=(w-1056)/2
	var y=h-148
	rect(x,y,1056,118,PANEL,23)
	btn("prev",x+17,y+20,63,78,"‹",false,40)
	btn("next",x+395,y+20,63,78,"›",false,40)
	txt(x+103,y+39,"АВТОБУС    0%d  /  03"%(g.model+1),15,AQUA,0,true)
	txt(x+102,y+81,g.MODELS[g.model],31,LIGHT,0,true)
	for j in 3:
		var u=x+489+j*105
		txt(u,y+44,["ДЛИНА","ДВЕРИ","БОРТ"][j],14,MUTED)
		txt(u,y+79,[[ "12 м","8,9 м","18,75 м"][g.model],str(g.doors.size()),g.NUMBERS[g.model]][j],21,LIGHT,0,true)
	btn("start",x+810,y+19,226,80,"На линию   →",true,23)

func driving():
	sky_buttons(w-352,87)
	var mob=g.mobile
	rect(20,18,354,84,PANEL,16)
	rect(32,31,64,58,AMBER,12)
	txt(32,70,"27",30,INK,64,true)
	txt(110,52,"Рейс завершён" if g.finished else g.NAMES[g.next],17,LIGHT,0,true)
	txt(110,81,"%d м    •    Остановок  %d"%[g.distance,g.served],16,AQUA)
	var point=Vector2(345,60)
	var dir=Vector2.UP.rotated(g.route_arrow)
	draw_colored_polygon([point+dir*16,point-dir.rotated(.65)*13,point-dir*4,point-dir.rotated(-.65)*13],AQUA)
	btn("cam",w-305,18,154,58,"◉  "+g.camera_names[g.view],false,18,PANEL)
	btn("bus",w-142,18,65,58,"Парк",false,15,PANEL)
	btn("help",w-69,18,51,58,"?",false,21,PANEL)
	if mob:
		for i in 5:
			btn(["engine","lights","wipe","hood","reset"][i],w-116,146+58*i,98,51,["Мотор","Свет","Щётки","Капот","Сброс"][i],[g.engine,g.lamps.visible,g.wipe,g.hatch,false][i],16,PANEL)
		for i in 4:
			btn(["left","hazard","right","horn"][i],20,122+60*i,76,53,["←","△","→","Гудок"][i],[g.turn==-1,g.turn==2,g.turn==1,false][i],19,PANEL)
		btn("west",20,h-164,119,134,"←",false,43,PANEL)
		btn("east",148,h-164,119,134,"→",false,43,PANEL)
		btn("brake",w-263,h-185,117,155,"ТОРМОЗ",false,18,Color("782f31ee"))
		btn("gas",w-136,h-211,116,181,"ГАЗ",false,20,Color("116b69ee"))
	var x=w/2-339 if mob else 20
	var y=h-107
	if g.view==1 and not mob:
		for i in 2:
			var mx=21 if i==0 else w-137
			rect(mx,124,116,223,PANEL,11)
			var tex=g.mirrors[i][0].get_texture()
			draw_texture_rect(tex,Rect2(mx+5,130,-106,211),false)
		rect(21,357,116,47,PANEL)
		txt(21,388,"F1   Помощь",16,LIGHT,116,true)
		y=h+10
	rect(x,y,678,88,PANEL,18)
	txt(x+12,y+54,"%02d"%roundi(abs(g.speed)*3.6),39,LIGHT,83,true)
	txt(x+12,y+74,"км/ч",14,MUTED,83)
	btn("gear",x+102,y+12,69,64,g.transmission(),true,23)
	btn("park",x+181,y+12,102,64,"Ручник",g.park,17)
	btn("all",x+293,y+12,100,64,"Двери",g.opened.has(true),17)
	for i in g.doors.size():
		btn(str(i+1),x+403+i*65,y+12,58,64,str(i+1),g.opened[i],20)
	if not mob:
		rect(w-497,y,477,88,PANEL)
		txt(w-479,y+34,"W A S D   Ход     C   Вид     R   D / R     O   Двери",17,LIGHT)
		txt(w-479,y+65,"Пробел   Ручник      H   Капот      F1   Управление",17,MUTED)
	var msg=""
	var col=AMBER
	if g.timer>0:msg=g.msg
	elif g.hatch:msg="Открыт моторный люк"
	elif not g.engine:msg="Нажмите «Мотор»" if mob else "Двигатель выключен  •  I"
	elif g.dwell>0:
		msg="Посадка   %d %%"%int(g.dwell*40)
		col=AQUA
	elif g.locked():msg="Закройте моторный люк" if abs(g.hood.rotation.x)>.01 else "Закройте двери"
	elif g.finished:msg="Рейс завершён  •  Вернитесь в парк"
	elif g.park:msg="Стояночный тормоз  •  Пробел" if not mob else "Отпустите ручник"
	elif g.distance<9 and abs(g.speed)<.04:msg="Откройте двери для посадки"
	elif g.turn:msg={1:"Поворот направо",-1:"Поворот налево",2:"Аварийная сигнализация"}[g.turn]
	if msg:
		rect(w/2-205,23,410,52,PANEL)
		txt(w/2-205,57,msg,18,col,410,true)

func guide():
	rect(0,0,w,h,Color("021122a6"),0)
	var x=w/2-475
	var y=h/2-303
	rect(x,y,950,606,PANEL,24)
	txt(x+37,y+61,"Управление",31,AQUA,0,true)
	btn("help",x+755,y+21,165,57,"Продолжить",true)
	var items=[["W / S","Газ / тормоз"],["A / D","Поворот руля"],["Пробел","Ручной тормоз"],["R","Передача D ↔ R"],["I","Пуск / остановка"],["C","Сменить камеру"],["Мышь","Вращение / зум"],["F","Клаксон"],["O / 1–4","Все двери / по одной"],["H","Моторный люк"],["Z / X / Q","Поворотники / аварийка"],["L / V","Свет / дворники"],["B","Вернуться в парк"],["T","Сброс маршрута"],["M","Сенсорные кнопки"],["F1","Справка и пауза"]]
	for i in 16:
		var u=x+39+448*(i/8)
		var v=y+122+i%8*44
		txt(u,v,items[i][0],18,AMBER,0,true)
		txt(u+123,v,items[i][1],18)
	txt(x+39,y+491,"По Невскому от площади Александра Невского до Адмиралтейской.",19,AQUA)
	txt(x+39,y+528,"У павильона остановитесь у жёлтой разметки и откройте двери на 3 секунды.",18)
	txt(x+39,y+565,"Y или часы — сдвиг на 4 ч. P или погода — смена погоды. Для обзора тяните экран.",18)
