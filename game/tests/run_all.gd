extends SceneTree
var errors := 0
var completed := 0
const DT := Race.STEP
func check(ok:bool,label:String) -> void:
	if not ok:
		printerr("FAIL ",label)
		errors+=1

func _initialize() -> void:
	handling()
	contacts()
	wind()
	results()
	saves()
	for test:String in ["m1","m2","field"]:
		var output := []
		var code := OS.execute(OS.get_executable_path(),["--headless","--path",ProjectSettings.globalize_path("res://"),"--log-file",ProjectSettings.globalize_path("user://checks/"+test+".log"),"--script","res://tests/"+test+".gd"],output,true)
		print(output[0])
		check(code==0 and not "ERROR:" in str(output) and not "FAIL " in str(output),test)
	check(completed==5,"incomplete test functions")
	print("Failures ",errors)
	quit(1 if errors else 0)

func handling() -> void:
	var p := Rider.new()
	var o := Orders.new()
	o.gas=true
	var t := 0.0
	while p.v<100/3.6 and t<10:
		p.drive(o,0,DT)
		t+=DT
	check(absf(t-4.2)<0.25,"accel")
	o.turn=1
	p.v=120/3.6
	var lane := 0.0
	while p.d<3.5 and lane<2:
		p.drive(o,0,DT)
		lane+=DT
	check(lane>=0.7 and lane<=1,"lane")
	o.turn=-1
	for i in 1200: p.drive(o,0,DT)
	check(p.d>=-6.35 and p.lateral<=0,"edge")
	p.d=0
	o.turn=0
	for i in 1200: p.drive(o,0,DT)
	check(absf(p.v-190/3.6)<0.01,"cap")
	o.gas=false
	p.drive(o,0,DT)
	check(p.v<190/3.6,"coast")
	o.brake=true
	o.gas=true
	for i in 400: p.drive(o,0,DT)
	check(p.v==0,"brake")
	print("T01 accel=%.3f lane=%.3f"%[t,lane])
	var road := Road.new()
	var samples := []
	for fps:int in [30,60,120]:
		p=Rider.new()
		o.brake=false
		var budget := 0
		for frame in fps*30:
			budget+=60
			while budget>=fps:
				budget-=fps
				o.turn=sin(p.distance*0.03)*0.41
				p.drive(o,road.curvature(p.s),DT)
		samples.append(p.s)
		check(absf(p.s-samples[0])<p.s*0.01,"fixed tick")
	print("T02 simulated frames ",samples)
	for s:float in [190,385,2240]:
		var f := road.frame(s)
		check((road.frame(s,1).origin-f.origin).dot(f.basis.x)>0.99 and f.basis.y.y>0.99,"basis")

	completed+=1

func contacts() -> void:
	var a := Rider.new()
	var b := Rider.new(2,0.58,0)
	b.car=true
	b.v=-22.2
	a.v=52.77
	a.s=0.87
	b.s-=0.37
	var r := Resolver.new()
	for i in 3: r.contact(a,b)
	check(a.falls==1 and r.collisions==1,"swept")
	a=Rider.new(0,0,1.5)
	b=Rider.new(1)
	check(not r.swept(a,b),"parallel")
	a.last_d=-2
	a.d=2
	check(r.swept(a,b),"swept lateral")
	print("T05 impacts ",r.collisions)

	completed+=1

func wind() -> void:
	var p := Rider.new()
	var q := Rider.new(1,9)
	p.v=40
	q.v=40
	for i in 120: p.draft([q,q],DT)
	q.d=1.2
	for i in 60: p.draft([q],DT)
	check(p.energy==60,"draft")
	var o := Orders.new()
	o.boost=true
	p.drive(o,0,DT)
	check(p.energy==10,"cost")
	p.energy=90
	var prev := p.turbo
	p.drive(o,0,DT)
	check(p.energy==90 and p.turbo<prev,"stack")
	p.fall()
	check(p.turbo==0,"cancel")
	print("T06 60 -> 10, cancel ",p.turbo)

	completed+=1

func results() -> void:
	var race := Race.new(Road.new())
	for i in 2:
		var p := race.riders[i]
		p.s=4199.5+i*0.25
		p.d=i*3.5
		p.v=45
	var down := race.riders[2]
	down.s=4199.95
	down.fall()
	race.riders[3].turbo=1.1
	race.riders[4].begin(1)
	race.tick(Orders.new())
	check(race.order()[0].id==1 and down.finish<0,"order")
	var stamp := [race.time,race.riders[3].turbo,race.riders[4].clock,down.down,race.traffic[0].s]
	race.paused=true
	for i in 300: race.tick(null)
	check(stamp==[race.time,race.riders[3].turbo,race.riders[4].clock,down.down,race.traffic[0].s],"pause")
	print("T07 crossing ",race.riders[1].finish," ",race.riders[0].finish)

	completed+=1

func saves() -> void:
	var folder := "user://checks/"+str(Time.get_ticks_usec())
	var data := SaveStore.new(folder)
	data.record(98.5)
	data.record(102)
	check(SaveStore.new(folder).best==98.5,"save")
	var file := FileAccess.open(data.path,FileAccess.WRITE)
	file.store_string("[data]\nversion=99\ninvalid=true")
	file.close()
	var clean := SaveStore.new(folder)
	check(clean.best==0 and not clean.warning.is_empty() and DirAccess.get_files_at(folder).size()==2,"corrupt")
	var path := Road.new()
	var race := Race.new(path)
	for i in 5:
		race.riders[0].turbo=1
		race.riders[0].hits=10
		race.resolver.events=3
		race=Race.new(path)
		check(race.riders.size()==6 and race.riders[0].hits==0 and race.resolver.events==0 and race.riders[0].turbo==0,"restart")
	print("T09 restart x5, record and fallback")
	completed+=1

