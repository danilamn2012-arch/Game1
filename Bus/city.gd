extends "res://kit.gd"
var obstacles=[]
var stops=[Vector2(54,0),Vector2(0,-104),Vector2(-54,0),Vector2(0,104)]
const NAMES=["Набережная","Адмиралтейство","Садовая улица","Автобусный парк"]

func city():
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	var sk=ProceduralSkyMaterial.new()
	sk.sky_top_color=Color("397dca")
	sk.sky_horizon_color=Color("d4ecfa")
	sk.sky_curve=.24
	sk.sun_angle_max=8
	env.sky.sky_material=sk
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("d6e5fa")
	env.ambient_light_energy=.45
	env.fog_enabled=true
	env.fog_density=.0021
	env.fog_light_color=Color("cadff1")
	get_viewport().world_3d.environment=env
	var sun=DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-57, 129,0)
	sun.light_energy=.63
	sun.light_color=Color("fff0da")
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=65
	var p=pivot(self)
	box(p,"434956",0,-.14,0,180,.28,290)
	box(p,"468ea8",0,-.5,0,600,.3,600)
	box(p,"a7a5a0",0,.055,0,80,.11,180)
	box(p,"8ba675",0,.116,0,74,.02,174)
	for side in [-1,1]:
		var a=pivot(p)
		if side<0: a.rotation.y=PI
		box(a,"bbb9b3",71,.065,0,20,.13,260)
		box(a,"bbb9b3",0,.065,-125,122,.13,28)
		for j in range(-90,91,6):
			for x in [46,50,54]:
				box(a,WHITE,x,.009,j,.12,.015,3 if x!=50 else 6)
			box(a,WHITE,59,.009,j,.15,.015,6)
		for j in range(-39,40,6):
			for z in [-96,-100,-104,-109]:
				box(a,WHITE,j,.009,z,3 if z!=-100 and z!=-109 else 6,.015,.12)
		for i in 12:
			box(a,WHITE,41.5+i*1.6,.01,-77, .77,.02,4)
		for i in range(-100,101,20):
			if side==1 and i==40: continue
			disc(a,"475366",62,4,i,.17,8)
			bar(a,"475366",Vector3(62,7.8,i),Vector3(58,8.6,i),.095)
			box(a,BLACK,58,8.58,i,1.3,.14,.4)
			tree(a,35,i*.8,4+i%3)
			tree(a,70,i+6,5)
		for i in range(-110,111,22):
			facade(a,77,i,0,side*(i/22))
		for i in range(-55,56,22):
			facade(a,i,-137,PI/2,i/11)
	for i in 4:
		var s=pivot(p,stops[i].x,0,stops[i].y)
		s.rotation.y=i*PI/2
		for j in range(-8,9,2):
			box(s,GOLD,4,.02,j,.22,.025,2.4,Vector3(0,.64 if j%4 else -.64,0))
		for z in [-3,3]:
			box(s,BLACK,10,1.5,z,.12,3,.12)
			box(s,GLASS,9,1.5,z,2,2.7,.06)
		box(s,GLASS,10,1.5,0,.06,2.7,6)
		box(s,"23558a",9,3,0,2.6,.4,6.4)
		sign3(s,NAMES[i],7.68,3,0,.21,WHITE,-PI/2)
		box(s,"9e6040",9.4,.62,0,.7,.12,4)
		disc(s,BLACK,7.5,1.7,-4,.09,3.4)
		box(s,"1556ad",7.5,3,-4,.11,1.1,.85)
		sign3(s,"27",7.43,3,-4,.38,WHITE,-PI/2)
		sign3(s,"27",7.5,3,-3.56,.14,WHITE,0)
	for i in range(-3,4):
		facade(p,22,i*22,PI,i)
		facade(p,-22,i*22,0,i+1)
	box(p,"ffdda2",0,15,0,13,30,13)
	disc(p,WHITE,0,30,0,15,1)
	disc(p,"efa638",0,35,0,8,10)
	shape(p,"ffbe44",Vector3(0,52,0),Vector3(8,26,8),Vector3.ZERO,"t")
	bake()

func tree(p,x,z,h):
	disc(p,"614d41",x,h*.45,z,.36,h*.9)
	shape(p,"527756",Vector3(x,h,z),Vector3(4,3.5,4),Vector3.ZERO,"s")
	shape(p,"779552",Vector3(x+.4,h+1.4,z),Vector3(3.4,2.6,3.2),Vector3.ZERO,"s")

func facade(p,x,z,ang,i):
	var n=pivot(p,x,0,z)
	n.rotation.y=ang
	var h=12+posmod(i,3)*3
	box(n,["eba987","e8c585","93beb8","d69b90","bad1db"][posmod(i,5)],0,h*.5,0,12,h,21.9)
	box(n,"485466",0,h+.5,0,12,1,22)
	for y in [1,4,h]: box(n,"f9eddb",0,y,0,12.6,.34,22)
	for j in range(-9,10,3):
		for y in range(2,h,3):
			box(n,"f7ebd8",-6.02,y+.24,j,.16,2.24,1.56)
			box(n,"435666",-6.12,y+.24,j,.08,1.92,1.28)
			box(n,"dacdbd",-6.17,y+.24,j,.06,1.92,.06)
			box(n,"dacdbd",-6.17,y+.58,j,.06,.07,1.28)
