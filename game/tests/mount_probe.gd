extends SceneTree
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var b := Bike.new()
	root.add_child(b)
	b.build(Color("00efcd"))
	var p := Rider.new()
	p.v=40
	b.pose(p)
	p.fall()
	var res := Resolver.new()
	var hip:=b.human.global_position
	var peak:=0.0
	var blink:=0
	for i in 270:
		p.tick(Race.STEP)
		res.recover(p,[p],Race.STEP)
		b.pose(p)
		var jump:=hip.distance_to(b.human.global_position)
		peak=maxf(peak,jump)
		hip=b.human.global_position
		if not b.visible: blink+=1
		if i in [0,31,70,115,135,161,175,179,180,181]:
			print("%3d down=%5.3f roll=%6.1f hip="%[i+1,p.down,rad_to_deg(b.body.rotation.z)],hip," delta=",snappedf(jump,0.001)," visible=",b.visible)
	print("peak hip change per tick m: ",peak,"  hidden ticks: ",blink)
	quit()
