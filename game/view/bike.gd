class_name Bike
extends Node3D
const INK := Color("17182a")
const RUBBER := Color("11131e")
const STEEL := Color("a4b6c7")
const WHITE := Color("fff4db")
const GOLD := Color("ffab35")
const RecoveryPose = preload("res://view/recovery_pose.gd")
var ground:MeshInstance3D
var rider_shadow:MeshInstance3D
var body := Node3D.new()
var human := Node3D.new()
var wheels:Array[MeshInstance3D]=[]
var arms:Array[Limb]=[]
var legs:Array[Limb]=[]
var burst:MeshInstance3D
var streak:MeshInstance3D

# Two rigid segments. A pole vector chooses the elbow or knee side of the bend.
class Limb:
	var upper:MeshInstance3D
	var lower:MeshInstance3D
	var end:MeshInstance3D
	var a:float
	var b:float

	func _init(parent:Node3D,leg:bool,color:Color,trim:Color) -> void:
		a=0.425 if leg else 0.292
		b=0.438 if leg else 0.302
		var radius := 0.101 if leg else 0.077
		var f := Facets.new()
		f.tube(Vector3.ZERO,Vector3.UP*a,radius*1.15,radius*0.87,INK if leg else color)
		f.tube(Vector3.UP*a*0.17,Vector3.UP*a*0.35,radius*1.16,radius*1.10,trim)
		upper=f.mount(parent)
		f=Facets.new()
		f.tube(Vector3.DOWN*0.032,Vector3.UP*b,radius*0.94,radius*0.67,Color("303249") if leg else WHITE)
		f.tube(Vector3.DOWN*0.04,Vector3.UP*0.067,radius*0.91,radius,INK)
		f.tube(Vector3.UP*b*0.68,Vector3.UP*b*0.87,radius*0.83,radius*0.76,color)
		lower=f.mount(parent)
		f=Facets.new()
		if leg:
			f.tube(Vector3(0,0,0.05),Vector3(0,-0.028,-0.17),0.079,0.068,WHITE)
			f.box(Vector3(0,-0.066,-0.063),Vector3(0.135,0.039,0.239),INK)
			f.box(Vector3(0,0.006,0.07),Vector3(0.11,0.04,0.024),color)
		else:
			f.tube(Vector3.DOWN*0.069,Vector3.UP*0.064,0.076,0.073,INK)
			f.tube(Vector3.UP*0.046,Vector3.UP*0.079,0.074,0.056,trim)
		end=f.mount(parent)

	func solve(origin:Vector3,goal:Vector3,pole:Vector3,rotation:Basis) -> void:
		var axis := (goal-origin).normalized()
		var d := clampf(goal.distance_to(origin),absf(a-b)+0.001,a+b-0.0005)
		var along := (a*a-b*b+d*d)/(2*d)
		var bend := pole.slide(axis)
		if bend.length_squared()<0.0001: bend=Vector3.UP.slide(axis)
		var joint := origin+axis*along+bend.normalized()*sqrt(maxf(0,a*a-along*along))
		var tip := origin+axis*d
		upper.transform=Transform3D(Basis(Quaternion(Vector3.UP,(joint-origin).normalized())),origin)
		lower.transform=Transform3D(Basis(Quaternion(Vector3.UP,(tip-joint).normalized())),joint)
		end.transform=Transform3D(rotation,tip)

var light:MeshInstance3D
var paint:Color
const Livery:=preload("res://view/livery.gd")
var model:Livery
var detail:MeshInstance3D
static var shared_shadows:Array[Mesh]=[]

