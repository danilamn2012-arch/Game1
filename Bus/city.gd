extends "res://kit.gd"

const NAMES=["Пл. Ал. Невского","Исполкомская ул.","Полтавская ул.","Суворовский пр.","Пл. Восстания","Литейный пр.","Гостиный двор","Невский проспект","Б. Конюшенная","Адмиралтейская"]
var stops=[]
var miles=[]
var route_line=Curve2D.new()
var grid={}
var facades=ShaderMaterial.new()
var pavement=ShaderMaterial.new()
var sector={}
var sky_lights=[]

var climate
var finished=false

func xy(p):return Vector2(p[0],p[1])
func ground(p,h=0.):return Vector3(p.x,h,p.y)
func tangent(s):return (route_line.sample_baked(s+2)-route_line.sample_baked(maxf(0.,s-2))).normalized()
func lane(s,d):return route_line.sample_baked(s)+tangent(s).rotated(PI/2)*d
func heading(v):return atan2(-v.x,-v.y)
func cell(p):return Vector2i(floori(p.x/32.),floori(p.y/32.))
func asphalt(p):
	for seg in grid.get(cell(p),[]):
		var v=p-seg[0]
		if (v-seg[1]*clampf(v.dot(seg[1]),0.,seg[2])).length_squared()<=seg[3]:return true
	return false

func part(p):
	var key=Vector2i(floori(p.x/155.),floori(p.y/155.))
	if not sector.has(key):sector[key]=pivot(self)
	return sector[key]

func city():
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://nevsky.json"))
	route_line.bake_interval=3.
	for p in data.path:route_line.add_point(xy(p))
	facades.shader=preload("res://facade.gdshader")
	pavement.shader=preload("res://asphalt.gdshader")
	box(self,"b3ada5",2000,-.17,700,6000,.22,4000)
	flat(data.surface,pavement,0.,4)
	flat(data.parks,mat("688552"),-.032)
	mat("487282").roughness=.12
	flat(data.water,mat("487282"),-.015)
	var chunks={}
	for b in data.houses:
		var key=part(xy(b[4][0]))
		if not chunks.has(key):chunks[key]=[]
		chunks[key].append(b)
	for key in chunks:buildings(key,chunks[key])
	for road in data.roads:
		var pts=road[3]
		for i in range(1,pts.size()):
			var a=xy(pts[i-1])
			var b=xy(pts[i])
			if a.distance_to(b)<.05:continue
			var w=road[0]
			var seg=[a,a.direction_to(b),a.distance_to(b),pow(w+.35,2)]
			var lo=cell(a.min(b)-Vector2.ONE*(w+1))
			var hi=cell(a.max(b)+Vector2.ONE*(w+1))
			for x in range(lo.x,hi.x+1):
				for y in range(lo.y,hi.y+1):
					var k=Vector2i(x,y)
					if not grid.has(k):grid[k]=[]
					grid[k].append(seg)
			if road[1]>1 and seg[2]>5:mark(a,b,w,int(road[1]),road[2]=="Невский проспект")
	var s=0.
	while s<route_line.get_baked_length():
		var v=tangent(s)
		var right=v.rotated(PI/2)
		for j in [-1,1]:
			var q=lane(s,0)
			var pad=0
			while pad<46 and asphalt(q):
				q+=right*j*.6
				pad+=1
			if pad>=46:continue
			if s<95:continue
			if data.stops.any(func(t):return abs(t[0]-s)<10):continue
			post(q,v,j)
		s+=34.
	for i in data.stops.size():station(data.stops[i],i)
	var last=-100.
	var marks=[]
	for q in data.cross:marks.append(route_line.get_closest_offset(xy(q)))
	marks.sort()
	for m in marks:
		if m-last<22:continue
		last=m
		var v=tangent(m)
		for j in range(-15,8):
			var q=lane(m,j*.99)
			if asphalt(q):box(part(q),WHITE,q.x,.021,q.y,.52,.014,3.8,Vector3(0,heading(v),0))
	for title in data.streets:
		var dist=data.streets[title]+16
		var v=tangent(dist)
		var q=lane(dist,8.9)
		if asphalt(q):continue
		var n=pivot(part(q),q.x,0,q.y)
		n.rotation.y=heading(v)
		disc(n,"404b55",0,1.8,0,.081,3.6)
		box(n,"193957",0,3.41,0,4.27,.64,.084)
		sign3(n,title,0,3.41,.054,.19,WHITE,0)
	for pos in data.trees:
		var q=xy(pos)
		if asphalt(q):continue
		disc(part(q),"655143",q.x,3,q.y,.37,6)
		shape(part(q),"547447",ground(q,6.6),Vector3(5,7,5),Vector3.ZERO,"s")
	for bridge in [[2665.,56.],[3624.,19.],[4022.,24.]]:
		var v=tangent(bridge[0])
		var width=bridge[1]
		for off in [-22.,10.]:
			var q=lane(bridge[0],off)
			var n=pivot(part(q),q.x,0,q.y)
			n.rotation.y=heading(v)
			box(n,"a49c93",0,.015,0,4,.09,width)
			for j in [0.26,1.14]:box(n,BLACK,0,j,0,.135,.098,width)
			for k in range(int(width*2)):
				box(n,BLACK,0,.58,k*.5-width*.5,.06,1.09,.06)
	landmarks()
	bake()
	for n in sector.values():
		for child in n.get_children():
			if child is GeometryInstance3D:child.visibility_range_end=440.
	climate=preload("res://weather.gd").new()
	add_child(climate)

