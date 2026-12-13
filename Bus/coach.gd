extends "res://city.gd"
const MODELS=["Volgabus 5270","Volgabus 4298","МАЗ 215"]
const NUMBERS=["6534","6694","1447"]
const LENGTH=[12.,8.9,18.75]
const BASE=[5.95,4.55,5.9]
var model=0
var body
var nose
var tail
var hinge
var folds=[]
var steerwheel
var wheels=[]
var doors=[]
var hood
var speed_needle
var rev_needle
var display
var brakes
var blink=[]
var lamps
var blade=[]
var base
var axle
var length_m

func build(id):
	if body: body.queue_free()
	for ar in [wheels,doors,folds,blink,blade]: ar.clear()
	model=id
	mirrors.clear()
	paint=["14b0c1","1bb1c4","50b4c3"][id]
	base=BASE[id]
	axle=base+(2.31 if id==1 else 2.7)
	length_m=LENGTH[id]
	body=pivot(self)
	nose=pivot(body,0,0,-axle)
	var split=id==2
	var end=9.95 if split else length_m
	var lines=[[1.03,5.62,10.64],[.94,4.42],[1.03,5.68]][id]
	section(nose,end,lines,[axle-base,axle])
	sign3(nose,NUMBERS[id],1.273,1.096,1.953,.093,BLACK,PI/2)
	sign3(nose,NUMBERS[id],-1.273,1.096,.395,.093,BLACK,-PI/2)
	sign3(nose,"МАЗ" if split else "VOLGABUS",1.276,2.714,2.256,.108,WHITE,PI/2)
	for side in [-1,1]:
		box(nose,"a9323e",side*1.275,.926,3.54,.012,.213,.162)
		sign3(nose,"⚓",side*1.289,.926,3.54,.093,WHITE,side*PI/2)
	cab()
	console()
	mirror(-1)
	mirror(1)
	front()
	tail=nose
	if split:
		hinge=pivot(nose,0,0,10.55)
		tail=pivot(hinge,0,0,.60)
		section(tail,7.6,[1.34,6.45],[4.32])
		for j in 17:
			var f=pivot(nose,0,0,10.55)
			folds.append(f)
			var c="929390" if j%2 else "535763"
			for side in [-1,1]:
				box(f,c,side*1.216,1.66,0,.09,2.7,.105)
			box(f,c,0,2.95,0,2.46,.13,.11)
			box(f,RUBBER,0,.38,0,2.46,.16,.11)
	var rear_z=7.6 if split else length_m
	for side in [-1,1]:
		var d=.43 if side==1 else 1.12
		box(tail,paint,1.229*side,1.811,rear_z-d/2,.095,1.95,d)
		for j in 17:
			box(tail,"336573",1.284*side,1.529+j*.047,rear_z-d/2,.015,.022,d*.81)
		box(tail,BLACK,side*1.275,.83,rear_z-d*.5,.014,.052,.125)
	rear(rear_z)
	bake()

