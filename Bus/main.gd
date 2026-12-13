extends "res://coach.gd"
var cam=Camera3D.new()
var audio=preload("res://sound.gd").new()
var hud=preload("res://hud.gd").new()
var depot=true
var view=0
var orbit=.83
var pitch=.17
var zoom=1.
var speed=0.
var rpm=620.
var gear=1
var drive=1
var engine=true
var park=true
var steering=0.
var pedal=0.
var pressure=0.
var joint=0.
var shift=0.
var turn=0
var light_time=0.
var wipe=false
var wipe_phase=0.
var opened=[]
var amounts=[]
var hatch=false
var next=0
var served=0
var dwell=0.
var msg=""
var timer=0.
var held={}
var drag=-2
var help=false
var mobile=OS.has_feature("mobile")
var distance=0.
var route_arrow=0.
var roll=0.
var tilt=0.
var camera_names=["Сзади","Кабина","Обзор","Салон","Мотор"]
const KEYS={KEY_Y:"time",KEY_P:"weather",KEY_C:"cam",KEY_B:"bus",KEY_H:"hood",KEY_SPACE:"park",KEY_O:"all",KEY_1:"1",KEY_2:"2",KEY_3:"3",KEY_4:"4",KEY_I:"engine",KEY_R:"gear",KEY_Z:"left",KEY_X:"right",KEY_L:"lights",KEY_V:"wipe",KEY_T:"reset",KEY_F1:"help",KEY_ENTER:"start",KEY_ESCAPE:"back",KEY_M:"mobile",KEY_Q:"hazard"}

func _ready():
	city()
	add_child(cam)
	add_child(audio)
	add_child(hud)
	cam.near=.035
	cam.far=460
	select(0)
	if OS.is_debug_build() and "--shots" in OS.get_cmdline_user_args(): shots()
	if OS.is_debug_build() and "--test" in OS.get_cmdline_user_args(): tests()

func select(id):
	build(posmod(id,3))
	opened=[]
	amounts=[]
	for d in doors:
		opened.append(false)
		amounts.append(0.)
	body.rotation.y=heading(tangent(67))
	body.position=ground(lane(67,1.9))
	finished=false
	steering=0.
	speed=0.
	joint=0.
	park=true
	drive=1
	gear=1
	shift=0.
	pedal=0.
	pressure=0.
	turn=0
	roll=0.
	tilt=0.
	rpm=624.
	hatch=false
	engine=true
	wipe=false
	wipe_phase=0.
	next=0
	served=0
	dwell=0.
	timer=0.
	change_camera(0)
	animate(0.,0.)
	camera()

func change_camera(i):
	view=i%5
	orbit=.70 if depot or view==2 else 0.
	pitch=.15 if depot or view==2 else .0
	zoom=1.

func note(s):
	msg=s
	timer=2.2

func action(a):
	if a=="time":
		climate.hour()
		return
	if a=="weather":
		climate.change()
		return
	if a=="help" or (help and a=="back"):
		help=!help
		held.clear()
		return
	if help:return
	if depot:
		match a:
			"prev":select(model-1)
			"bus","next":select(model+1)
			"start":
				depot=false
				change_camera(0)
				note("Снимите стояночный тормоз")
			"back":get_tree().quit()
		return
	if a in ["bus","back","gear","hood","all","1","2","3","4"] and abs(speed)>.035:
		note("Сначала остановитесь")
		return
	match a:
		"bus","back":
			depot=true
			select(model)
		"reset":select(model)
		"mobile":mobile=!mobile
		"cam":change_camera(view+1)
		"engine":engine=!engine
		"gear":drive=-drive
		"park":
			park=!park
			audio.hiss()
			timer=0
		"left":turn=0 if turn==-1 else -1
		"right":turn=0 if turn==1 else 1
		"hazard":turn=0 if turn==2 else 2
		"lights":lamps.visible=!lamps.visible
		"wipe":wipe=!wipe
		"hood":
			hatch=!hatch
			if hatch:
				engine=false
				change_camera(4)
			else:note("Нажмите «Мотор»" if mobile else "Запуск двигателя — I")
		"all":
			opened.fill(not opened.has(true))
			audio.hiss()
		"1","2","3","4":
			var i=int(a)-1
			if i<opened.size():
				opened[i]=!opened[i]
				audio.hiss()
	if hatch: engine=false

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		for voice in audio.get_children():voice.stop()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		held.clear()
		drag=-2
		if not depot:help=true

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		var k=e.physical_keycode
		if depot and k in [KEY_LEFT,KEY_RIGHT]:action("prev" if k==KEY_LEFT else "next")
		elif KEYS.has(k):action(KEYS[k])
	if e is InputEventMouseButton or e is InputEventScreenTouch:
		var touch=e is InputEventScreenTouch
		if not touch and e.button_index!=1:
			if e.pressed:zoom=clamp(zoom+(.1 if e.button_index==5 else -.1),.69,1.65)
			return
		var idx=e.index if touch else -1
		if e.pressed:
			var a=hud.hit(e.position)
			if a=="":
				drag=idx
			else:
				held[idx]=a
				action(a)
		else:
			held.erase(idx)
			if drag==idx:drag=-2
	if e is InputEventMouseMotion or e is InputEventScreenDrag:
		if drag==(e.index if e is InputEventScreenDrag else -1):
			orbit+=e.relative.x*.006*(1 if depot or view==1 else -1)
			pitch=clamp(pitch+e.relative.y*.004,-.55 if view in [1,3] and not depot else -.05,1.23)