func flat(tris,material,h,mask=1):
	var v=PackedVector3Array()
	var normal=PackedVector3Array()
	for t in tris:
		for i in [0,2,1]:
			v.append(ground(xy(t[i]),h))
			normal.append(Vector3.UP)
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX]=v
	arr[Mesh.ARRAY_NORMAL]=normal
	var m=MeshInstance3D.new()
	m.mesh=ArrayMesh.new()
	m.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	m.material_override=material
	m.layers=mask
	m.cast_shadow=0
	add_child(m)

func buildings(parent,group):
	var walls=SurfaceTool.new()
	var roofs=SurfaceTool.new()
	walls.begin(Mesh.PRIMITIVE_TRIANGLES)
	roofs.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count=0
	for b in group:
		var pts=PackedVector2Array()
		for q in b[4]:pts.append(xy(q))
		if pts.size()<3:continue
		if Geometry2D.is_polygon_clockwise(pts):pts.reverse()
		var h=b[0]
		var col=Color(b[2])
		var cap=Geometry2D.triangulate_polygon(pts)
		for k in cap:
			roofs.set_normal(Vector3.UP)
			roofs.add_vertex(ground(pts[k],h+.1))
			count+=1
		for i in pts.size():
			var a=pts[i-1]
			var z=pts[i]
			var d=a.distance_to(z)
			if d<.01:continue
			var norm=a.direction_to(z).rotated(-PI/2)
			var bays=max(1,roundi(d/(4.7 if b[3]==1 else 3.32)))
			for uv in [Vector2.ZERO,Vector2.DOWN,Vector2.RIGHT,Vector2.RIGHT,Vector2.DOWN,Vector2.ONE]:
				walls.set_normal(ground(norm))
				walls.set_color(col)
				walls.set_uv(Vector2(uv.x*bays,uv.y*b[1]))
				walls.set_uv2(Vector2(b[3],fposmod(a.x,53.)))
				walls.add_vertex(ground(a.lerp(z,uv.x),-.08+uv.y*(h+.08)))
			if d>4. and a.distance_to(route_line.get_closest_point(a))<110:
				var p=(a+z)*.5
				var rot=Vector3(0,heading(z-a),0)
				box(parent,"f0e2ca",p.x,h-.18,p.y,.49,.42,d+.22,rot)
				box(parent,"ddd2bf",p.x,h/b[1],p.y,.33,.2,d,rot)
				box(parent,"4b5158",p.x,h+.13,p.y,.48,.21,d+.22,rot)
				if b[3]==1:
					for j in bays:
						var foot=a.lerp(z,float(j)/bays)+norm*.18
						disc(parent,WHITE,foot.x,6.8,foot.y,.62,13.6)
	var n=MeshInstance3D.new()
	n.mesh=walls.commit()
	n.material_override=facades
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	parent.add_child(n)
	if count:
		var roof=MeshInstance3D.new()
		roof.mesh=roofs.commit()
		roof.material_override=mat("536069")
		parent.add_child(roof)