func section(p,l,entries,axles):
	box(p,"454b53",0,.345,l/2,2.41,.2,l)
	box(p,"acb3bc",0,.446,l/2,2.42,.022,l)
	box(p,paint,0,2.94,l/2,2.51,.27,l)
	box(p,"e3e3dc",0,2.79,l/2,2.42,.06,l-.1)
	box(p,paint,0,3.15,l*.58,1.86,.24,l*.49)
	for j in 3:
		disc(p,"425864",0,3.28,l*.58+(j-1)*1.12,.91,.05)
		for k in range(-4,5): box(p,STEEL,0,3.314,l*.58+(j-1)*1.12+k*.09,.82,.02,.025)
	for side in [-1,1]:
		var cuts=[]
		for z in axles: cuts.append([z-.61,z+.61,true])
		if side==1:
			for z in entries:
				cuts.append([z-.685,z+.685,false])
				door(p,z)
		cuts.sort_custom(func(a,b):return a[0]<b[0])
		var prev=0.
		for cut in cuts+[[l,l,false]]:
			var d=cut[0]-prev
			if d>.001:
				box(p,paint,side*1.209,.756,prev+d/2,.116,1.01,d)
				box(p,BLACK,side*1.2,.26,prev+d/2,.125,.065,d)
				box(p,BLACK,side*1.27,.735,prev+.01,.008,.91,.011)
				if d>.4: box(p,"ffca50",side*1.274,.41,prev+.19,.02,.052,.125)
			if cut[2]:
				var z=cut[0]+.61
				box(p,paint,side*1.209,1.178,z,.116,.17,1.22)
				for k in 16:
					var a=(k+.5)*PI/16
					var h=.604-.57*sin(a)
					box(p,paint,side*1.209,1.098-h/2,z+.591*cos(a),.116,h,.128*sin(a))
					box(p,RUBBER,side*1.229,.51+.585*sin(a),z+.585*cos(a),.1,.062,.126,Vector3(-PI/2-a,0,0))
				wheel(p,side,z,p==nose and z<3)
			prev=cut[1]
		var start=0.
		for z in (entries if side==1 else [])+[l+.685]:
			var d=z-.685-start
			if d>.01:
				var count=ceili(d/1.82)
				box(p,BLACK,side*1.214,2.71,start+d/2,.105,.23,d)
				box(p,BLACK,side*1.214,1.25,start+d/2,.11,.08,d)
				box(p,GLASS,side*1.231,1.94,start+d/2,.018,1.34,d)
				box(p,BLACK,side*1.244,2.36,start+d/2,.04,.034,d)
				for i in count+1:
					box(p,BLACK,side*1.215,1.99,start+i*d/count,.106,1.6,.083)
			start=z+.685
		bar(p,GOLD,Vector3(side*.65,2.37,.29),Vector3(side*.65,2.37,l-.25),.037)
		box(p,"fffbd6",side*.73,2.749,l/2,.12,.02,l-.75)
		for j in range(1,int(l)):
			if p==nose and j<2: continue
			var skip=false
			for z in entries:
				if side==1 and abs(j-z)<1.02: skip=true
			if skip: continue
			if j%2==0:
				disc(p,GOLD,side*.484,1.6,j,.036,2.3)
			for k in 2:
				var x=side*(.66+k*.37)
				box(p,"293e62",x,.83,j,.354,.12,.43)
				box(p,"bbc6ca",x,1.13,j+.2,.36,.72,.084,Vector3(.105,0,0))
				box(p,"27558c",x,1.14,j+.155,.32,.61,.077,Vector3(.105,0,0))
				box(p,GOLD,x,1.52,j+.24,.25,.043,.05)
				disc(p,STEEL,x,.62,j,.052,.34)
	for z in axles: box(p,RUBBER,0,.51,z,2.31,.23,.55)

func wheel(p,side,z,front_axle):
	var swivel=pivot(p,side*1.071,.5,z)
	var w=pivot(swivel)
	wheels.append([swivel,w,front_axle,side])
	disc(w,"141820",0,0,0,1,.343,1)
	disc(w,RUBBER,side*.17,0,0,.884,.04,1)
	disc(w,STEEL,side*.19,0,0,.638,.035,1)
	disc(w,"66737d",side*.21,0,0,.549,.02,1)
	disc(w,STEEL,side*.225,0,0,.344,.033,1)
	disc(w,"495260",side*.251,0,0,.178,.044,1)
	for i in 10:
		var a=i*TAU/10
		disc(w,BLACK,side*.228,.226*sin(a),.226*cos(a),.059,.024,1)
		disc(w,WHITE,side*.252,.13*sin(a),.13*cos(a),.032,.04,1)

func door(p,z):
	var pair=[]
	doors.append(pair)
	box(p,BLACK,1.206,2.59,z,.13,.45,1.38)
	box(p,GOLD,1.214,.453,z,.14,.017,1.36)
	sign3(p,str(doors.size()),1.28,2.62,z,.14,WHITE,PI/2)
	for s in [-1,1]:
		var n=pivot(p,1.207,1.395,z+s*.34)
		n.set_meta("z",n.position.z)
		pair.append(n)
		for e in [-1,1]:
			box(n,BLACK,0,0,e*.305,.11,1.96,.07)
			box(n,BLACK,0,e*.899,0,.11,.15,.68)
		box(n,BLACK,0,.08,0,.11,.09,.66)
		box(n,GLASS,0,0,0,.021,1.79,.61)
		box(n,GOLD,-.092,-.041,s*.16,.039,1.47,.038)
		disc(n,"e65232",.025,.6,0,.174,.02,1)
		box(n,WHITE,.046,.6,0,.012,.033,.125)
		box(n,GOLD,.043,.19,s*.16,.02,.18,.13)
