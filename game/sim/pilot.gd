class_name Pilot
extends Resource
const NAMES := ["BẠN","KHA","YẾN","BẢO","LAM","VŨ"]
const COLORS := ["00efcd","ff5742","ffb326","ba79ff","72d85c","368bff"]
const LANES := [-3.6,-2.35,-1.0,0.25,1.65,3.1,4.41]
@export var cruise_mps := 47.0
@export var caution_s := 1.8
@export var reaction_s := 0.17
@export var aggression := 0.3
var target := 0.0
var cooldown := 0.0
var think := 0.0
var desired := 0.0
var delayed := 0.0
var rng := RandomNumberGenerator.new()

func _init(i:int=0,seed_value:int=1) -> void:
	rng.seed=seed_value*101+i
	cruise_mps=[48.0,49.1,48.0,46.8,45.7,47.45][i]+rng.randf_range(-0.5,0.5)
	aggression=[0.0,0.27,0.31,0.88,0.12,0.41][i]
	reaction_s=[0.12,0.12,0.18,0.15,0.21,0.14][i]
	caution_s=[1.9,1.68,1.75,1.57,2.4,1.82][i]
	delayed=[0,0.24,0.31,0.29,0.39,0.28][i]

func decide(p:Rider,group:Array[Rider],traffic:Array[Rider],road:Road,dt:float,can_target:bool) -> Orders:
	var o := Orders.new()
	delayed-=dt
	cooldown-=dt
	think-=dt
	if delayed>0 or p.state!=Rider.RIDING: return o
	if think<=0:
		think=reaction_s
		var k := maxf(absf(road.curvature(p.s+p.v*0.8)),absf(road.curvature(p.s+p.v*1.5)))
		desired=minf(cruise_mps+sin(p.s/143.0+p.id)*1.3,sqrt(9.0/maxf(k,0.0001)))
		if p.s<380 and p.id!=0: desired=minf(desired,41.2+p.id*0.33)
		var preferred := [-0.1,3.5,0.0,1.6,3.5,0.0][p.id] as float
		var nearby:Array[Rider]=[]
		var hazard := false
		for c in traffic:
			var ds := c.s-p.s
			if ds < -6 or ds>maxf(10,(p.v-c.v)*caution_s+12): continue
			nearby.append(c)
			if absf(c.d-p.d)<1.75:
				hazard=true
				if ds>0 and ds<(p.v-c.v)*0.73+5: desired=minf(desired,maxf(18,c.v))
		var score := INF
		for x:float in LANES:
			var cost := absf(x-preferred)*0.42+absf(x-p.d)*0.42+absf(x-target)*0.22
			if x < -1.75: cost+=2
			for c in nearby:
				if absf(x-c.d)<c.width/2+0.78: cost+=70
				if (p.d-c.d)*(x-c.d)<0 and c.s-p.s<9: cost+=100
			for q in group:
				if q==p or not q.live(): continue
				var ds := q.s-p.s
				if ds < -4 or ds>24: continue
				var gap := absf(q.d-x)
				if gap<1.06 and ds>=-3 and ds<maxf(3.5,(p.v-q.v)*1.1+3.5): cost+=22
				elif not hazard and p.id==5 and ds>5 and ds<14 and gap<0.94: cost-=3.6
				elif not hazard and absf(ds)<4 and gap>1.15 and gap<1.88 and (q.id!=0 or can_target):
					cost-=aggression*3.1
			if cost<score:
				score=cost
				target=x
		if not hazard and cooldown<=0 and p.live() and p.attack==0:
			for q in group:
				if q==p or (q.id==0 and not can_target): continue
				var move := signf(q.d-p.d)
				if p.in_range(q,int(move)*2) and absf(q.s-p.s+(q.v-p.v)*0.39)<1.52 and rng.randf()<aggression:
					o.attack=int(move)*(2 if rng.randf()<0.55 else 1)
					cooldown=rng.randf_range(1.3,2.7)
					break
		o.boost=p.energy>=50 and p.v>37 and k<0.0023 and not hazard
	var drift := road.curvature(p.s+p.v*0.08)*p.v*p.v*p.spec.grip_s
	o.turn=clampf(((target-p.d)*3.4-p.lateral*0.36+drift)/p.spec.steer_mps,-1,1)
	o.gas=p.v<desired or p.turbo>0
	o.brake=p.v>desired+2.4 and p.turbo<=0
	return o

