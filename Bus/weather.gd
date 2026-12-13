extends Node3D
var g
var env=Environment.new()
var sky=ProceduralSkyMaterial.new()
var sun=DirectionalLight3D.new()
var rain=CPUParticles3D.new()
var mirror=SubViewport.new()
var eye=Camera3D.new()
var clock=10.*60
var kind=0
var remaining=105.
var cloud=0.
var wet=0.
var night=0.
var drops=0.
var pool=[]
var last_update=0.
const TYPES=["Ясно","Пасмурно","Дождь"]

func _ready():
	g=get_parent()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	sky.sky_curve=.115
	sky.sun_angle_max=8.
	env.sky.sky_material=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	env.fog_enabled=true
	get_viewport().world_3d.environment=env
	add_child(sun)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=130
	sun.directional_shadow_blend_splits=true
	sun.shadow_bias=.046
	sun.shadow_normal_bias=.78
	sun.light_angular_distance=.7
	mirror.size=Vector2i(400,224) if OS.has_feature("mobile") else Vector2i(640,360)
	mirror.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(mirror)
	mirror.add_child(eye)
	eye.cull_mask=1
	eye.far=235
	eye.near=.04
	g.pavement.set_shader_parameter("reflection",mirror.get_texture())
	for i in 6:
		var l=OmniLight3D.new()
		l.light_color=Color("ffcc83")
		l.omni_range=19.
		l.omni_attenuation=1.35
		add_child(l)
		pool.append(l)
	rain.amount=1150
	rain.lifetime=1.2
	rain.preprocess=1.2
	rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents=Vector3(17,1,17)
	rain.gravity=Vector3(.4,-8,.22)
	rain.direction=Vector3(-.12,-1,.04)
	rain.spread=3
	rain.initial_velocity_min=14.
	rain.initial_velocity_max=19.
	rain.local_coords=false
	var drop=BoxMesh.new()
	drop.size=Vector3(.018,.39,.018)
	var tint=StandardMaterial3D.new()
	tint.albedo_color=Color("c4e3fa77")
	tint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	drop.material=tint
	rain.mesh=drop
	rain.emitting=false
	rain.cast_shadow=0
	add_child(rain)
	light()

func stamp():
	return "%02d:%02d"%[int(clock/60),int(clock)%60]

func change():
	kind=(kind+1)%3
	remaining=randf_range(105,220)

func hour():
	clock=fmod(clock+240,1440)
	light()

func light():
	var angle=clock/1440.*TAU
	var altitude=-cos(angle)
	night=1.-smoothstep(-.18,.18,altitude)
	var amber=(1.-smoothstep(.0,.48,abs(altitude)))*(1.-cloud)
	sun.rotation=Vector3(-.93*max(.09,altitude),angle-PI,0.)
	sun.light_energy=(.10+.52*max(0.,altitude))*(1.-cloud*.91)*(1.-night)
	sun.light_color=Color("fff1db").lerp(Color("ff9c4a"),amber)
	sky.sky_top_color=Color("3374b6").lerp(Color("8793a1"),cloud).lerp(Color("071128"),night)
	sky.sky_horizon_color=Color("e4f1fc").lerp(Color("ffb486"),amber).lerp(Color("afbcca"),cloud).lerp(Color("20324c"),night)
	sky.ground_horizon_color=sky.sky_horizon_color
	sky.ground_bottom_color=Color("465769").lerp(Color("141825"),night)
	env.ambient_light_energy=lerpf(.44+cloud*.1,.239,night)
	env.ambient_light_color=Color("d4e4ff").lerp(Color("9eafd8"),night)
	env.fog_light_color=sky.sky_horizon_color
	env.fog_density=.00185+.0017*cloud+.0018*drops
	g.facades.set_shader_parameter("dusk",night)
	var lamp=g.mat("ffe3a2")
	lamp.emission_enabled=true
	lamp.emission=Color("ffcc82")
	lamp.emission_energy_multiplier=night*2.6
	var near=[]
	for pos in g.sky_lights:
		if pos.distance_squared_to(g.cam.position)<6800:near.append(pos)
	near.sort_custom(func(a,b):return a.distance_squared_to(g.cam.position)<b.distance_squared_to(g.cam.position))
	for i in pool.size():
		pool[i].visible=i<near.size() and night>.05
		if pool[i].visible:
			pool[i].position=near[i]-Vector3.UP*.43
			pool[i].light_energy=night*3.2

func update(dt):
	clock=fmod(clock+dt*1.5,1440.)
	remaining-=dt
	if remaining<0:
		kind=[0,0,0,1,1,2].pick_random()
		remaining=randf_range(85,185)
	cloud=move_toward(cloud,float(kind!=0),dt*.18)
	drops=move_toward(drops,float(kind==2),dt*.25)
	wet=move_toward(wet,float(kind==2),dt*(.15 if kind==2 else .025))
	last_update-=dt
	if last_update<=0:
		last_update=.22
		light()
	rain.global_position=g.cam.position+Vector3.UP*12-g.cam.global_basis.z*6
	rain.emitting=drops>.12
	rain.color=Color(1.,1.,1.,drops)
	g.pavement.set_shader_parameter("wet",wet)
	mirror.render_target_update_mode=SubViewport.UPDATE_ALWAYS if wet>.015 else SubViewport.UPDATE_DISABLED
	if wet>.015:
		var flip=Vector3(1,-1,1)
		var vp=get_viewport().get_visible_rect().size
		var height=224 if OS.has_feature("mobile") else 360
		var target=Vector2i(roundi(height*vp.x/vp.y),height)
		if mirror.size!=target:mirror.size=target
		eye.position=g.cam.position*flip
		eye.fov=g.cam.fov
		eye.look_at(eye.position-g.cam.global_basis.z*flip,-g.cam.global_basis.y*flip)