func front():
	var n=nose
	var compact=model==1
	var maz=model==2
	var c=BLACK if compact else paint
	box(n,paint,0,.434,.007,2.48,.382,.144)
	box(n,RUBBER,0,.258,-.042,2.39,.073,.1)
	box(n,c,0,.879,.008,2.49,.574,.152)
	box(n,BLACK,0,1.173,.006,2.51,.19,.146)
	var glass=MeshInstance3D.new()
	glass.mesh=BoxMesh.new()
	glass.scale=Vector3(2.42,1.41,.03)
	glass.position=Vector3(0,1.935,.005)
	glass_shader.shader=preload("res://windshield.gdshader")
	glass.material_override=glass_shader
	glass.cast_shadow=0
	n.add_child(glass)
	box(n,BLACK,0,2.737,.015,2.49,.313,.165)
	box(n,paint,0,2.974,.025,2.46,.17,.142)
	sign3(n,"27   НЕВСКИЙ ПР.",0,2.738,-.077,.206,"ffca50")
	sign3(n,NUMBERS[model],-.645,.951,-.09,.091,WHITE if compact else BLACK)
	sign3(n,"М А З" if maz else "Vector3 O L G A B U S",0,1.164,-.083,.059)
	box(n,WHITE,.614,.98,-.076,.346,.134,.02)
	sign3(n,"♿  +",.615,.98,-.092,.094,"154796")
	box(n,BLACK,0,.424,-.08,.599,.16,.045)
	box(n,WHITE,0,.424,-.108,.554,.123,.02)
	sign3(n,"А %s ВС  178"%NUMBERS[model].substr(1),0,.424,-.121,.064,BLACK)
	for s in [-1,1]:
		# Trim around the headlight recess and segmented bumper.
		box(n,"253849",s*.66,.552,-.081,.49,.018,.019,Vector3(0,0,s*.081))
		box(n,paint,s*.715,.39,-.092,.53,.097,.022,Vector3(0,0,s*.054))
		disc(n,BLACK,s*.399,.422,-.108,.06,.02,2)
		box(n,"314854",s*1.228,2.966,-.052,.069,.056,.026)
		box(n,"fffbd6",s*1.223,2.966,-.071,.043,.027,.02)
		if not maz:
			box(n,BLACK,s*.591,1.103,-.081,1.16,.093,.017,Vector3(0,0,s*.058))
			box(n,BLACK,s*.867,1.161,-.088,.699,.082,.021)
		else:
			box(n,STEEL,s*.903,.793,-.086,.034,.556,.019,Vector3(0,0,-s*.328))
		var flash=pivot(n)
		blink.append(flash)
		box(n,BLACK,s*1.206,1.962,0,.117,1.92,.133)
		box(n,paint,s*1.26,1.99,.01,.042,2.012,.116)
		box(n,STEEL,s*.057,.838,-.087,.049,.203,.024,Vector3(0,0,-s*.55))
		var y=.803 if maz else .702
		var ang=s*(1.12 if maz else .34)
		box(n,WHITE,s*1.022,y,-.089,.48,.188,.064,Vector3(0,0,ang))
		box(n,BLACK,s*1.022,y,-.124,.461,.148,.041,Vector3(0,0,ang))
		for j in [-1,0,1]:
			var x=s*(1.022+j*.139*cos(ang))
			var yy=y+j*.139*abs(sin(ang))
			disc(n,STEEL,x,yy,-.15,.117,.037,2)
			disc(n,"c0e0ec",x,yy,-.174,.084,.023,2)
			if j==1: disc(flash,"ffca50",x,yy,-.191,.096,.014,2)
		box(n,RUBBER,s*1.077,.411,-.075,.278,.114,.046)
		disc(n,WHITE,s*1.08,.41,-.112,.083,.045,2)
		bar(n,BLACK,Vector3(s*1.201,2.67,0),Vector3(s*1.541,2.573,-.255),.049)
		bar(n,BLACK,Vector3(s*1.541,2.573,-.255),Vector3(s*1.541,2.13,-.31),.039)
		box(n,RUBBER,s*1.54,2.109,-.319,.248,.497,.13)
		box(n,"7d9bb2",s*1.54,2.109,-.246,.212,.445,.023)
		box(n,BLACK,s*1.54,2.017,-.231,.222,.019,.013)
		var b=pivot(n,s*.538,1.205,-.102)
		blade.append(b)
		bar(b,BLACK,Vector3.ZERO,Vector3(.334,.181,0),.023)
		box(b,BLACK,.181,.177,0,.902,.033,.026,Vector3(0,0,.057))
	lamps=pivot(n)
	for s in [-1,1]:
		disc(lamps,"fffbd6",s*1.022,.803 if maz else .702,-.193,.1,.015,2)
		var light=SpotLight3D.new()
		lamps.add_child(light)
		light.position=Vector3(s, .81,-.22)
		light.rotation.x=-.14
		light.spot_range=32
		light.spot_angle=28
		light.light_energy=6
	lamps.hide()