func build(color:Color,index:int=0) -> void:
	paint=color
	model=Livery.new(index)
	add_child(body)
	body.add_child(human)
	var bike := Facets.new()
	var shadow := Facets.new()
	shadow.tube(Vector3(0,0.022,0),Vector3(0,0.023,0),0.43,0.43,Color("292636"),14,Vector3(1,1,2.67))
	shadow.tube(Vector3(0,0.024,0),Vector3(0,0.025,0),0.26,0.26,Color("171728"),14,Vector3(1,1,3.5))
	ground=shadow.mount(self)
	rider_shadow=MeshInstance3D.new()
	rider_shadow.mesh=ground.mesh
	rider_shadow.material_override=ground.material_override
	rider_shadow.visible=false
	add_child(rider_shadow)
	for z:float in [-0.73,0.73]:
		var w := Facets.new()
		var r := 0.115 if z>0 else 0.082
		w.tube(Vector3.LEFT*r,Vector3.RIGHT*r,0.32,0.32,RUBBER,20)
		for k in 20:
			var rot:=Basis(Vector3.RIGHT,TAU*(k+0.5)/20)
			for dir:float in [-1.0,1.0]:
				var x:=dir*r
				w.face(rot*Vector3(x*0.13,0.3165,0.014),rot*Vector3(x*0.94,0.3165,-0.033),rot*Vector3(x*0.94,0.3165,-0.016),rot*Vector3(x*0.13,0.3165,0.031),Color("343448"))
		for side:float in [-1.0,1.0]:
			var x := Vector3.RIGHT*r*side
			w.tube(x,x*1.33,0.32,0.253,INK,20)
			w.tube(x*1.33,x*1.37,0.235,0.22,color,18)
			w.tube(x*1.38,x*1.42,0.206,0.206,RUBBER,18)
			for i in 5:
				w.tube(x*1.45,x*1.45+Vector3.UP.rotated(Vector3.RIGHT,i*TAU/5)*0.21,0.03,0.013,STEEL,5)
			w.tube(x*1.49,x*1.54,0.128,0.128,STEEL,16)
			w.tube(x*1.55,x*1.6,0.075,0.067,INK)
			w.tube(x*1.61,x*1.66,0.035,0.029,GOLD)
			for j in 8:
				var hole := Vector3.UP.rotated(Vector3.RIGHT,j*TAU/8)*0.1
				w.tube(x*1.55+hole,x*1.56+hole,0.014,0.014,INK,5)
			bike.tube(Vector3(side*0.17,0.32,z),Vector3(side*0.17,0.94 if z<0 else 0.46,-0.43 if z<0 else 0.08),0.042,0.049,GOLD if z<0 else STEEL)
		for j in 9:
			var angle := (j-4)*0.18
			bike.box(Vector3(0,0.32,z)+Vector3.UP.rotated(Vector3.RIGHT,angle)*0.364,Vector3(r*2.9,0.033,0.075),color if z<0 else INK,Basis(Vector3.RIGHT,angle))
		var wheel := w.mount(body)
		wheel.position=Vector3(0,0.32,z)
		wheels.append(wheel)
	bike.tube(Vector3(0,0.42,0.28),Vector3(0,0.48,-0.45),0.19,0.24,INK)
	bike.tube(Vector3(0,0.62,0.18),Vector3(0,0.8,-0.48),0.2,0.295,color,8)
	var lamp:=Facets.new()
	var fine:=Facets.new()
	model.chassis(bike,lamp,fine,color)
	detail=fine.mount(body)
	bike.tube(Vector3(0,0.79,-0.53),Vector3(0,0.88,-0.98),0.29,0.106,color)
	bike.box(Vector3(0,1.031,-0.65),Vector3(0.37,0.24,0.06),Color("2e3953"),Basis(Vector3.RIGHT,-0.54))
	bike.tube(Vector3(-0.41,0.98,-0.42),Vector3(0.41,0.98,-0.42),0.026,0.026,INK)
	for side:float in [-1.0,1.0]:
		bike.tube(Vector3(side*0.245,0.38,-0.29),Vector3(side*0.287,0.86,-0.54),0.059,0.078,color)
		bike.tube(Vector3(side*0.253,0.77,-0.57),Vector3(side*0.174,0.7,0.28),0.031,0.018,WHITE)
		bike.tube(Vector3(side*0.30,0.98,-0.42),Vector3(side*0.423,0.98,-0.42),0.036,0.035,RUBBER)
		for j in 5: bike.box(Vector3(side*0.216,0.365+j*0.047,-0.093),Vector3(0.041,0.018,0.31),STEEL)
	var chassis:=bike.mount(body)
	model.fit(chassis.mesh)
	model.fit(detail.mesh)
	light=lamp.mount(body)
	human.position=Vector3(0,0.81,0.21)
	var jacket := Facets.new()
	jacket.tube(Vector3.ZERO,Vector3(0,0.33,-0.21),0.19,0.226,INK,8,Vector3(1,1,0.86))
	jacket.tube(Vector3(0,0.13,-0.06),Vector3(0,0.45,-0.26),0.195,0.255,color,8)
	jacket.tube(Vector3(0,0.305,-0.157),Vector3(0,0.409,-0.213),0.238,0.27,WHITE,8)
	var trim := WHITE if index%2==0 else GOLD
	jacket.tube(Vector3(0,0.47,-0.315),Vector3(0,0.545,-0.33),0.13,0.161,INK,12)
	jacket.tube(Vector3(0,0.53,-0.33),Vector3(0,0.694,-0.356),0.161,0.169,color,12)
	jacket.tube(Vector3(0,0.693,-0.356),Vector3(0,0.757,-0.353),0.169,0.132,color,12)
	jacket.tube(Vector3(0,0.757,-0.353),Vector3(0,0.786,-0.35),0.132,0.063,trim,12)
	jacket.tube(Vector3(0,0.563,-0.4),Vector3(0,0.686,-0.41),0.169,0.167,Color("101c38"),12)
	jacket.tube(Vector3(0,0.665,-0.421),Vector3(0,0.684,-0.42),0.166,0.167,Color("75cbd5"),12)
	jacket.tube(Vector3(0,0.534,-0.323),Vector3(0,0.563,-0.33),0.167,0.169,WHITE,12)
	model.suit(jacket,trim,color)
	for signum:float in [-1.0,1.0]:
		arms.append(Limb.new(human,false,color,trim))
		legs.append(Limb.new(human,true,color,INK if index%2 else color))
	jacket.mount(human)
	if shared_shadows.is_empty(): shared_shadows.assign([ground.mesh,rider_shadow.mesh])
	else:
		ground.mesh=shared_shadows[0]
		rider_shadow.mesh=shared_shadows[1]
	var sparks := Facets.new()
	for i in 9:
		var ray := Vector3.RIGHT.rotated(Vector3.BACK,i*2.4)
		sparks.tube(ray*0.058,ray*(0.19+0.065*(i%3)),0.027,0.002,WHITE if i%2 else GOLD,4)
	burst=sparks.mount(self)
	var slash := Facets.new()
	slash.tube(Vector3.ZERO,Vector3.UP,0.027,0.009,Color("ffe79b"),5)
	streak=slash.mount(self)
	burst.visible=false
	streak.visible=false

