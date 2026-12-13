extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.set_physics_process(false)
	g.depot=false
	for id in 3:
		g.select(id)
		g.park=false
		var route=[Vector2(55,0),Vector2(55,-89),Vector2(51,-99),Vector2(41,-105),Vector2(0,-105),Vector2(-39,-105),Vector2(-50,-101),Vector2(-55,-90),Vector2(-55,0),Vector2(-55,89),Vector2(-51,100),Vector2(-41,105),Vector2(0,105),Vector2(39,105),Vector2(51,100),Vector2(55,90),Vector2(55,50)]
		for i in route.size():
			var stop=i%4==0 and i<16
			var target=route[i]
			for frame in 3000:
				var p=g.body.position
				var offset=(target-Vector2(p.x,p.z)).rotated(g.body.rotation.y)
				var d=offset.length()
				if not stop and d<8:break
				if stop and d<2 and g.speed<.02:break
				var desired=clamp(-atan2(offset.x,-offset.y)*.86,-.51,.51)
				var steer=sign(desired-g.steering)
				var v=min(5.,sqrt(max(0.,3.4*(d-1)))) if stop else 5.
				g.step(1./60,float(g.speed<v-.15),float(g.speed>v+.12 or v==0),steer)
				if frame==2999:
					print("stuck ",i," ",p," ",g.msg)
					quit(1)
					return
			if stop:
				g.action("all")
				for j in 255:g.step(1./60,0.,1.,0.)
				g.action("all")
				for j in 95:g.step(1./60,0.,1.,0.)
		print("LAP ",g.MODELS[id]," stops ",g.served)
		assert(g.served==4)
		await process_frame
	quit()