func key(k):return Input.is_physical_key_pressed(k)
func down(a):return a in held.values()
func locked():return hatch or abs(hood.rotation.x)>.01 or opened.has(true) or amounts.max()>.005

func _physics_process(dt):
	if depot or help:return
	var gas=down("gas") or key(KEY_W) or key(KEY_UP)
	var brake=down("brake") or key(KEY_S) or key(KEY_DOWN)
	var steer=int(down("west") or key(KEY_A) or key(KEY_LEFT))-int(down("east") or key(KEY_D) or key(KEY_RIGHT))
	step(dt,float(gas),float(brake),steer)

func step(dt,gas,brake,steer):
	var v=abs(speed)
	var limit=.743/(1.+.014*v*v)
	steering=move_toward(steering,limit*steer,dt*(.63 if steer else .39+v*.046))
	var hold=locked() or park or not engine
	pedal=move_toward(pedal,gas if not hold and brake==0 else 0.,dt*2.35)
	pressure=move_toward(pressure,1. if hold else brake,dt*(3.25 if brake or hold else 2.45))
	var ratios=[0.,268.,175.,121.,87.,67.,54.]
	shift=max(0.,shift-dt)
	if drive==1 and shift<=0:
		if gear<6 and v*ratios[gear]>1390+pedal*480:
			gear+=1
			shift=.46
		elif gear>1 and v*ratios[gear]<835:
			gear-=1
			shift=.32
	if drive!=1:gear=1
	var target=max(624.+pedal*515,v*ratios[gear])
	rpm=move_toward(rpm,clamp(target,620.,2290.) if engine else 0.,dt*2060)
	var mass=[12600.,9380.,18900.][model]
	var power=[207000.,139000.,236000.][model]
	var accel=min(1.75,power*.81/(mass*max(v,1.)))*pedal
	if shift>0:accel*=.24
	if not hold:accel+=max(0.,.48-v*.32)
	else:accel=0.
	var old=speed
	speed=move_toward(speed+drive*dt*accel,0.,dt*(pressure*5.45+.096+v*v*3.65/mass+(.18 if pedal<.05 and v>2 else 0.)))
	speed=clamp(speed,-5.,23.6)
	var yaw=speed*tan(steering)/base
	var pos=body.position
	var rot=body.rotation.y
	var prev=joint
	body.rotation.y+=yaw*dt
	body.position-=body.basis.z*speed*dt
	if model==2:
		joint=clamp(joint-dt*(yaw*(1.+(10.55-axle)*cos(joint)/4.92)+speed*sin(joint)/4.92),-.84,.84)
		bend()
	if outside(nose,9.95 if model==2 else length_m) or (model==2 and outside(tail,7.6)):
		body.position=pos
		body.rotation.y=rot
		joint=prev
		if model==2:bend()
		speed=0.
		note("Бордюр • смените направление")
	roll=lerp(roll,clamp(-yaw*speed*.012,-.075,.075),dt*4.)
	tilt=lerp(tilt,clamp((speed-old)/dt*.009,-.045,.045),dt*4.)
	nose.rotation.z=roll
	animate(dt,yaw)
	route(dt)

