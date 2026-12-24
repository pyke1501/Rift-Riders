extends SceneTree
var errors:=0
var game:Node

func expect(ok:bool,label:String) -> void:
	if not ok:
		errors+=1
		if errors<10: printerr("FAIL ",label)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.start()
	for b:Bike in game.views: exercise(b)
	accidents()
	var shots:=preload("res://view/capture_queue.gd").new()
	expect(shots.accept(0) and not shots.accept(20000),"debounce")
	var image:=Image.create(48,48,false,Image.FORMAT_RGB8)
	for i in 3: shots.enqueue(image.duplicate(),"qa",i,0,0)
	shots.finish()
	expect(shots.completed==2 and shots.rejected==2 and shots.errors==0,"bound and drain")
	print("Fleet failures=",errors)
	quit(1 if errors else 0)

func exercise(b:Bike) -> void:
	var hands:=0.0
	var toe:=0.0
	var knee:=10.0
	var gap:=10.0
	var swing:=10.0
	var forearm:=10.0
	for state:int in range(9):
		var p:=Rider.new()
		p.v=0 if state==0 else 49
		p.braking=state==1
		p.lean=1 if state==2 else (-1 if state==3 else 0)
		p.turbo=1 if state==4 else 0
		if state>=5: p.begin([-2,-1,1,2][state-5])
		for tick in (58 if state>=5 else 1):
			p.tick(Race.STEP)
			b.pose(p)
			for i in 2:
				var side:=i*2-1
				var mirror:=Vector3(side,1,1)
				var grip:=b.human.transform*b.arms[i].end.position
				var leg:=b.human.transform*b.legs[i].lower.position
				var ankle:=b.human.transform*b.legs[i].end.position
				var elbow:=b.human.transform*b.arms[i].lower.position
				if p.attack!=side: hands=maxf(hands,grip.distance_to(b.model.bar*mirror))
				if p.attack!=side*2: toe=maxf(toe,ankle.distance_to(b.model.peg*mirror))
				knee=minf(knee,absf(leg.x))
				forearm=minf(forearm,absf(elbow.x))
				var closest:=Geometry3D.get_closest_point_to_segment(ankle,Vector3(0.254*side,0.296,0.47),b.model.exhaust*mirror)
				gap=minf(gap,ankle.distance_to(closest))
	for side:int in [-1,1]:
		var p:=Rider.new(b.model.id,120,-6.3*side)
		p.fall()
		expect(p.fall_side==side,"rail")
		for i in range(156,181):
			p.down=i*Race.STEP
			b.pose(p)
			var foot:=b.human.transform*b.legs[int(side<0)].end.position
			if foot.z+0.079>0.39 and foot.z-0.238<b.model.tail.z+0.06 and absf(foot.x)<b.model.tail.x+0.065:
				swing=minf(swing,foot.y-0.092-b.model.tail.y-0.08)
	print("Model ",b.model.id," hand ",hands," peg ",toe," swing clearance ",swing," ankle/pipe axis ",gap," knee x ",knee," elbow x ",forearm)
	expect(hands<=0.002 and toe<0.002 and swing>0 and swing<1 and gap>0.16,"fittings")
	expect(knee>0.145 and forearm>0.15,"joint centers")

func accidents() -> void:
	var r:=Resolver.new()
	for move:int in [-2,1]:
		var p:=Rider.new(0,100,0)
		var q:=Rider.new(1,100,signi(move)*1.2)
		p.begin(move)
		p.clock=p.windup
		q.turbo=1
		q.begin(-move)
		q.balance=20
		r.strike(p,[p,q],[])
		r.strike(p,[p,q],[])
		expect(q.falls==1 and q.turbo==0 and q.attack==0 and p.hits==1,"knockout")
	var a:=Rider.new(0,3100,0)
	var b:=Rider.new(1,3100,0)
	a.v=49
	b.v=27
	r.contact(a,b)
	expect(a.falls==1 and b.falls==1,"double")
	var truck:=Rider.new(101,3100,0)
	truck.car=true
	truck.length=7.8
	truck.width=2.43
	truck.v=16
	var c:=Rider.new(2,3100,0)
	c.v=47
	r.contact(c,truck)
	r.contact(c,a)
	expect(c.falls==1 and c.bumps==1,"truck and chain")
	var crowd:Array[Rider]=[c]
	for x:float in [0,3.5,1.75,4.65,-0.82]:
		crowd.append(Rider.new(50,3100,x))
	for i in 181:
		c.tick(Race.STEP)
		r.recover(c,crowd,Race.STEP)
	expect(c.s<3100 and absf(c.s+c.visual_shift().x-3100)<0.001,"landing")
	for i in 90:
		c.tick(Race.STEP)
		r.recover(c,crowd,Race.STEP)
	var old:=Vector2(c.s,c.d)
	crowd.append(Rider.new(51,c.s,c.d))
	r.recover(c,crowd,Race.STEP)
	expect(c.guard==0 and Vector2(c.s,c.d)!=old and (Vector2(c.s,c.d)+c.visual_shift()).distance_to(old)<0.001,"guard exit")
	print("Relocation ",old," -> ",Vector2(c.s,c.d)," offset ",c.visual_shift())
	game.start()
	game.change("run")
	var p:Rider=game.race.riders[0]
	var player:Bike=game.views[0]
	p.fall()
	p.down=0.62
	game.display(1)
	var hip:=player.human.global_transform
	game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	game.display(0.15)
	expect(game.mode=="pause" and player.human.global_transform==hip,"focus pose")
	game.change("results")
	game.display(0)
	expect(player.human.global_transform==hip,"results pose")
	game.change("title")
	game.display(1)
	expect(not player.rider_shadow.visible and player.body.position==Vector3.ZERO,"menu clear")
