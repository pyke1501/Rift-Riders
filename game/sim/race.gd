class_name Race
extends RefCounted
const STEP := 1.0/60
var road:Road
var riders:Array[Rider]=[]
var pilots:Array[Pilot]=[]
var traffic:Array[Rider]=[]
var all:Array[Rider]=[]
var resolver := Resolver.new()
var time := 0.0
var paused := false
var lock := 0.0
var near_s := 0.0
var chances := 0
var in_reach := false
var warning := 0
var warnings := 0
const PUNCH := 1
const KICK := 2
var hint_left := false
var hint_right := false

func _init(track:Road,seed_value:int=42) -> void:
	road=track
	for i in 6:
		var p := Rider.new(i,[0,11,9,6,4,1.7][i],[1.65,0.0,1.65,0.0,1.65,0.0][i])
		riders.append(p)
		pilots.append(Pilot.new(i,seed_value))
		pilots[i].target=p.d
	var rng := RandomNumberGenerator.new()
	rng.seed=seed_value
	# Place all traffic before the countdown. Timed gaps relative to a 46 m/s field.
	for j in 16:
		var meet := 530.0+218*j+rng.randf_range(-36,36)
		if j in [6,8]: continue
		var oncoming := j%3==1
		var truck := j%4==0
		var speed := -rng.randf_range(15,21.8) if oncoming else (16.0 if truck else 20.0)
		var lane := -3.5 if oncoming else (0.0 if j%2==0 else 3.5)
		var c := Rider.new(100+j,maxf(360,meet-speed*(meet/46+4)),lane)
		c.v=speed
		c.car=true
		c.length=7.8 if truck else 4.45
		c.width=2.43 if truck else 1.85
		traffic.append(c)
	all.assign(riders+traffic)

func tick(player:Orders) -> void:
	if paused: return
	var dt := STEP
	lock-=dt
	var commands:Array[Orders]=[]
	for p in all: p.snapshot()
	for p in riders:
		var o := player if p.id==0 and player!=null else pilots[p.id].decide(p,riders,traffic,road,dt,lock<=0)
		if p.id!=0 and o.attack!=0 and p.in_range(riders[0],o.attack): lock=2.1
		commands.append(o)
	for p in riders: p.draft(riders,dt)
	for c in traffic:
		c.s+=c.v*dt
	for p in riders:
		if p.finish>=0: continue
		p.tick(dt)
		resolver.recover(p,all,dt)
		if p.state!=Rider.RIDING: continue
		var o := commands[p.id]
		p.begin(o.attack)
		p.drive(o,road.curvature(p.s),dt)
	for p in riders:
		for q in all:
			if q.id<=p.id: continue
			if absf(q.s-p.s)<8 or absf(q.last_s-p.last_s)<8 or not resolver.contacts.is_empty():
				resolver.contact(p,q)
	for p in riders: resolver.strike(p,riders,traffic)
	# A crash in the crossing tick takes precedence over finishing.
	for p in riders:
		if p.finish<0 and p.s>=Road.LENGTH:
			if p.state==Rider.RIDING:
				p.finish=time+dt*clampf((Road.LENGTH-p.last_s)/maxf(0.000001,p.s-p.last_s),0,1)
				p.attack=0
			else: p.s=Road.LENGTH-0.02
	time+=dt
	measure()

func measure() -> void:
	var p := riders[0]
	var near := false
	hint_left=false
	hint_right=false
	warning=0
	warnings=0
	for q in riders:
		if p==q or q.finish>=0: continue
		if absf(q.s-p.s)<14: near=true
		if p.in_range(q,-2): hint_left=true
		if p.in_range(q,2): hint_right=true
		if q.attack and q.clock<q.windup and absf(q.s-p.s)<3 and (p.d-q.d)*q.attack>0 and absf(q.d-p.d)<3:
			warning=int(signf(q.d-p.d))
			warnings|=1 if warning<0 else 2
	if near and p.finish<0: near_s+=STEP
	if not in_reach and (hint_left or hint_right): chances+=1
	in_reach=hint_left or hint_right

func danger(side:int) -> bool:
	return (warnings & (1 if side<0 else 2))!=0

# Geometry counters above remain comparable with 0.1. HUD availability is narrower.
func offer(side:int) -> int:
	var p := riders[0]
	if danger(side) or p.flash>0 or p.hurt>0 or not p.can_begin(side): return 0
	var bits := 0
	if Resolver.target(p,side,riders,traffic): bits|=PUNCH
	if Resolver.target(p,2*side,riders,traffic): bits|=KICK
	return bits

func order() -> Array[Rider]:
	var list := riders.duplicate()
	list.sort_custom(func(a:Rider,b:Rider) -> bool:
		if a.finish>=0 and b.finish>=0: return a.finish<b.finish if a.finish!=b.finish else a.id<b.id
		if a.finish>=0 or b.finish>=0: return a.finish>=0
		return a.s>b.s if a.s!=b.s else a.id<b.id)
	return list
