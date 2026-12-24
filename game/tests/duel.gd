extends SceneTree
# Use live InputMap events. Only this standalone test can schedule maneuvers.
var game:Node
var failures := 0
var graphics := false
var folder := ""
var selected := 0
var completed := 0
var pressed := {}

func _initialize() -> void:
	call_deferred("run")

func check(ok:bool,msg:String) -> void:
	if not ok:
		failures+=1
		print("FAIL ",msg)

func key(code:Key,down:bool) -> void:
	if pressed.get(code,false)==down: return
	pressed[code]=down
	var e := InputEventKey.new()
	e.keycode=code
	e.pressed=down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func setup(mirror:bool=false) -> Race:
	for code:Key in pressed.keys(): key(code,false)
	game.start()
	game.change("run")
	game.camera.fov=63.34
	game.resume_time=-1.0
	var r:Race=game.race
	r.time=16
	for p in r.riders:
		p.s=620.0+[0,27,23,0.42,-9,-13][p.id]
		p.d=[1.5,3.5,0.0,0,0.0,3.5][p.id]
		if mirror: p.d=3-p.d
		p.v=145/3.6
		p.snapshot()
		r.pilots[p.id].delayed=0
		r.pilots[p.id].cooldown=0.8
	for c in r.traffic:
		c.s+=400
		c.snapshot()
	r.traffic[0].s=681
	r.traffic[0].d=1.5
	r.traffic[0].snapshot()
	r.measure()
	return r

func snap(label:String) -> void:
	# Do not count a focus-loss frame as an image of the requested tick.
	for attempt in 6:
		game.mode="run"
		game.race.paused=false
		game.resume_time=-1.0
		game.display(1.0,0)
		game.panel.queue_redraw()
		await RenderingServer.frame_post_draw
		if game.mode=="run": break
	check(game.mode=="run","capture interrupted")
	check(root.get_texture().get_image().save_png(folder+label+".png")==OK,label)

func _input(event:InputEvent) -> bool:
	if event is InputEventKey and event.pressed and not event.echo:
		selected=event.keycode
	return false

func run() -> void:
	graphics=DisplayServer.get_name()!="headless"
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.controls.install({})
	game.data.keys={}
	game.data.hints=false
	game.set_physics_process(false)
	game.set_process(false)
	if graphics:
		game.data.hd="--hd" in OS.get_cmdline_user_args()
		game.apply_screen()
		folder=ProjectSettings.globalize_path("res://")+"../.work/012/"+("1080/" if game.data.hd else "720/")
		DirAccess.make_dir_recursive_absolute(folder)
		setup()
		await process_frame
		await snap("decision")
		if not "--left-kick" in OS.get_cmdline_user_args():
			while selected not in [KEY_U,KEY_J]: await process_frame
			key(selected,false)
	await maneuver("kick",KEY_J if selected==KEY_J else KEY_U)
	await maneuver("coast",0)
	await maneuver("right",0)
	extra()
	check(completed==4,"duel runs")
	print("Duel failures=",failures)
	quit(1 if failures else 0)