func rear(l):
	var p=pivot(tail,0,0,l)
	box(p,paint,0,2.575,0,2.5,.51,.1)
	for j in 7: box(p,"326374",0,2.46+j*.055,.064,1.9,.024,.026)
	sign3(p,NUMBERS[model],.84,1.87,.063,.137,WHITE,0)
	box(p,BLACK,0,1.93,0,2.48,1,.08)
	sign3(p,"27",0,2.183,.05,.255,"ffca50",0)
	box(p,paint,0,.355,0,2.5,.24,.13)
	brakes=pivot(p)
	for s in [-1,1]:
		box(p,paint,s*1.111,1,0,.287,1.076,.135)
		box(p,BLACK,s*1.114,.95,.084,.2,.763,.065)
		for j in 3:
			disc(p,["a81626","c63323","ffa620"][j],s*1.111,.731+j*.21,.119,.149,.04,2)
		disc(brakes,"ff4813",s*1.111,.731,.154,.15,.034,2)
		disc(blink[0 if s<0 else 1],"ffca50",s*1.111,1.151,length_m+.155,.148,.037,2)
	box(p,BLACK,0,.965,-.396,1.98,1.09,.49)
	box(p,"506271",-.2,1,-.152,1.01,.52,.21)
	for i in 6:
		disc(p,STEEL,-.62+i*.163,1.265,-.126,.13,.177)
		box(p,BLACK,-.62+i*.163,.91,-.028,.081,.271,.066)
	disc(p,STEEL,.56,.967,-.122,.721,.134,2)
	for j in 7: box(p,BLACK,.56,.967,-.046,.65,.028,.027,Vector3(0,0,j*.45))
	bar(p,GOLD,Vector3(-.84,.581,-.046),Vector3(.292,.581,-.046),.065)
	hood=pivot(p,0,1.475,.081)
	box(hood,paint,0,-.496,0,1.94,.991,.064)
	for j in 7: box(hood,"234553",0,-.092-j*.064,.04,1.57,.032,.03)
	box(hood,BLACK,0,-.632,.051,.23,.053,.04)
	box(hood,WHITE,0,-.837,.052,.56,.13,.02)
	sign3(hood,"А %s ВС  178"%NUMBERS[model].substr(1),0,-.837,.066,.067,BLACK,0)

func cab():
	var p=pivot(nose,-.637,0,0)
	box(p,"2e3c4c",0,.799,1.443,.552,.21,.537)
	box(p,"233347",0,1.242,1.714,.55,.932,.15,Vector3(.1,0,0))
	box(p,BLACK,0,.938,.356,1.17,.562,.652)
	box(p,"344054",0,1.21,.354,1.142,.092,.62)
	box(p,"263140",-.457,1.027,1,.245,.21,.851)
	var dash=pivot(p,0,1.265,.658)
	dash.rotation.x=-.475
	box(dash,"192331",0,0,0,.83,.293,.123)
	box(dash,BLACK,0,0,.065,.771,.257,.012)
	for s in [-1,1]:
		var x=s*.212
		disc(dash,STEEL,x,0,.076,.24,.021,2)
		disc(dash,BLACK,x,0,.089,.224,.018,2)
		for j in 41:
			var a=lerp(-2.31,2.31,j/40.)
			var col="ff4813" if j>33 else "fffbd6"
			box(dash,col,x+.099*sin(a),.099*cos(a),.102,.003,.014 if j%4==0 else .006,.002,Vector3(0,0,-a))
			if j%4==0: sign3(dash,str(j*3 if s<0 else int(j*.75)),x+.076*sin(a),.076*cos(a),.105,.014,WHITE,0)
		var needle=pivot(dash,x,0,.111)
		box(needle,"ff4813",0,.036,0,.005,.107,.005)
		disc(needle,STEEL,0,0,.006,.02,.007,2)
		if s<0: speed_needle=needle
		else: rev_needle=needle
		sign3(dash,"км/ч" if s<0 else "×100",x,-.049,.105,.015,WHITE,0)
	box(dash,"135061",0,0,.086,.165,.167,.017)
	display=sign3(dash,"D",0,0,.099,.024,"39ffcd",0)
	var shaft=pivot(p,0,1.128,1.01)
	shaft.rotation.x=-.81
	steerwheel=pivot(shaft)
	for i in 48:
		var a=i*TAU/48
		bar(steerwheel,RUBBER,Vector3(.244*sin(a),.244*cos(a),0),Vector3(.244*sin(a+TAU/48),.244*cos(a+TAU/48),0),.036)
	disc(steerwheel,BLACK,0,0,0,.161,.077,2)
	for i in [-1,1]:
		box(steerwheel,RUBBER,i*.145,-.026,0,.181,.049,.037,Vector3(0,0,-i*.18))
		box(steerwheel,STEEL,i*.02,0,.041,.013,.067,.006,Vector3(0,0,-i*.52))
		bar(p,BLACK,Vector3(0,1.026,.96),Vector3(i*.313,1.129,.95),.024)
	box(steerwheel,RUBBER,0,-.15,0,.065,.18,.04)
	bar(p,BLACK,Vector3(0,.52,.75),shaft.position,.093)
	for i in 3:
		for j in 4:
			box(p,BLACK,-.514+i*.061,1.14,.784+j*.093,.053,.034,.08)
			box(p,["ff4813","39ffcd","fffbd6"][i],-.514+i*.061,1.16,.767+j*.093,.028,.005,.01)
		disc(p,["ff4813","ffca50","39ffcd"][i],.425+i*.056,1.266,.52,.044,.032)
	box(p,BLACK,.605,1.399,.366,.323,.224,.066)
	box(p,"16495c",.605,1.399,.405,.302,.195,.015)
	sign3(p,"27   НЕВСКИЙ\nПЕТЕРБУРГ",.605,1.401,.417,.027,"fffbd6",0)
	for i in 2: box(p,RUBBER,i*.215,.55,.759,.104,.049,.173,Vector3(-.45,0,0))
	disc(p,GOLD, .64,1.61,1.944,.042,2.31)
	box(p,GLASS,0,1.65,1.975,1.21,2.24,.037)
	box(p,GOLD,.781,1.492,1.944,.228,.347,.204)
	box(p,BLACK,.781,1.492,2.057,.196,.24,.032)
