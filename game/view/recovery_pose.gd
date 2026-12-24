extends RefCounted
# Rig-space keyframes. +X is the fallen side, -Z is the race direction.
# Both feet plant in road space. Only hands on the machine follow its roll.
const HIP := [
	[0.0,0.0,0.824,0.205],[0.12,0.50,1.01,-0.02],[0.29,1.35,0.85,-0.41],
	[0.48,1.96,0.32,-0.75],[0.61,2.10,0.235,-0.86],[0.76,2.11,0.24,-0.87],
	[0.97,2.12,0.42,-0.73],[1.13,2.08,0.56,-0.65],[1.30,2.01,0.884,-0.56],
	[1.48,1.84,0.83,-0.23],[1.63,1.69,0.84,0.17],[1.79,1.57,0.452,0.45],
	[1.86,1.56,0.44,0.46],[2.05,1.33,0.595,0.45],[2.23,0.78,0.815,0.46],
	[2.32,0.66,0.855,0.455],[2.49,0.542,0.88,0.38],[2.60,0.44,0.934,0.295],
	[2.75,0.222,1.015,0.195],[2.91,0.014,0.847,0.198],[2.98,0.0,0.824,0.1972]]
# Euler pitch, yaw, roll. Mirror the turn and roll, never reflect a skeleton.
const ANGLES := [
	[0.0,0,0,0],[0.14,-0.27,0.04,-0.38],[0.34,-0.63,-0.18,-0.50],
	[0.58,-0.86,-0.19,-0.25],[0.76,-0.84,-0.17,-0.23],[1.04,-0.48,0.07,0.03],
	[1.3,0.23,2.05,0],[1.47,0.09,2.58,0.08],[1.62,-0.14,2.04,0.02],
	[1.79,-0.66,1.57,0],[1.89,-0.68,1.57,0],[2.06,-0.35,1.57,0.035],
	[2.27,0.08,1.57,0],[2.36,0.09,1.29,0],[2.52,-0.025,0.32,0],
	[2.64,-0.26,0.12,0.16],[2.77,-0.28,0.0,0.13],[2.92,-0.058,0,0],[2.98,-0.046,0,0]]
# Outer leg bears the weight during the swing. Targets are ankle positions.
const OUTER := [
	[0,0.271,0.398,0.235],[0.18,0.95,0.44,0.39],[0.37,1.94,0.38,0.18],
	[0.59,2.48,0.13,-0.11],[0.93,2.48,0.13,-0.11],[1.08,2.39,0.32,-0.54],
	[1.20,2.23,0.113,-0.63],[1.33,2.23,0.113,-0.63],[1.41,2.04,0.228,-0.32],[1.49,1.82,0.113,-0.06],
	[1.85,1.82,0.113,-0.06],[1.99,1.46,0.20,0.045],[2.08,1.16,0.113,0.13],
	[2.17,1.16,0.113,0.13],[2.30,0.81,0.113,0.24],[2.39,0.81,0.113,0.24],[2.465,0.67,0.18,0.20],
	[2.56,0.515,0.113,0.19],[2.68,0.49,0.113,0.19],[2.76,0.46,0.24,0.19],
	[2.91,0.271,0.398,0.235]]
const INNER := [
	[0,-0.271,0.398,0.235],[0.14,-0.08,0.98,0.40],[0.28,0.68,1.08,0.36],
	[0.48,1.54,0.27,-0.05],[0.64,1.83,0.118,-0.19],[0.84,1.83,0.118,-0.19],
	[1.0,1.78,0.28,-0.69],[1.13,1.74,0.113,-0.79],[1.34,1.74,0.113,-0.79],
	[1.50,1.69,0.33,-0.16],[1.69,1.63,0.113,0.69],[1.92,1.63,0.113,0.69],
	[2.07,1.36,0.113,0.71],[2.20,0.965,0.182,0.78],[2.32,0.60,0.113,0.70],
	[2.42,0.60,0.113,0.70],[2.56,0.41,0.32,0.76],[2.66,0.37,0.94,0.84],
	[2.72,0.15,1.14,0.80],[2.78,-0.24,1.11,0.74],[2.85,-0.435,0.7,0.46],
	[2.95,-0.271,0.398,0.235]]
const HAND_R := [
	[0,0.353,0.98,-0.42],[0.18,1.37,1.06,-0.58],[0.31,2.03,0.81,-1.05],
	[0.48,2.46,0.09,-1.45],[0.92,2.46,0.09,-1.45],[1.10,2.46,0.51,-1.20],
	[1.33,2.02,0.795,-0.97],[1.55,1.57,0.92,-0.30],[1.76,1.08,0.26,0.01]]
