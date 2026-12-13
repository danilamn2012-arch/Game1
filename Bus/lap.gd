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
		var route=[]
		var checkpoints=[]
		var start=67.
		for index in g.miles.size():
			var end=g.miles[index]
			var s=start+11.
			while s<end-13.:
				route.append(g.lane(s,1.35))
				s+=11.
			checkpoints.append(route.size())
			route.append(g.lane(end-4.,1.97))
			start=end
		for i in route.size():
			var stop=i in checkpoints
			var target=route[i]
			for frame in 3000:
				var p=g.body.position
				var offset=(target-Vector2(p.x,p.z)).rotated(g.body.rotation.y)
				var d=offset.length()
				if not stop and d<8:break
				if stop and d<2 and g.speed<.02:break
				var desired=clamp(-atan2(offset.x,-offset.y)*.86,-.51,.51)
				var steer=desired/(.743/(1.+.014*g.speed*g.speed))
				var v=min(5.,sqrt(max(0.,3.4*(d-1)))) if stop else 5.
				g.step(1./60,float(g.speed<v-.15),float(g.speed>v+.12 or v==0),steer)
				if frame==2999:
					print("stuck ",i," ",p," ",g.msg," ",target," ",g.served)
					quit(1)
					return
			if stop:
				g.action("all")
				for j in 255:g.step(1./60,0.,1.,0.)
				g.action("all")
				for j in 95:g.step(1./60,0.,1.,0.)
		print("LAP ",g.MODELS[id]," stops ",g.served)
		assert(g.served==10)
		await process_frame
	for voice in g.audio.get_children():voice.stop()
	await create_timer(.14).timeout
	quit()
