class_name TrafficView
extends Node3D
func build(c:Rider) -> void:
	var f := Facets.new()
	var truck := c.length>6
	var paint := Color(["f49a3d","4f88b7","f1e1b4","d44238","73b5ae"][c.id%5])
	var w := c.width
	var l := c.length
	f.box(Vector3(0,0.027,0),Vector3(w+0.15,0.018,l+0.1),Color("292636"))
	f.box(Vector3(0,0.55,0),Vector3(w*0.94,0.47,l),Bike.INK)
	if truck:
		f.box(Vector3(0,1.43,-2.89),Vector3(w,1.78,2.01),paint)
		f.box(Vector3(0,1.76,-2.94),Vector3(w+0.026,0.72,2),Color("28394d"))
		f.box(Vector3(0,2.07,1.05),Vector3(w,2.5,5.68),Color("e6d5b2"))
		for j in 12:
			f.box(Vector3(0,2.07,-1.65+j*0.48),Vector3(w+0.08,2.5,0.075),Color("b99679"))
		f.box(Vector3(0,2.07,3.917),Vector3(0.06,2.5,0.047),Bike.INK)
		f.box(Vector3(0,1.08,3.92),Vector3(w,0.18,0.04),Color("e56035"))
	else:
		f.box(Vector3(0,0.76,0),Vector3(w,0.5,l),paint)
		f.tube(Vector3(0,0.97,0.12),Vector3(0,1.49,0.2),1,0.76,Color("23364d"),8,Vector3(w*0.514,1,1.51))
		f.box(Vector3(0,1.49,0.2),Vector3(w*0.72,0.083,1.83),paint)
	for side:float in [-1.0,1.0]:
		for z:float in [-1.0,1.0]:
			var a := Vector3(side*w*0.51,0.34,z*l*0.334)
			f.tube(a,a-Vector3.RIGHT*side*0.32,0.35,0.35,Bike.RUBBER,12)
			f.tube(a,a+Vector3.RIGHT*side*0.016,0.193,0.193,Bike.STEEL)
			f.box(Vector3(side*w*0.34,0.778,z*(l*0.5+0.032)),Vector3(w*0.21,0.19,0.075),Color("ff2e32") if z>0 else Color("fffac4"))
	f.box(Vector3(0,0.59,l/2+0.03),Vector3(0.5,0.165,0.07),Bike.WHITE)
	f.mount(self)
