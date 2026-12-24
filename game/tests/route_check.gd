extends SceneTree
func _initialize() -> void:
	var road := Road.new()
	var race := Race.new(road)
	var player := race.riders[0]
	var held := Orders.new()
	held.gas=true
	var openings := PackedFloat32Array()
	var previous := false
	for i in 900:
		race.tick(held)
		if race.in_reach and not previous: openings.append(snappedf(race.time,0.01))
		if previous and not race.in_reach: print("Window ends ",race.time)
		previous=race.in_reach
	print("W only, 15 s: s=",player.s," m windows ",openings," falls=",player.falls)
	race=Race.new(road)
	player=race.riders[0]
	var checked := {}
	var failed := false
	for i in 7400:
		race.tick(null)
		for c in race.traffic:
			if c.v>=0 or checked.has(c.id) or c.s-player.s>150: continue
			checked[c.id]=true
			var eye := road.frame(player.s-4.68,player.d).origin+Vector3.UP*2.21
			var top := road.frame(c.s,c.d).origin+Vector3.UP*1.45
			var min_y := INF
			var left := INF
			for j in 155:
				var fraction := j/155.0
				var f := road.frame(lerpf(player.s-4.68,c.s,fraction))
				var relative := f.affine_inverse()*eye.lerp(top,fraction)
				min_y=minf(min_y,relative.y)
				left=minf(left,relative.x)
			print("oncoming ",c.id," s=%.1f min roof ray above grade=%.2f min d=%.1f"%[player.s,min_y,left])
			if min_y<=0: failed=true
		if player.finish>=0: break
	quit(1 if failed else 0)

