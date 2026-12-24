extends SceneTree
func _initialize() -> void:
	var failed := false
	for seed_value in [42,17,113,915,8108]:
		var race := Race.new(Road.new(),seed_value)
		var done := 0
		var first := -1.0
		for i in 14400:
			race.tick(null)
			if race.in_reach and first<0: first=race.time
			done=0
			for p in race.riders:
				if p.finish>=0: done+=1
			if done==6: break
		var result := []
		for p in race.riders: result.append("%.2f/%d/%d"%[p.finish,p.hits,p.falls])
		print("T08 ",seed_value," done=",done," near=%.1f entries=%d first=%.2f contacts=%d hits=%d "%[race.near_s,race.chances,first,race.resolver.collisions,race.resolver.events],result)
		if done!=6: failed=true
	quit(1 if failed else 0)
