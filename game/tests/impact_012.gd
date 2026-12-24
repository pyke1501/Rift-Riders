extends "res://tests/duel.gd"
# Exercise both orders of the graphics pass. The assertion uses the actual victim's frame.
func run() -> void:
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	for move:int in [-2,2,-1,1]:
		var r:=setup(move>0)
		var p:=r.riders[0]
		var victim:=r.riders[3]
		var bike:Bike=game.views[0]
		var target:Bike=game.views[3]
		var side:=signi(move)
		var kick:=absi(move)==2
		var idx:=int(side>0)
		var timer:=-1
		var o:=Orders.new()
		o.attack=move
		for i in 34:
			r.tick(o)
			o.attack=0
			if p.hits==0: continue
			timer+=1
			if timer==0:
				check(victim.balance==(58 if kick else 76),"victim")
				check(not kick or i==16,"kick tick")
			for a:float in [0.25,1.0]:
				game.display(a,0)
				game.sound.mix(p,true,7)
				var local:=Vector3(-side*victim.width*0.36,0.94 if kick else 1.23,0)
				var error:=bike.burst.global_position.distance_to(target.to_global(local))
				var link:=bike.streak.transform.basis.y.length() if bike.streak.visible else 0.0
				check(link<=0.45001 and (timer<3 or link==0),"trail %d +%d"%[move,timer])
				check(bike.burst.visible==(timer<=7),"age")
				if timer<=7: check(error<0.002,"anchor %d +%d"%[move,timer])
				if a==1 and timer in [0,1,3,4,6]:
					var end:Node3D=bike.legs[idx].end if kick else bike.arms[idx].end
					var old:=r.road.frame(p.hit_point.x,p.hit_point.y).origin+Vector3.UP*local.y
					print("move %d +%d tip/historic %.4f tip/victim %.4f anchor_error %.5f link %.4f"%[move,timer,end.global_position.distance_to(old),end.global_position.distance_to(target.to_global(local)),error,link])
			if timer>=9: break
		check(bike.flashes==1 and p.hit_target==3,"event id")
		check(timer>=9 and p.hits==1 and game.sound.hit_cues==1,"one cue and hit")
	print("Impact failures=",failures)
	quit(1 if failures else 0)