const HAND_L := [
	[0,-0.353,0.98,-0.42],[0.17,0.41,1.25,-0.64],[0.32,1.23,0.81,-1.11],
	[0.50,1.83,0.09,-1.48],[0.94,1.83,0.09,-1.48],[1.13,1.62,0.55,-0.98],
	[1.34,1.68,0.93,-0.50],[1.55,1.6,0.87,0.33],[1.76,0.98,0.32,0.83]]

static func sample(keys:Array,t:float) -> Vector3:
	for i in range(1,keys.size()):
		var right:Array=keys[i]
		if t>right[0]: continue
		var left:Array=keys[i-1]
		var u:=smoothstep(left[0],right[0],t)
		return Vector3(left[1],left[2],left[3]).lerp(Vector3(right[1],right[2],right[3]),u)
	var last:Array=keys.back()
	return Vector3(last[1],last[2],last[3])

static func apply(b:Node3D,p:Rider,t:float) -> void:
	var side:=p.fall_side
	var mirror:=Vector3(side,1,1)
	var release:=smoothstep(0,0.18,t)
	var lift:=smoothstep(1.86,2.30,t)
	var roll:=1.32*smoothstep(0,0.43,t)*(1.0-lift)
	var angle:=lerpf(-0.55*p.fall_lean,-side*roll,release)
	# Three contact envelopes for tyre, exhaust and handlebar.
	var a:=absf(angle)
	var h:float=b.model.height(a,side)
	var push:=smoothstep(2.30,2.60,t)
	var z:=0.45*smoothstep(0,0.53,t)*(1-push)
	b.body.rotation=Vector3(0,0,angle)
	b.body.position=Vector3(0,h*smoothstep(0,0.15,t),z)
	b.ground.position=Vector3(side*sin(roll)*0.43,0,z)
	b.ground.scale.x=1+0.58*sin(roll)
	for wheel in b.wheels: wheel.rotation.x=-(p.distance-z)/0.32
	var hip:=sample(HIP,t)*mirror
	var rot:=sample(ANGLES,t)*Vector3(1,side,side)
	var tilt:=Basis(Vector3.BACK,-p.fall_lean*0.55)
	var start:=Transform3D(tilt*Basis(Vector3.RIGHT,-0.195*p.fall_speed),tilt*Vector3(0,0.824,0.205-p.fall_speed*0.033))
	var rig:=start.interpolate_with(Transform3D(Basis.from_euler(rot),hip),release)
	var inv:=rig.affine_inverse()
	b.human.transform=b.body.transform.affine_inverse()*rig
	b.rider_shadow.visible=t>0.1 and t<2.78
	b.rider_shadow.position=Vector3(rig.origin.x,0.006,rig.origin.z-0.21)
	b.rider_shadow.scale=Vector3(0.72,1,0.44+0.21*sin(roll))
	for i in 2:
		var dir:=i*2-1
		var outer:bool=dir==side
		var handle:Vector3=b.body.transform*(b.model.bar*Vector3(dir,1,1))
		var seat:Vector3=b.body.transform*(b.model.rear*mirror)
		var hand:=sample(HAND_R if outer else HAND_L,t)*mirror
		hand=handle.lerp(hand,release)
		hand=hand.lerp(handle if outer else seat,smoothstep(1.57,1.79,t))
		if not outer:
			var swap:=smoothstep(2.281,2.595,t)
			hand=hand.lerp(handle,swap)+Vector3.UP*(0.30*sin(PI*swap))
		var foot:=sample(OUTER if outer else INNER,t)*mirror
		foot=(b.body.transform*(b.model.peg*Vector3(dir,1,1))).lerp(foot,release)
		if not outer:
			var swing:=smoothstep(2.61,2.71,t)*(1-smoothstep(2.78,2.86,t))
			foot.y+=swing*(b.model.tail.y-0.79)
		var orientation:=inv.basis*Basis(Vector3.UP,rot.y)
		var shoe:=orientation*Basis(Vector3.RIGHT,-0.19*sin(PI*smoothstep(2.58,2.94,t)) if not outer else 0.0)
		var prone:=smoothstep(0.26,0.49,t)*(1-smoothstep(0.91,1.16,t))
		var elbow:=Vector3(dir*0.65,-1,0.6).lerp(inv.basis*Vector3(dir,0.44,0.28),prone)
		var knee:=Vector3(dir*0.32,0,-1).lerp(inv.basis*Vector3(dir,0.14,-0.46),prone)
		b.arms[i].solve(Vector3(dir*0.211,0.4,-0.25),inv*hand,elbow,orientation)
		b.legs[i].solve(Vector3(dir*0.131,0,0),inv*foot,knee,shoe)
