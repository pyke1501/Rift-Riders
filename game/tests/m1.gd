extends SceneTree
func _initialize() -> void:
	var road := Road.new()
	for steer in [false,true]:
		var p := Rider.new()
		var o := Orders.new()
		o.gas=true
		var worst := 0.0
		for i in 1800:
			var k := road.curvature(p.s)
			if steer: o.turn=clampf((k*p.v*p.v*0.39-p.d*2)/5.45,-1,1)
			p.drive(o,k,1.0/60)
			worst=maxf(worst,absf(p.d))
			if p.s>=600:
				print("M1 steer=",steer," t=",i/60.0," max d=",worst," speed=",p.v)
				break
		if p.s<600 or (steer and worst>1) or (not steer and worst<5.25):
			quit(1)
			return
	quit()