var event_key:=Vector2i(-1,-1)
var flashes:=0

func pose(p:Rider,road:Road=null,alpha:float=1.0,victim:Bike=null) -> void:
	if p.hits==0:
		event_key=Vector2i(-1,-1)
		flashes=0
	var point:=to_local(victim.to_global(p.hit_local)) if victim else Vector3.ZERO
	light.visible=(int(p.guard*10)%2==0) if p.guard>0 else p.slowing
	if p.state!=Rider.RIDING:
		burst.visible=false
		streak.visible=false
		light.visible=false
		RecoveryPose.apply(self,p,maxf(0,p.down-(1.0-alpha)/60.0))
		return
	rider_shadow.visible=false
	ground.position=Vector3.ZERO
	ground.scale=Vector3.ONE
	var speed := clampf(p.v/53,0,1)
	var tuck:=smoothstep(0.0,0.36,p.turbo)
	var lean := -p.lean*0.55+p.hurt*sin(p.hurt*28)
	body.rotation.z=lean
	body.position=Vector3.ZERO
	for wheel in wheels: wheel.rotation.x=-p.distance/0.32
	var side := signi(p.attack)
	var kick := absi(p.attack)==2
	var reach := 0.0
	var coil := 0.0
	if side:
		var duration := p.fight.active_s[absi(p.attack)-1]
		reach=smoothstep(p.windup*0.34,p.windup,p.clock)*(1-smoothstep(p.windup+duration,p.windup+duration+0.22,p.clock))
		coil=sin(PI*clampf(p.clock/p.windup,0,1))
	var dip := 0.033 if p.braking and speed>0.12 else 0.0
	var shift := side*(reach*0.165-coil*0.043)
	human.position=model.seat+Vector3(shift,-dip,-speed*0.033-tuck*0.035)
	human.rotation=Vector3(-0.195*speed+dip*2.3-tuck*0.118,side*(0.32*reach-0.17*coil),-0.145*p.lean-shift*1.52)
	var local := human.transform.affine_inverse()
	for i in 2:
		var dir := i*2-1
		var grip := local*(model.bar*Vector3(dir,1,1))
		var foot := local*(model.peg*Vector3(dir,1,1))
		if dir==side:
			var goal := Vector3(p.hit_offset.y,0,-p.hit_offset.x) if p.spent else Vector3(dir*1.49,0,-0.16)
			goal.y=0.94 if kick else 1.23
			if victim and p.spent: goal=point
			var aim := (body.transform*human.transform).affine_inverse()*goal
			if kick:
				foot+=Vector3(dir*0.24,0.3,-0.07)*coil
				foot=foot.lerp(aim,reach)
			else:
				grip+=Vector3(dir*0.13,0.17,0.26)*coil
				grip=grip.lerp(aim,reach)
		arms[i].solve(Vector3(dir*0.211,0.4,-0.25),grip,Vector3(dir*0.65,-1,0.6),local.basis)
		legs[i].solve(Vector3(dir*0.131,0,0),foot,Vector3(dir*0.32,0,-1),local.basis*Basis(Vector3.BACK,dir*reach*1.3 if dir==side and kick else 0.0))
	burst.visible=false
	streak.visible=false
	if not victim or p.hit_serial!=p.attack_id or p.hit_side==0: return
	var age:=0.21-p.flash
	if age>=0.13: return
	var key:=Vector2i(p.id,p.hit_serial)
	if key!=event_key:
		event_key=key
		flashes+=1
	burst.position=point
	burst.rotation.z=age*4
	burst.scale=Vector3.ONE*(1.05-0.66*smoothstep(0.055,0.13,age))
	burst.visible=true
	if age>=0.05-0.00001: return
	var i:=int(p.hit_side>0)
	var tip:=legs[i].end if absi(p.hit_move)==2 else arms[i].end
	var start:=to_local(tip.global_position)
	var delta:=point-start
	if delta.length()>0.02 and delta.length()<=0.45:
		streak.transform=Transform3D(Basis(Quaternion(Vector3.UP,delta.normalized())).scaled_local(Vector3(1,delta.length(),1)),start)
		streak.visible=true
