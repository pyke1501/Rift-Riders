extends SceneTree

var game:Node
var failures := 0
var checks := 0
var sections := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok:bool,msg:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		print("FAIL ",msg)

func key(code:Key,down:bool) -> void:
	var e := InputEventKey.new()
	e.keycode=code
	e.pressed=down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func tap(code:Key) -> void:
	key(code,true)
	key(code,false)

func run() -> void:
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.start()
	game.change("run")
	inputs()
	hints()
	freeze()
	check(sections==3,"all sections executed")
	print("Regression checks=",checks," failures=",failures)
	quit(1 if failures else 0)

func inputs() -> void:
	for remap:bool in [false,true]:
		var keys := {"kick_l":KEY_K,"boost":KEY_B,"gas":KEY_X} if remap else {}
		game.controls.install(keys)
		for action:String in Controls.DEFAULT:
			var codes := [keys.get(action,Controls.DEFAULT[action])]
			if Controls.ALT.has(action): codes.append(Controls.ALT[action])
			for code:Key in codes:
				for held:bool in [false,true]:
					key(code,true)
					tap(KEY_ESCAPE)
					check(game.mode=="pause" and not game.controls.pending and not game.controls.pulse,"pause clears")
					if not held: key(code,false)
					tap(KEY_ENTER)
					check(game.mode=="run","resume")
					var o:Orders=game.controls.read()
					check(not o.attack and not o.boost and not o.gas and not o.brake and o.turn==0,"no stale "+action)
					if held: key(code,false)
					key(code,true)
					o=game.controls.read()
					var msg := "first "+OS.get_keycode_string(code)+" held="+str(held)
					match action:
						"boost":
							var p := Rider.new()
							p.energy=100
							p.drive(o,0,Race.STEP)
							p.drive(game.controls.read(),0,Race.STEP)
							check(p.energy==50 and p.turbo>0,msg)
						"gas": check(o.gas,msg)
						"brake": check(o.brake,msg)
						"left": check(o.turn==-1,msg)
						"right": check(o.turn==1,msg)
						_: check(o.attack=={"kick_l":-2,"kick_r":2,"punch_l":-1,"punch_r":1}[action],msg)
					check(game.controls.read().attack==0 and not game.controls.pulse,"no repeat")
					key(code,false)
	game.controls.install({})
	for mode:String in ["count","run"]:
		game.change(mode)
		key(KEY_U,true)
		game.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
		Input.action_release("kick_l")
		game.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
		check(game.mode=="pause","focus out/in "+mode)
		tap(KEY_ENTER)
		check(game.mode==mode,"resume "+mode)
		tap(KEY_U)
		check(game.controls.pending==(-2 if mode=="run" else 0),"first after lost keyup "+mode)
	game.start()
	key(KEY_W,true)
	for i in 182: game._physics_process(Race.STEP)
	check(game.race.riders[0].v>0,"countdown W")
	key(KEY_W,false)
	sections+=1

func offered(r:Race,side:int) -> int:
	return r.offer(side)

