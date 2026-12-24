class_name Resolver
extends RefCounted
var contacts := {}
var events := 0
var collisions := 0

func swept(a:Rider,b:Rider) -> bool:
	var start := Vector2(a.last_d-b.last_d,a.last_s-b.last_s)
	var delta := Vector2(a.d-b.d,a.s-b.s)-start
	var extent := Vector2(a.width+b.width,a.length+b.length)*0.5
	var enter := 0.0
	var leave := 1.0
	for i in 2:
		if absf(delta[i])<0.00001:
			if absf(start[i])>extent[i]: return false
		else:
			var t0 := (-extent[i]-start[i])/delta[i]
			var t1 := (extent[i]-start[i])/delta[i]
			enter=maxf(enter,minf(t0,t1))
			leave=minf(leave,maxf(t0,t1))
	return enter<=leave

func contact(a:Rider,b:Rider) -> void:
	var key := a.id*10000+b.id
	if not a.live() or not b.live() or not swept(a,b):
		contacts.erase(key)
		return
	var side := 1 if a.last_d>=b.last_d else -1
	var gap := (a.width+b.width)*0.5
	var push := maxf(0,gap-absf(a.d-b.d))*(1.0 if b.car else 0.5)
	a.d=clampf(a.d+side*push,-6.35,6.35)
	if not b.car: b.d=clampf(b.d-side*push,-6.35,6.35)
	if contacts.has(key): return
	contacts[key]=true
	collisions+=1
	var heavy := absf(a.v-b.v)>12 and absf(a.last_d-b.last_d)<gap*0.79
	for p:Rider in [a,b]:
		if p.car: continue
		p.bumps+=1
		if heavy: p.fall()
		else:
			p.v*=0.86
			p.lateral=side*(3.7 if p==a else -3.7)
			p.stun=0.23

# A strict distance improvement preserves race order on ties.
static func target(p:Rider,move:int,riders:Array[Rider],cars:Array[Rider]) -> Rider:
	var best:Rider
	var dist := INF
	for q in riders:
		if not p.in_range(q,move): continue
		var ds := absf(q.s-p.s)
		var dx := absf(q.d-p.d)
		if dx*dx+ds*ds>=dist: continue
		var blocked := false
		for c in cars:
			if absf(c.s-p.s)<c.length/2+0.65 and (c.d-p.d)*(c.d-q.d)<=0:
				blocked=true
				break
		if not blocked:
			best=q
			dist=dx*dx+ds*ds
	return best

func strike(p:Rider,riders:Array[Rider],cars:Array[Rider]) -> void:
	if not p.live() or p.attack==0 or p.spent: return
	var n := absi(p.attack)-1
	if p.clock<p.windup or p.clock>=p.windup+p.fight.active_s[n]: return
	var best := target(p,p.attack,riders,cars)
	if not best: return
	events+=1
	p.spent=true
	p.hits+=1
	p.hit_side=signi(p.attack)
	p.hit_move=p.attack
	p.hit_target=best.id
	p.hit_serial=p.attack_id
	p.hit_local=Vector3(-p.hit_side*best.width*0.36,0.94 if n==1 else 1.23,0)
	p.hit_point=Vector2(best.s,best.d-p.hit_side*best.width*0.36)
	p.hit_offset=p.hit_point-Vector2(p.s,p.d)
	best.received+=1
	best.hurt_side=-p.hit_side
	p.flash=0.21
	best.hurt=0.33
	best.quiet=0
	best.balance=maxf(0,best.balance-p.fight.damage[n])
	best.stun=0.14+0.09*n
	best.lateral=signi(p.attack)*p.fight.shove_mps[n]
	best.v=maxf(0,best.v-1.2-n)
	if best.balance<=0:
		best.fall()
		p.knockouts+=1

func clear_at(p:Rider,along:float,side:float,others:Array[Rider]) -> bool:
	for q in others:
		if q==p or q.finish>=0: continue
		if absf(q.s-along)<q.length/2+2 and absf(q.d-side)<q.width/2+0.68: return false
	return true

func relocate(p:Rider,others:Array[Rider]) -> void:
	for back in 50:
		for x:float in [0,3.5,1.75,4.65,-0.82]:
			if clear_at(p,p.s-back*3,x,others):
				var original_s:=p.s
				var original_d:=p.d
				p.s-=back*3
				p.d=x
				p.remember_landing(original_s,original_d)
				p.snapshot()
				return

func recover(p:Rider,others:Array[Rider],dt:float) -> void:
	if p.state!=Rider.RIDING:
		p.down+=dt
		if p.down>1.16: p.state=Rider.RECOVERING
		if p.down>=3:
			relocate(p,others)
			p.state=Rider.RIDING
			p.guard=p.fight.safe_s
			p.v=12.5
			p.balance=100
			p.down=0
	elif p.guard>0:
		p.guard=maxf(0,p.guard-dt)
		if p.guard<=0 and not clear_at(p,p.s,p.d,others): relocate(p,others)
