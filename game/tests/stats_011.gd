extends SceneTree
# Spans are split at sector boundaries per rider. "open" is the legal opportunity
# to start an unblocked strike. HUD warnings have their own separate audit.
var file:FileAccess
var road := Road.new()
var failed := false

func _initialize() -> void:
	file=FileAccess.open("user://sectors.csv",FileAccess.WRITE)
	file.store_line("seed,zone,rider,attacks,hits,received,near_ticks,open_ticks,span_ticks")
	for value:int in [42,17,113,915,8108]: sample(value)
	file.close()
	print("Sector stats ",ProjectSettings.globalize_path("user://sectors.csv"))
	quit(1 if failed else 0)

func sample(value:int) -> void:
	var race := Race.new(road,value)
	var rows := {}
	var last := {}
	var open := {}
	for p in race.riders: last[p.id]=Vector3i.ZERO
	for tick in 14400:
		race.tick(null)
		var finished := 0
		for p in race.riders:
			var zone := road.zone(p.s)
			var id := "%s,%d"%[zone,p.id]
			if not rows.has(id): rows[id]=[0,0,0,0,0,[]]
			var row:Array=rows[id]
			var current := Vector3i(p.attack_id,p.hits,p.received)
			var changes:Vector3i=current-last[p.id]
			last[p.id]=current
			for j in 3: row[j]+=changes[j]
			if p.finish>=0:
				finished+=1
				continue
			var near := false
			var opportunity := false
			for q in race.riders:
				if p==q or q.finish>=0: continue
				if absf(p.s-q.s)<14: near=true
				if absf(p.s-q.s)>1.31 or not p.can_begin(2): continue
				var move := 2 if q.d>p.d else -2
				if Resolver.target(p,move,race.riders,race.traffic): opportunity=true
			if near: row[3]+=1
			if opportunity:
				row[4]+=1
				if not open.get(id,false): row[5].append(0)
				row[5][-1]+=1
			open[id]=opportunity
		if finished==6: break
	var sums := [0,0,0,0,0]
	var player := [0,0,0,0,0]
	for id:String in rows:
		var row:Array=rows[id]
		file.store_csv_line([str(value),id.get_slice(",",0),id.get_slice(",",1),str(row[0]),str(row[1]),str(row[2]),str(row[3]),str(row[4]),str(row[5])])
		for j in 5:
			sums[j]+=row[j]
			if id.ends_with(",0"): player[j]+=row[j]
	if sums[1]!=race.resolver.events or sums[1]!=sums[2] or player[1]!=0: failed=true
	print("Seed ",value," player ",player," all ",sums)
