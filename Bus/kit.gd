extends Node3D
const BLACK="101923"
const RUBBER="20242c"
const STEEL="aebcc7"
const WHITE="f1f5ef"
const GOLD="ffb825"
const GLASS="32566d45"
var batches={}
var meshes={}
var mats={}

func pivot(p,x=0.,y=0.,z=0.):
	var n=Node3D.new()
	p.add_child(n)
	n.position=Vector3(x,y,z)
	return n

func mat(c):
	if not mats.has(c):
		var m=StandardMaterial3D.new()
		m.albedo_color=Color(c)
		m.roughness=0.52 if c in [STEEL,GLASS,paint] else 0.76
		if c in ["14b0c1","1bb1c4","50b4c3",STEEL,GLASS]:
			m.roughness=.18 if c==GLASS else .29
			m.metallic=.61 if c==STEEL else .19
			m.metallic_specular=.68
		if m.albedo_color.a<1:
			m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		if c in ["ff4813","fffbd6","ffca50","39ffcd"]:
			m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mats[c]=m
	return mats[c]

var paint="19c5d6"
func shape(p,c,pos,dim,rot=Vector3.ZERO,k="b"):
	var key=c+k
	if not meshes.has(key):
		var mesh
		if k=="b":
			mesh=BoxMesh.new()
		elif k=="s":
			mesh=SphereMesh.new()
			mesh.radial_segments=10
			mesh.rings=5
		else:
			mesh=CylinderMesh.new()
			mesh.radial_segments=32
			mesh.rings=1
			mesh.height=1
			if k=="t": mesh.top_radius=0
		mesh.material=mat(c)
		meshes[key]=mesh
	if not batches.has(p): batches[p]={}
	if not batches[p].has(key): batches[p][key]=[]
	batches[p][key].append(Transform3D(Basis.from_euler(rot)*Basis.from_scale(dim),pos))

func bake():
	for p in batches:
		for key in batches[p]:
			var ar=batches[p][key]
			var mm=MultiMesh.new()
			mm.transform_format=MultiMesh.TRANSFORM_3D
			mm.mesh=meshes[key]
			mm.instance_count=ar.size()
			for i in ar.size(): mm.set_instance_transform(i,ar[i])
			var n=MultiMeshInstance3D.new()
			n.multimesh=mm
			p.add_child(n)
			if key=="b3ada5b":n.layers=4
			if meshes[key].material.albedo_color.a<1: n.cast_shadow=0
	batches.clear()

func box(p,c,x,y,z,w,h,d,rot=Vector3.ZERO):
	shape(p,c,Vector3(x,y,z),Vector3(w,h,d),rot)

func disc(p,c,x,y,z,d,h,axis=0):
	shape(p,c,Vector3(x,y,z),Vector3(d,h,d),[Vector3.ZERO,Vector3(0,0,PI/2),Vector3(PI/2,0,0)][axis],"c")

func bar(p,c,a,b,r):
	var dir=b-a
	var up=Vector3.RIGHT if abs(dir.normalized().y)>.98 else Vector3.UP
	var basis=Basis.looking_at(dir,up)*Basis.from_euler(Vector3(PI/2,0,0))
	shape(p,c,(a+b)*.5,Vector3(r,dir.length(),r),basis.get_euler(),"c")

func sign3(p,s,x,y,z,h,c=WHITE,angle=PI):
	var l=Label3D.new()
	l.text=s
	l.font_size=64
	l.pixel_size=h/48
	l.modulate=Color(c)
	l.outline_size=0
	l.position=Vector3(x,y,z)
	l.rotation.y=angle
	p.add_child(l)
	return l