func outside(p,l):
	for z in [0.,l*.5,l]:
		for x in [-1.25,1.25]:
			var q=p.to_global(Vector3(x,0,z))
			if not asphalt(Vector2(q.x,q.z)):return true
	return false

func bend():
	hinge.rotation.y=joint
	for i in folds.size():
		var t=i/16.
		var f=folds[i]
		f.position=Vector3(0,0,9.95).lerp(hinge.transform*tail.position,t)
		f.rotation.y=joint*t

func animate(dt,yaw):
	for i in doors.size():
		amounts[i]=move_toward(amounts[i],float(opened[i]),dt*.82)
		var t=smoothstep(0.,1.,amounts[i])
		for j in 2:
			var n=doors[i][j]
			n.position.x=1.207+.157*min(1.,t*5)
			
			n.position.z=n.get_meta("z")+(1 if j else -1)*.624*max(0.,(t-.2)/.8)
	hood.rotation.x=move_toward(hood.rotation.x,-1.89 if hatch else 0.,dt*1.07)
	for w in wheels:
		if w[2]:w[0].rotation.y=atan(tan(steering)/(1.+w[3]*1.07*tan(steering)/base))
		w[1].rotation.x-=(speed+yaw*w[3]*1.07)*dt*2
	steerwheel.rotation.z=steering*17.
	speed_needle.rotation.z=2.31-abs(speed)*3.6/120*4.62
	rev_needle.rotation.z=2.31-rpm/3000*4.62
	display.text="%02d км/ч\n%s\n%.1f bar"%[abs(speed)*3.6,transmission(),8.2-pressure*.5]
	brakes.visible=pressure>.03 or park
	var prev=light_time
	light_time=fmod(light_time+dt,.84)
	if turn and prev>light_time:audio.tick()
	for i in 2:
		blink[i].visible=(turn==2 or turn==2*i-1) and light_time<.43
	if wipe or wipe_phase>0:
		wipe_phase+=dt*4.
		if wipe_phase>TAU:wipe_phase=0.
	for w in blade:w.rotation.z=.69*(1.-cos(wipe_phase))

func transmission():
	return "D"+str(gear) if drive==1 else "R"

func route(dt):
	if finished:return
	var pos=Vector2(nose.global_position.x,nose.global_position.z)
	var dv=stops[next]-pos
	var s=route_line.get_closest_offset(pos)
	var aim=stops[next]
	distance=dv.length()
	if miles[next]>s+45:
		aim=route_line.sample_baked(s+42.)
		distance=miles[next]-s
	route_arrow=atan2(aim.x-pos.x,pos.y-aim.y)+body.rotation.y
	var v=tangent(miles[next])
	if abs(dv.cross(v))<3.65 and abs(dv.dot(v))<10 and abs(speed)<.04:
		if amounts.max()>.9:
			dwell+=dt
			if dwell>=2.5:
				served+=1
				dwell=0.
				if next==stops.size()-1:
					finished=true
					note("Маршрут завершён!")
				else:
					next+=1
					note("Посадка завершена")
		else:dwell=0.
	else:dwell=0.

func camera():
	for m in mirrors:
		var active=view==1 and not depot
		m[0].render_target_update_mode=SubViewport.UPDATE_ALWAYS if active else SubViewport.UPDATE_DISABLED
		if active:
			m[1].position=nose.to_global(Vector3(m[2]*1.58,2.1,-.15))
			m[1].look_at(nose.to_global(Vector3(m[2]*2.33,.79,6.)),Vector3.UP)
	cam.cull_mask=7 if view==1 else 5
	var center=Vector3(0,1.5,length_m*.34)
	var local
	var target
	cam.fov=52
	if depot or view==2:
		var r=(length_m*.756+3.1)*zoom
		var dir=Vector3(sin(orbit)*cos(pitch),sin(pitch),-cos(orbit)*cos(pitch))
		local=center+dir*r
		target=center
		cam.fov=43
	elif view in [1,3]:
		local=Vector3(-.637,1.82,1.584) if view==1 else Vector3(0,2.035,5.27)
		target=local+Vector3(sin(orbit),-tan(pitch+(.405 if view==1 else .08)),-cos(orbit))
		cam.fov=73
	else:
		var rearview=view==4
		center=Vector3(0,1.33,length_m-.08) if rearview else Vector3(0,1.24,length_m-5)
		var a=pitch+(.0 if rearview else .31)
		local=center+Vector3(sin(orbit)*cos(a),sin(a),cos(orbit)*cos(a))*(4.7 if rearview else 13.7)*zoom
		target=center
	var parent=nose
	if model==2 and view in [0,4] and not depot:
		parent=tail
		local.z-=11.15
		target.z-=11.15
	cam.position=parent.to_global(local)
	cam.position.y=max(.34,cam.position.y)
	cam.look_at(parent.to_global(target),Vector3.UP)
	if depot:cam.rotate_object_local(Vector3.RIGHT,-.022)
	if view==1:cam.rotate_object_local(Vector3.RIGHT,tilt)

