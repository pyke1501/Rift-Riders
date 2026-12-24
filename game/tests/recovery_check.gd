extends SceneTree
var fail:=0
func _initialize() -> void:
	call_deferred("run")

func require(ok:bool,label:String) -> void:
	if not ok:
		fail+=1
		if fail<12: printerr("FAIL ",label)

func run() -> void:
	for index in 3: probe(index)
	scene_test()
	print("Recovery failures ",fail)
	quit(1 if fail else 0)

func probe(index:int) -> void:
	print("Model ",index)
	var b:=Bike.new()
	root.add_child(b)
	b.build(Color(Pilot.COLORS[index]),index)
	var parts:=b.find_children("*","MeshInstance3D",true,false)
	var verts:={}
	for m:MeshInstance3D in parts:
		verts[m]=m.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for offset:float in [-5.7,5.7]:
		var p:=Rider.new(0,202,offset)
		p.v=40
		b.pose(p)
		p.fall()
		var r:=Resolver.new()
		var last:=b.human.global_position
		var jump:=0.0
		var grip_error:=0.0
		var worst:=0.0
		var last_z:=0.0
		var time:=0.0
		var total:=0
		for i in 277:
			var state:=p.state
			p.tick(Race.STEP)
			r.recover(p,[p],Race.STEP)
			b.pose(p)
			var side:=p.fall_side
			var hip:=b.human.global_position
			jump=maxf(jump,last.distance_to(hip))
			if state!=p.state and p.state==Rider.RIDING:
				require(last.distance_to(hip)<0.02,"mount snap")
				print("mount tick ",i+1," local delta ",last.distance_to(hip)," guard ",p.guard)
				require(p.v==12.5 and p.guard==1.5,"rules")
			last=hip
			require(b.visible,"hidden")
			if p.state==Rider.RIDING: continue
			total+=1
			var t:=p.down
			var height:=1.0
			var who:=""
			for m:MeshInstance3D in parts:
				if not m.is_visible_in_tree(): continue
				var mat:=m.global_transform
				var plane:=mat.basis.transposed().y
				var vtx:PackedVector3Array=verts[m]
				var y:=mat.origin.y
				for v in vtx:
					var level:=plane.dot(v)+y
					if level<height:
						height=level
						who=str(m.get_index())+" at "+str(m.get_parent().get_index())
			if height<worst:
				worst=height
				time=t
			var idx:=1 if side==1 else 0
			var right:=b.arms[idx].end.global_position.distance_to(b.body.transform*Vector3(0.353*side,0.98,-0.42))
			var rear:=b.arms[1-idx].end.global_position.distance_to(b.body.transform*(b.model.rear*Vector3(side,1,1)))
			if t>=1.8 and t<=2.28: grip_error=maxf(grip_error,maxf(right,rear))
			if t>=2.31 and t<=2.59: require(b.body.position.z<=last_z+0.0001,"push direction")
			last_z=b.body.position.z
			if t>=2.32: require(absf(b.body.rotation.z)<0.01,"not upright")
			if t>0.55 and t<0.7: require(hip.y<0.4 and side*hip.x>1.5,"not detached")
			if t>1.27 and t<1.34: require(hip.y>0.78,"stand")
			if side>0 and (height< -0.003 or (t>1.79 and t<2.28 and maxf(right,rear)>0.01)):
				print("%.2f height %.3f bar %.3f seat %.3f "%[t,height,right,rear],who)
		require(total==180,"duration")
		require(jump<0.19,"jump")
		require(grip_error<0.025,"hand error")
		require(worst>=-0.004,"ground")
		print("side=",p.fall_side," peak stride ",jump," min ground ",worst," at ",time," handle/seat max ",grip_error)
	b.free()

func scene_test() -> void:
	var game:=load("res://main.tscn").instantiate() as Node
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	for start:float in [120.0,1825.0,3010.0,4199.4]:
		game.start()
		game.change("run")
		var race:Race=game.race
		var p:=race.riders[0]
		p.s=start
		p.d=4.7
		p.v=48
		p.lean=0.7
		p.snapshot()
		p.fall()
		var b:Bike=game.views[0]
		var last:=Vector3.ZERO
		var peak:=0.0
		for i in 182:
			race.tick(Orders.new())
			game.display(0.5)
			if i>0: peak=maxf(peak,b.human.global_position.distance_to(last))
			last=b.human.global_position
			if i in [24,113,150,166]:
				var hand:=b.arms[0].end.global_transform
				var chassis:=b.body.global_transform
				var cam:Transform3D=game.camera.global_transform
				var time:=p.down
				game.pause_game()
				for n in 9:
					race.tick(null)
					game.display(0.9)
				require(p.down==time and b.arms[0].end.global_transform==hand and b.body.global_transform==chassis and game.camera.global_transform==cam,"pause")
				game.change("run")
			if i<180: require(p.finish<0 and p.state!=Rider.RIDING,"finish while down")
		print("scene s=",start," max world hip movement to tick 182 = ",peak)
		require(peak<0.5 and p.falls==1,"unexpected teleport")
		game.start()
		require(not b.rider_shadow.visible and b.body.position==Vector3.ZERO and game.race.riders[0].falls==0,"restart")
	game.free()
