extends RefCounted
# One fitting table for the mesh builder, animation rig and probes.
const LINEUP:=[0,1,2,1,0,2]
const TAILS:=[Vector3(0.165,0.902,0.916),Vector3(0.178,0.796,0.693),Vector3(0.246,0.832,0.859)]
const EXITS:=[Vector3(0.283,0.47,0.965),Vector3(0.315,0.54,0.888),Vector3(0.272,0.44,0.868)]
const GRIPS:=[Vector3(0.19,0.825,0.43),Vector3(0.188,0.817,0.424),Vector3(0.195,0.829,0.438)]
var id:int
var style:int
var tail:Vector3
var exhaust:Vector3
var rear:Vector3
var bar:=Vector3(0.353,0.98,-0.42)
var peg:=Vector3(0.271,0.398,0.235)
var seat:=Vector3(0,0.824,0.205)
var tyre:=Vector3(0.156,0,0.73)

func _init(index:int) -> void:
	id=index
	style=LINEUP[index]
	tail=TAILS[style]
	exhaust=EXITS[style]
	rear=GRIPS[style]

# Discard dominated contact points once. On a roll towards +X only the
# rightmost, lowest vertices can reach the road, and conversely for -X.
var contacts:=[[],[]]
func fit(mesh:Mesh) -> void:
	for point:Vector3 in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if absf(point.x)<tyre.x: continue
		var rim:Array=contacts[int(point.x>0)]
		var v:=Vector2(absf(point.x),point.y)
		var relevant:=true
		for q:Vector2 in rim:
			if q.x>=v.x and q.y<=v.y:
				relevant=false
				break
		if relevant:
			for j in range(rim.size()-1,-1,-1):
				if rim[j].x<=v.x and rim[j].y>=v.y: rim.remove_at(j)
			rim.append(v)

func height(angle:float,side:int) -> float:
	var s:=sin(angle)
	var c:=cos(angle)
	var support:=tyre.x*s
	for v:Vector2 in contacts[int(side>0)]:
		support=maxf(support,v.x*s-v.y*c)
	return support

func chassis(f:Facets,lamp:Facets,fine:Facets,paint:Color) -> void:
	const DARK:=Color("191c2d")
	const ALLOY:=Color("9fadc4")
	const RED:=Color("ff3043")
	const IVORY:=Color("fff8dd")
	var cap:=Vector3(0,tail.y,tail.z)
	f.tube(Vector3(0,0.706,0.01),Vector3(0,0.754,0.46),0.173,0.191,DARK,10,Vector3(1,0.35,1))
	f.tube(Vector3(0,0.732,0.35),cap,0.199,tail.x,paint,8,Vector3(1.08,0.36,1))
	f.box(cap+Vector3.BACK*0.009,Vector3(tail.x*2.06,0.112,0.03),DARK)
	for dir:float in [-1.0,1.0]:
		var side:=Vector3(dir,1,1)
		var end:=cap+Vector3(dir*tail.x,0.054,0)
		f.tube(side*rear,end,0.019,0.026,IVORY)
		f.tube(Vector3(dir*0.182,0.324,0.73),Vector3(dir*0.178,0.455,0.09),0.047,0.06,DARK)
		fine.tube(Vector3(dir*0.188,0.349,0.707),Vector3(dir*0.19,0.462,0.115),0.014,0.023,ALLOY)
		f.tube(side*peg-Vector3.RIGHT*dir*0.112,side*peg,0.021,0.021,ALLOY)
		fine.tube(Vector3(dir*0.182,0.42,0.49),Vector3(dir*0.162,0.73,0.37),0.022,0.025,Color("ed972e"))
		if style!=1 or dir>0:
			var outlet:=side*exhaust
			var start:=Vector3(dir*0.223,0.236,0.201)
			var neck:=Vector3(dir*0.254,0.296,0.47)
			var axis:=(outlet-neck).normalized()
			f.tube(start,neck,0.035,0.036,DARK)
			f.tube(neck,outlet,0.053,0.082,ALLOY if style!=1 else Color("505774"))
			f.tube(outlet-axis*0.066,outlet,0.084,0.085,ALLOY)
			f.tube(outlet,outlet+axis*0.008,0.066,0.062,Color("080916"))
		var angle:=0.32*dir if style==0 else 0.0
		var lens:=cap+Vector3(dir*tail.x*0.53,0.007,0.035)
		var bezel:=Basis(Vector3.BACK,angle)
		if style==2:
			f.tube(lens,lens+Vector3.BACK*0.024,0.083,0.078,DARK,12)
			f.tube(lens+Vector3.BACK*0.025,lens+Vector3.BACK*0.03,0.064,0.062,RED,12)
			f.tube(lens+Vector3.BACK*0.031,lens+Vector3.BACK*0.034,0.039,0.039,Color("8a1732"),12)
			lamp.tube(lens+Vector3.BACK*0.035,lens+Vector3.BACK*0.04,0.06,0.059,Color("ffcc75"),12)
		else:
			var size:=Vector3(tail.x*(1.02 if style==0 else 0.73),0.046 if style==0 else 0.073,0.021)
			f.box(lens,size,RED,bezel)
			f.box(lens+Vector3(0,0.008,0.015),Vector3(size.x*0.88,0.012,0.01),Color("ffab86"),bezel)
			lamp.box(lens+Vector3.BACK*0.025,size*1.09,Color("ffd892"),bezel)
		fine.box(end+Vector3(dir*0.022,-0.048,0),Vector3(0.035,0.024,0.042),Color("ffae40"))
	if style==1: f.box(cap+Vector3(0,0.066,0),Vector3(0.293,0.032,0.076),DARK)

func suit(f:Facets,trim:Color,paint:Color) -> void:
	const INK:=Color("242439")
	var signum:=1.0 if id<3 else -1.0
	var bands:=1+id%3
	# Crown stripes turn down at the nape, paired vents below. Front visor stays forward.
	for i in bands:
		var x:=(i-(bands-1)*0.5)*0.069
		var k:=0.22*signum if id%3!=1 else 0.0
		for j in 5:
			var a:=j*0.31
			var origin:=Vector3(x,0.635,-0.352)+Vector3(0,sin(a)*0.15,cos(a)*0.171)*(1-x*x*13)
			f.box(origin,Vector3(0.065 if bands==1 else 0.034,0.06,0.015),trim,Basis(Vector3.RIGHT,-a)*Basis(Vector3.BACK,k))
		f.box(Vector3(x*1.18,0.244,0.051),Vector3(0.046,0.115,0.02),trim,Basis(Vector3.RIGHT,-0.55)*Basis(Vector3.BACK,signum*0.37))
	for side:float in [-1.0,1.0]:
		f.box(Vector3(0.061*side,0.598,-0.187),Vector3(0.069,0.018,0.023),INK,Basis(Vector3.BACK,0.2*side))
		var patch:=trim if id in [0,3] or (side==signum)==(id%3==1) else INK
		f.tube(Vector3(0.122*side,0.337,-0.202),Vector3(0.225*side,0.407,-0.238),0.095,0.099,patch)
		if id>=3:
			f.tube(Vector3(0.19*side,0.337,-0.189),Vector3(0.214*side,0.38,-0.198),0.071,0.068,paint)
	f.tube(Vector3(0,0.085,-0.031),Vector3(0,0.115,-0.047),0.201,0.204,trim,10,Vector3(1,1,0.9))