var glass_shader=ShaderMaterial.new()
var mirrors=[]
func mirror(s):
	var vp=SubViewport.new()
	vp.size=Vector2i(168,336)
	vp.render_target_update_mode=SubViewport.UPDATE_DISABLED
	vp.positional_shadow_atlas_size=0
	nose.add_child(vp)
	var eye=Camera3D.new()
	vp.add_child(eye)
	eye.fov=65
	eye.far=115
	eye.cull_mask=5
	var panel=MeshInstance3D.new()
	var quad=QuadMesh.new()
	quad.size=Vector2(.225,.449)
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture=vp.get_texture()
	m.uv1_scale=Vector3(-1,1,1)
	m.uv1_offset=Vector3(1,0,0)
	quad.material=m
	panel.mesh=quad
	nose.add_child(panel)
	panel.position=Vector3(s*1.54,2.109,-.228)
	panel.layers=2
	mirrors.append([vp,eye,s])

func console():
	var p=pivot(nose,.39,1.055,.518)
	p.rotation.x=-.36
	box(p,"273342",0,0,0,.68,.31,.16)
	box(p,BLACK,0,0,.085,.625,.265,.022)
	for j in 3:
		for i in 5:
			var x=i*.062-.257
			var y=j*.073-.073
			box(p,"3d4b58",x,y,.11,.049,.062,.025)
			box(p,["fffbd6","ffca50","39ffcd"][j],x,y+.015,.127,.019,.004,.003)
			box(p,BLACK,x,y-.009,.126,.024,.009,.005)
	for k in 3:
		var x=.064+k*.085
		disc(p,STEEL,x,-.059,.124,.069,.032,2)
		disc(p,RUBBER,x,-.059,.146,.058,.019,2)
		box(p,WHITE,x,-.046,.162,.005,.018,.006)
		sign3(p,["R","•","D"][k],x,.051,.131,.036,"fffbd6",0)
	box(nose,"35404a",.794,1.176,.224,.836,.086,.37)
	for j in 16:box(nose,BLACK,.55+j*.028,1.222,.276,.014,.006,.087)
	for j in 5:
		box(nose,BLACK,-.641,1.264,.124+j*.025,.72,.01,.01)
	box(nose,"2c3a45",-.62,2.534,.225,1.219,.24,.31)
	for j in 4:
		box(nose,BLACK,-.95+j*.192,2.538,.396,.161,.14,.026)
		sign3(nose,["СТОП","ABS","12 V","СЕТЬ"][j],-.95+j*.192,2.538,.412,.035,"39ffcd",0)
	box(nose,BLACK,.202,2.225,.06,.432,.155,.076)
	box(nose,"687e90",.202,2.225,.105,.401,.124,.014)
	bar(nose,BLACK,Vector3(.2,2.31,.06),Vector3(.2,2.76,.06),.034)