func _process(dt):
	timer-=dt
	camera()
	if not help:climate.update(dt)
	glass_shader.set_shader_parameter("sweep",blade[0].rotation.z)
	glass_shader.set_shader_parameter("water",climate.drops)
	audio.update_sound(rpm,pedal,speed,engine and not depot and not help,not depot and (key(KEY_F) or down("horn")),dt)
	hud.queue_redraw()

func shots():
	for i in 8:
		if i<3:select(i)
		else:
			if i==3:
				depot=false
				select(0)
			mobile=i==6
			if i>=4:
				var station_m=[3400,2850,1720,3810][i-4]
				body.position=ground(lane(station_m,2))
				body.rotation.y=heading(tangent(station_m))
				next=[7,6,4,8][i-4]
				served=next
				climate.clock=[790,1350,930,1150][i-4]
				climate.kind=2 if i in [5,6] else 0
				climate.wet=1. if i in [5,6] else 0.
				climate.cloud=climate.wet
				climate.drops=climate.wet
				climate.light()
				lamps.show()
			change_camera([1,0,0,2,1][i-3])
			if i==6:
				hatch=false
				engine=true
				hood.rotation.x=0.
				action("all")
				animate(1.3,0.)
			if i==7:
				opened.fill(false)
				animate(1.3,0.)
		camera()
		for j in 3: await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("user://p%d.png"%i)
	get_tree().quit()

func tests():
	var mouse=InputEventMouseMotion.new()
	mouse.relative=Vector2(60,0)
	drag=-1
	var before=orbit
	_input(mouse)
	assert(orbit>before)
	depot=false
	change_camera(1)
	_input(mouse)
	assert(orbit>0)
	drag=-2
	action("gear")
	assert(drive==-1 and transmission()=="R")
	action("gear")
	assert(drive==1 and transmission()=="D1")
	climate.hour()
	assert(climate.stamp()=="14:00")
	climate.change()
	climate.change()
	assert(climate.kind==2)
	climate.change()
	set_physics_process(false)
	var dt=1./60
	for id in 3:
		select(id)
		for j in 75:step(dt,1.,0.,0)
		assert(speed==0)
		action("park")
		action("all")
		for j in 95:step(dt,1.,0.,0)
		assert(speed==0 and amounts.min()==1.)
		action("all")
		for j in 80:step(dt,0.,0.,0)
		for j in 350:step(dt,1.,0.,0)
		print(MODELS[id]," km/h ",speed*3.6," gear ",gear)
		assert(speed>4 and gear>1)
		action("hood")
		assert(not hatch)
		for j in 180:step(dt,0.,1.,0)
		assert(speed==0)
		action("hood")
		for j in 130:step(dt,1.,0.,0)
		assert(hood.rotation.x< -1.8 and speed==0)
		action("hood")
		for j in 130:step(dt,0.,1.,0)
		action("engine")
		action("gear")
		for j in 112:step(dt,1.,0.,1)
		assert(speed<0 and body.rotation.y<heading(tangent(67)))
		if model==2:assert(abs(joint)>.05)
		select(id)
		for i in stops.size():
			body.rotation.y=heading(tangent(miles[i]))
			body.position=Vector3(stops[i].x,0,stops[i].y)+body.basis.z*axle
			action("1")
			for j in 250:step(dt,0.,0.,0)
			assert(served==i+1)
			action("1")
			for j in 100:step(dt,0.,0.,0)
		print("PASS ",MODELS[id])
		await get_tree().process_frame
	for voice in audio.get_children():voice.stop()
	await get_tree().create_timer(.12).timeout
	get_tree().quit()
