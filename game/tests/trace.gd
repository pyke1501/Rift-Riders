extends SceneTree
var trace := ""
var state := {}
func emit(mode:String,tick:int,key:String,pressed:bool) -> void:
	trace+="%s\t%d\t%s\t%d\n"%[mode,tick,key,int(pressed)]

func press(mode:String,tick:int,key:String) -> void:
	emit(mode,tick,key,true)
	emit(mode,tick,key,false)

func hold(tick:int,key:String,on:bool) -> void:
	if state.get(key,false)==on: return
	state[key]=on
	emit("run",tick,key,on)

func _initialize() -> void:
	press("title",100,"F12")
	press("title",125,"Down")
	press("title",131,"Down")
	press("title",137,"Enter")
	press("settings",12,"Enter")
	press("settings",37,"Escape")
	press("title",187,"Enter")
	press("count",36,"F12")
	press("run",10,"Escape")
	press("pause",20,"F12")
	press("pause",310,"Enter")
	var race := Race.new(Road.new(),42)
	for j in 10: race.tick(Orders.new())
	for t in 13500:
		var p := race.riders[0]
		var desired := race.pilots[0].decide(p,race.riders,race.traffic,race.road,Race.STEP,true)
		var correction := desired.turn*5.45-p.lateral*0.46
		desired.turn=signf(correction) if absf(correction)>0.7 else 0.0
		hold(t,"W",desired.gas)
		hold(t,"S",desired.brake)
		hold(t,"A",desired.turn<0)
		hold(t,"D",desired.turn>0)
		if desired.boost: press("run",t,"Space")
		if t==15 or t==64:
			desired.attack=-1 if t==15 else 2
			press("run",t,"J" if t==15 else "O")
		if t in [27,450,1130,2300,3975,5030]: press("run",t,"F12")
		race.tick(desired)
		if p.finish>=0:
			print("Trace ",t," ticks ",p.finish," hits ",p.hits," falls ",p.falls," rank ",race.order().find(p)+1)
			break
	press("results",30,"F12")
	press("results",100,"R")
	press("count",30,"Escape")
	press("pause",25,"Down")
	press("pause",35,"Down")
	press("pause",45,"Enter")
	press("title",30,"Escape")
	press("title",45,"Enter")
	var output := FileAccess.open("user://input.tsv",FileAccess.WRITE)
	output.store_string(trace)
	output.close()
	quit()