func mark(a,b,w,n,main):
	var d=a.distance_to(b)
	var v=a.direction_to(b)
	var rot=Vector3(0,heading(v),0)
	for j in range(1,n):
		var off=v.rotated(PI/2)*w*(2.*j/n-1.)
		for k in int(d/6.):
			var q=a+off+v*(k*6+2.6)
			box(part(q),"d6d4c9",q.x,.009,q.y,.113,.013,3.2 if main else 2.45,rot)

func post(q,v,j):
	var p=part(q)
	var a=ground(q,8.)
	var b=a-ground(v.rotated(PI/2)*j*2.7)+Vector3.UP*.54
	disc(p,"293641",q.x,4.,q.y,.124,8.)
	disc(p,"293641",q.x,.65,q.y,.29,1.3)
	bar(p,"293641",a,b,.092)
	box(p,"293641",b.x,b.y,b.z,.87,.19,.4)
	box(p,"ffe3a2",b.x,b.y-.11,b.z,.78,.058,.36)
	sky_lights.append(b)

func station(info,i):
	var m=info[0]
	var q=xy(info[1])
	var v=tangent(m)
	var right=v.rotated(PI/2)
	var c=route_line.sample_baked(m)
	var gap=clampf((q-c).dot(right)-2.9,1.,4.5)
	while not asphalt(c+right*(gap+1.4)) and gap>0:gap-=.25
	stops.append(c+right*gap)
	miles.append(m)
	var p=pivot(part(q),q.x,0,q.y)
	p.rotation.y=heading(v)
	for z in [-3,3]:
		box(p,BLACK,1.5,1.44,z,.12,3,.12)
		box(p,GLASS,.75,1.43,z,1.49,2.77,.06)
	box(p,GLASS,1.51,1.43,0,.06,2.7,6)
	box(p,"23558a",.71,3,0,1.92,.4,6.4)
	sign3(p,NAMES[i],-.27,3,0,.22,WHITE,-PI/2)
	box(p,"9e6040",1,.53,0,.65,.14,4)
	disc(p,BLACK,0,1.7,-4,.09,3.4)
	box(p,"1556ad",0,3,-4,.85,1.1,.12)
	sign3(p,"27",0,3,-3.93,.36,WHITE,0)
	for j in range(-9,10,2):
		box(p,GOLD,-1.47,.032,j,.18,.013,2.4,Vector3(0,.64 if (j+9)%4 else -.64,0))

func landmarks():
	# Kazan Cathedral, Singer House, Moscow station and the obelisk.
	var p=part(Vector2(710,285))
	disc(p,"bfb7a4",713,29,282,31,24)
	for i in 28:
		var a=i*TAU/28
		disc(p,"e4d7ba",713+15.65*cos(a),31,282+15.65*sin(a),1.25,18)
	disc(p,"e6d9c1",713,41,282,35,2)
	shape(p,"557870",Vector3(713,41,282),Vector3(32,34,32),Vector3.ZERO,"s")
	disc(p,GOLD,713,60,282,1.5,7)
	box(p,GOLD,713,62,282,4,.45,.45)
	for i in 55:
		var a=(i/54.-.5)*2.65
		var q=Vector2(716+76*sin(a),205+62*cos(a)).rotated(0)
		disc(p,"d9c8ac",q.x,8,q.y,1.64,16)
		box(p,"c9b797",q.x,16,q.y,4.6,2.1,4.1,Vector3(0,a,0))
	disc(p,"345453",783,29,146,11,8)
	shape(p,"789ca2",Vector3(783,36,146),Vector3(8,8,8),Vector3.ZERO,"s")
	for i in 9:
		var a=i*TAU/9
		disc(p,"395e56",783+5.52*cos(a),30,146+5.52*sin(a),.58,8)
	p=part(Vector2(2794,676))
	box(p,"9d8173",2793,2,674,6,4,6)
	shape(p,"bca38d",Vector3(2793,20,674),Vector3(5,34,5),Vector3.ZERO,"t")
	shape(p,GOLD,Vector3(2793,37,674),Vector3(1.7,1.7,1.7),Vector3.ZERO,"s")
	box(p,"eace99",2796,23,769,12,23,12)
	disc(p,WHITE,2796,29,762.8,6,.45,2)
	shape(p,"526263",Vector3(2796,39,769),Vector3(15,10,15),Vector3.ZERO,"t")
