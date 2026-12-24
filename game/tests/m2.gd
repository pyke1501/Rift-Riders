extends SceneTree
var failed := false
func check(condition:bool,msg:String) -> void:
	if not condition:
		failed=true
		printerr("FAIL ",msg)

func _initialize() -> void:
	var p := Rider.new()
	var ai := Rider.new(1,0,-1.5)
	var r := Resolver.new()
	var riders:Array[Rider]=[p,ai]
	for side:int in [-1,1]:
		ai.d=side*1.5
		ai.balance=100
		for move:int in [-side,side]:
			p.begin(move)
			for i in 32:
				p.tick(1.0/60)
				r.strike(p,riders,[])
			check(ai.balance==(76.0 if move==side else 100.0),"direction")
	ai.balance=100
	for j in 2:
		ai.s=2 if j==0 else 0
		ai.d=1.5
		p.begin(1)
		for i in 32:
			if j==1 and i==4: ai.d=2.6
			p.tick(1.0/60)
			r.strike(p,riders,[])
	check(ai.balance==100 and p.hits==2,"miss")
	print("T03 hits=",p.hits)
	ai.d=1.5
	for move:int in [-2,-2,-1]:
		ai.begin(move)
		for i in 64:
			ai.tick(1.0/60)
			p.tick(1.0/60)
			r.strike(ai,riders,[])
	check(p.falls==1 and ai.knockouts==1,"knockdown")
	for i in 181: r.recover(p,riders,1.0/60)
	p.begin(1)
	check(p.guard>0 and p.attack==0 and p.balance==100,"guard")
	ai.begin(-1)
	for i in 64:
		ai.tick(1.0/60)
		r.strike(ai,riders,[])
		r.recover(p,riders,1.0/60)
	check(p.balance==100,"protected")
	for i in 40: r.recover(p,riders,1.0/60)
	p.begin(1)
	for i in 32:
		p.tick(1.0/60)
		r.strike(p,riders,[])
	check(ai.balance==76,"resume")
	print("T04 falls=",p.falls," return=",p.v," hits=",p.hits)
	quit(1 if failed else 0)

