class_name Rider
extends RefCounted
enum {RIDING, FALLING, RECOVERING}
var spec := BikeTuning.new()
var id:int
var s := 0.0
var d := 0.0
var last_s := 0.0
var last_d := 0.0
var v := 0.0
var lateral := 0.0
var lean := 0.0
var braking := false
var slowing := false
var distance := 0.0
var energy := 0.0
var turbo := 0.0
var drafting := false
var state := RIDING
var finish := -1.0
var width := spec.width_m
var length := spec.length_m

func _init(index:int=0,along:float=0,side:float=0) -> void:
	id=index
	s=along
	d=side
	snapshot()

func snapshot() -> void:
	last_s=s
	last_d=d

func drive(o:Orders,k:float,dt:float) -> void:
	braking=o.brake
	slowing=o.brake or (not o.gas and turbo<=0 and v>2)
	if o.boost and energy>=50 and turbo<=0:
		energy-=50
		turbo=spec.boost_s
	var cap := spec.boost_mps if turbo>0 else spec.top_mps
	var pull := spec.pull_mps2*(1.0-0.81*pow(v/cap,1.5))
	if o.brake: v=maxf(0,v-spec.brake_mps2*dt)
	elif v>cap: v=move_toward(v,cap,6*dt)
	elif o.gas or turbo>0: v=minf(cap,v+(pull+ (13 if turbo>0 else 0))*dt)
	else: v=maxf(0,v-spec.drag_mps2*dt)
	turbo=maxf(0,turbo-dt)
	if absf(d)>5.25: v=move_toward(v,minf(16,v),18*dt)
	var steer := o.turn*minf(1,v/6)
	var drift := clampf(k*v*v*spec.grip_s,-6.8,6.8)
	if stun>0: steer*=0.3
	var desired := steer*spec.steer_mps-drift
	lateral=move_toward(lateral,desired,spec.lateral_mps2*dt*(0.56 if stun>0 else 1.0))
	d=clampf(d+lateral*dt,-spec.edge_m,spec.edge_m)
	if absf(d)>=spec.edge_m: lateral=0
	lean=move_toward(lean,steer,4.8*dt)
	s+=v*dt
	distance+=v*dt

var fight := CombatTuning.new()
var balance := 100.0
var quiet := 0.0
var hurt := 0.0
var flash := 0.0
var stun := 0.0
var guard := 0.0
var down := 0.0
# Read-only animation inputs retained after gameplay velocity has been reset.
var fall_side := 1
var fall_lean := 0.0
var fall_speed := 0.0
var landing_delta := Vector2.ZERO
var landing_blend := 0.0

func remember_landing(old_s:float,old_d:float) -> void:
	landing_delta=Vector2(old_s-s,old_d-d)
	landing_blend=0.36 if landing_delta.length_squared()>0.0001 else 0.0

func visual_shift(alpha:float=1.0) -> Vector2:
	if landing_blend<=0: return Vector2.ZERO
	return landing_delta*smoothstep(0.0,0.36,landing_blend+(1-alpha)/60.0)

var attack := 0
var attack_id := 0
var spent := false
var windup := 0.0
var clock := 0.0
var hits := 0
var received := 0
var hit_side := 0
var hurt_side := 0
var hit_point := Vector2.ZERO # s,d at the contact tick
var hit_move := 0
var hit_target := -1
var hit_serial := -1
var hit_local := Vector3.ZERO
var hit_offset := Vector2.ZERO
var knockouts := 0
var falls := 0
var bumps := 0
var car := false

func live() -> bool:
	return state==RIDING and guard<=0 and finish<0

func in_range(q:Rider,move:int) -> bool:
	var dx := (q.d-d)*signi(move)
	var n := absi(move)-1
	return live() and q.live() and dx>=0.75 and dx<=fight.reach_m[n] and absf(q.s-s)<=fight.along_m[n]

func can_begin(move:int) -> bool:
	return attack==0 and live() and absi(move) in [1,2]

func begin(move:int) -> void:
	if not can_begin(move): return
	attack_id+=1
	attack=move
	clock=0
	spent=false
	windup=fight.windup_s[absi(move)-1] if id==0 else fight.ai_warning_s

func tick(dt:float) -> void:
	landing_blend=maxf(0,landing_blend-dt)
	quiet+=dt
	flash=maxf(0,flash-dt)
	hurt=maxf(0,hurt-dt)
	stun=maxf(0,stun-dt)
	if quiet>3 and state==RIDING: balance=minf(100,balance+10*dt)
	if attack!=0:
		clock+=dt
		var n := absi(attack)-1
		if clock>=windup+fight.active_s[n]+fight.recovery_s[n]-0.000001: attack=0

func fall() -> void:
	if not live(): return
	fall_lean=lean
	fall_speed=clampf(v/53.0,0,1)
	# Keep the rider inside the barriers, even after a hit on the shoulder.
	if absf(d)>3.55:
		fall_side=-int(signf(d))
	elif absf(lateral)>1:
		fall_side=int(signf(lateral))
	else:
		fall_side=-1 if lean<0 else 1
	state=FALLING
	falls+=1
	down=0
	attack=0
	v=0
	lateral=0
	lean=0
	turbo=0
	drafting=false

func draft(group:Array[Rider],dt:float) -> void:
	drafting=false
	if v<=70.0/3.6 or state!=RIDING: return
	for q in group:
		if q.live() and q.v>0 and q.s-s>=4 and q.s-s<=14 and absf(q.d-d)<1.1:
			energy=minf(100,energy+30*dt)
			drafting=true
			return