func hints() -> void:
	var r := Race.new(game.road)
	var p := r.riders[0]
	p.d=0
	for q in r.riders:
		if q!=p: q.s=100
	var b := r.riders[3]
	for side:int in [-1,1]:
		for pair:Array in [[1.5,0,3],[2,0,2],[1.5,1.22,2],[2.16,0,0],[0.75,0,3],[0.74,0,0],[1.85,1.15,3],[2.15,1.30,2],[1.5,1.31,0]]:
			b.d=pair[0]*side
			b.s=pair[1]
			r.measure()
			check(offered(r,side)==pair[2] and offered(r,-side)==0,"offer "+str(side)+" "+str(pair))
		b.d=side*1.5
		b.s=0
		for prop:String in ["state","guard","finish"]:
			var old:Variant=b.get(prop)
			b.set(prop,1)
			r.measure()
			check(not offered(r,side),"inactive "+prop)
			b.set(prop,old)
		var c := r.traffic[0]
		c.s=0
		c.d=side*0.9
		r.measure()
		check(not offered(r,side),"car")
		c.s=300
		p.begin(side)
		for i in 9:
			p.tick(Race.STEP)
			r.resolver.strike(p,r.riders,r.traffic)
		r.measure()
		check(p.spent and not offered(r,side),"busy spent")
		b.begin(-side)
		r.measure()
		check(r.warning==side and not offered(r,side),"warning during recovery")
		for i in 70:
			p.tick(Race.STEP)
			b.tick(Race.STEP)
	b.s=0
	b.d=-1.5
	r.measure()
	check(Overlay.key_hint(r,-1,{"kick_l":KEY_K})=="J / K","custom key")
	b.d=-2
	r.measure()
	check(Overlay.key_hint(r,-1,{"kick_l":KEY_K})=="K","only custom kick")
	p.energy=100
	p.drafting=true
	check(Overlay.wind_text(p)=="ĐẦY","full bar")
	var a := r.riders[1]
	a.s=0
	a.d=-1.5
	b.d=-1.5
	check(Resolver.target(p,-1,r.riders,[])==a,"stable tie")
	b.d=-1.12
	b.balance=58
	check(Resolver.target(p,-1,r.riders,[])==b,"nearest")
	p.begin(-1)
	p.clock=p.windup
	r.resolver.strike(p,r.riders,[])
	check(b.balance==34 and a.balance==100,"strike same target")
	p.attack=0
	p.begin(1)
	check(p.hit_side==-1 and not r.offer(1),"original direction")
	sections+=1

func freeze() -> void:
	game.start()
	game.change("run")
	var r:Race=game.race
	r.riders[0].v=50
	r.riders[1].v=47
	r.traffic[0].s=70
	r.tick(Orders.new())
	game.display(0.5)
	tap(KEY_ESCAPE)
	for mode:String in ["pause","results"]:
		if mode=="results": game.change(mode)
		game.display(0.05)
		var nodes:Array[Node3D]=[game.views[0],game.views[1],game.cars[0],game.camera]
		var poses:Array[Transform3D]=[]
		for n in nodes: poses.append(n.global_transform)
		var fov:float=game.camera.fov
		game.display(0.95)
		for i in nodes.size():
			var drift := poses[i].origin.distance_to(nodes[i].global_position)
			print(mode," node ",i," drift ",drift)
			check(drift<=0.001 and poses[i].basis.is_equal_approx(nodes[i].global_basis),"locked "+mode+str(i))
		check(absf(game.camera.fov-fov)<=0.01,"locked fov "+mode)
	game.start()
	game.change("run")
	game.race.riders[0].v=50
	var fovs := []
	for fps:int in [30,60,144]:
		game.camera.fov=40
		for i in fps/6: game._process(1.0/fps)
		fovs.append(game.camera.fov)
	print("FOV 1/6s ",fovs)
	var avatar:Bike=game.views[0]
	var max_gap := 0.0
	for move:int in [-2,-1,1,2]:
		var driver := Rider.new()
		driver.begin(move)
		driver.v=50
		for i in 58:
			driver.tick(Race.STEP)
			avatar.pose(driver,game.road)
			for limb:Bike.Limb in avatar.arms+avatar.legs:
				check(absf(limb.upper.position.distance_to(limb.lower.position)-limb.a)<0.0001 and absf(limb.lower.position.distance_to(limb.end.position)-limb.b)<0.0001,"bone length")
			for k in 2:
				if (2*k-1)==move: continue
				var grip := avatar.body.to_local(avatar.arms[k].end.global_position)
				max_gap=maxf(max_gap,grip.distance_to(Vector3((2*k-1)*0.353,0.98,-0.42)))
	print("Max grip gap ",max_gap)
	check(max_gap<0.002,"handlebar")
	game.change("title")
	game.display(1.0)
	check(game.camera.fov==40,"menu lens")
	game.start()
	check(game.camera.fov==59,"new lens")
	check(fovs.max()-fovs.min()<0.1 and fovs.min()>50,"delta FOV")
	sections+=1