func maneuver(label:String,attack:int) -> void:
	var r := setup()
	var p := r.riders[0]
	var b := r.riders[3]
	var truck := r.traffic[0]
	var impact := -100
	var start_hits:int=game.sound.hit_cues
	var bumped := false
	check(r.order().find(p)==3 and is_equal_approx(p.v*3.6,145),"fixture")
	if attack: key(attack,true)
	for i in 390:
		if game.mode=="pause":
			game.mode="run"
			r.paused=false
		var target := 1.5
		if label=="right":
			target=4.22
			key(KEY_W,true)
		elif label=="coast":
			if i>=53: target=-1.2
			key(KEY_W,i>=103)
		else:
			if i>=23: target=-1.05
			key(KEY_W,i>=25)
		var steer := (target-p.d)*4-p.lateral*0.82
		key(KEY_A,steer< -0.62)
		key(KEY_D,steer>0.62)
		r.tick(game.controls.read())
		if p.hits>0 and impact<0:
			impact=i
			check(b.balance==(76.0 if attack==KEY_J else 58.0),"Bao balance")
		if i-impact in [0,1,3,4,6]:
			game.display(1,0)
			var bike:Bike=game.views[0]
			var tip := bike.arms[0].end if attack==KEY_J else bike.legs[0].end
			var old:=r.road.frame(p.hit_point.x,p.hit_point.y).origin+Vector3.UP*p.hit_local.y
			var gap := tip.global_position.distance_to(old)
			print("Tip to moving flank ",tip.global_position.distance_to(bike.burst.global_position))
			print("Impact tick ",i," +",i-impact," balance ",b.balance," gap to historical point=",snappedf(gap,0.001)," hits ",p.hits)
			check(bike.burst.visible and p.hits==1 and not r.offer(-1),"impact")
			if graphics: await snap("hit_"+str(i-impact))
		if i in [20,33] and label=="kick" and graphics: await snap("kick" if i==20 else "decision_after")
		if i in [0,16,33,65,99]:
			print(label," at ",i," s/d %.2f/%.2f gap %.2f rank %d"%[p.s,p.d,truck.s-p.s,r.order().find(p)+1])
		game.sound.mix(p,true,7)
		if p.bumps>0 and not bumped:
			print("First contact ",label," t=",r.time-16," gap ",truck.s-p.s)
			bumped=true
		if p.s>truck.s+5 or p.falls>0 or (p.bumps>0 and absf(p.s-truck.s)<5):
			if graphics: await snap("end_"+label)
			break
	if attack:
		check(p.hits==1 and p.attack_id==1 and impact>=0,"held kick")
		check(game.sound.hit_cues-start_hits==p.hits+p.received,"one sound/event")
	check(p.s>truck.s+5 or p.bumps>0 or p.falls>0,"pass or contact")
	print("Outcome ",label," t=%.3f s=%.2f d=%.2f truck=%.2f rank=%d falls=%d bumps=%d hits=%d received=%d"%[r.time-16,p.s,p.d,truck.s,r.order().find(p)+1,p.falls,p.bumps,p.hits,p.received])
	completed+=1

func extra() -> void:
	var r := setup(true)
	key(KEY_O,true)
	for i in 42: r.tick(game.controls.read())
	check(r.riders[0].hits==1 and r.riders[3].balance==58,"right kick")
	r=setup()
	var p := r.riders[0]
	var b := r.riders[3]
	b.s=p.s+1.1
	check(p.in_range(b,-2),"start in range")
	key(KEY_S,true)
	key(KEY_U,true)
	for i in 32: r.tick(game.controls.read())
	game.display(1,0)
	check(p.hits==0 and p.flash==0 and not game.views[0].burst.visible,"brake miss")
	r=setup()
	p=r.riders[0]
	b=r.riders[3]
	var car := r.traffic[0]
	car.s=p.s
	car.d=0.7
	key(KEY_U,true)
	p.begin(game.controls.read().attack)
	for i in 24:
		p.tick(Race.STEP)
		r.resolver.strike(p,r.riders,r.traffic)
	check(p.hits==0 and not r.offer(-1),"blocked")
	car.s=681
	b.begin(1)
	r.measure()
	check(Overlay.key_hint(r,-1,{})=="NÉ !","warning while attacking")
	r=setup()
	p=r.riders[0]
	b=r.riders[3]
	p.begin(-1)
	b.begin(1)
	p.clock=p.windup
	b.clock=b.windup
	for q:Rider in [p,b]: r.resolver.strike(q,r.riders,r.traffic)
	for i in 3: game.sound.mix(p,true,7)
	check(game.sound.hit_cues==2 and p.flash>0 and p.hurt>0 and p.hit_side==-1 and p.hurt_side==-1,"trade")
	r=setup()
	game.display(1.0,0)
	check(not game.views[0].burst.visible and not game.views[0].streak.visible,"clear effects")
	completed+=1
