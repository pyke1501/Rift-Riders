extends SceneTree
# Counterfactuals branch only in this test. Each delay starts from the same tick.
const SEEDS:=[42,17,113,915,8108]
var road:=Road.new()
var spans:FileAccess
var reactions:FileAccess
var summary:FileAccess
var controls:=Controls.new()
var keys:={}
var errors:=0
var branches:=0
var checks:=0

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	if not FileAccess.file_exists("user://input.tsv"):
		printerr("Run trace.gd in this profile first")
		quit(1)
		return
	controls.install({})
	for line in FileAccess.get_file_as_string("user://input.tsv").split("\n",false):
		var f:=line.strip_edges().split("\t")
		if f[0]!="run" or f[2] not in ["W","A","S","D","Space","J","O"]: continue
		var t:=int(f[1])
		if not keys.has(t): keys[t]=[]
		keys[t].append([OS.find_keycode_from_string(f[2]),f[3]=="1"])
	spans=FileAccess.open("user://spans.csv",FileAccess.WRITE)
	summary=FileAccess.open("user://windows.csv",FileAccess.WRITE)
	reactions=FileAccess.open("user://reaction.csv",FileAccess.WRITE)
	summary.store_line("mode,seed,zone,legal_ticks,label_ticks,warning_ticks,attacks,hits,received,ticks")
	spans.store_line("mode,seed,zone,kind,side,target,first_tick,ticks,switched")
	reactions.store_line("mode,seed,zone,first_tick,side,target,delay,outcome,hit_id,after_key")
	if "--keys-only" in OS.get_cmdline_user_args():
		sample(42,"key_replay")
		quit(1 if errors else 0)
		return
	for seed_value:int in SEEDS+range(1001,1021): sample(seed_value,"pilot")
	sample(42,"trace")
	sample(42,"key_replay")
	for f:FileAccess in [spans,summary,reactions]: f.close()
	if branches==0 or checks!=27: errors+=1
	print("Races ",checks," delay trials ",branches," failures ",errors)
	quit(1 if errors else 0)

func next(r:Race,kind:String,tick:int) -> Orders:
	if kind=="pilot": return null
	if tick<10: return Orders.new()
	var t:=tick-10
	if kind=="key_replay":
		for key:Array in keys.get(t,[]):
			var e:=InputEventKey.new()
			e.keycode=key[0]
			e.pressed=key[1]
			Input.parse_input_event(e)
			Input.flush_buffered_events()
			# SceneTree is not a Node and never receives Node._input.
			controls.receive(e)
		return controls.read()
	var p:=r.riders[0]
	var o:=r.pilots[0].decide(p,r.riders,r.traffic,r.road,Race.STEP,true)
	var correction:=o.turn*5.45-p.lateral*0.46
	o.turn=signf(correction) if absf(correction)>0.7 else 0.0
	if t==15 or t==64: o.attack=-1 if t==15 else 2
	return o

func copy_fields(source:Object,dest:Object) -> void:
	for property in source.get_property_list():
		if not (property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE): continue
		var field:String=property.name
		var val=source.get(field)
		if typeof(val) in [TYPE_INT,TYPE_FLOAT,TYPE_BOOL,TYPE_VECTOR2,TYPE_VECTOR3]:
			dest.set(field,val)

func fork(r:Race,seed_value:int) -> Race:
	var other:=Race.new(road,seed_value)
	copy_fields(r,other)
	for i in r.all.size(): copy_fields(r.all[i],other.all[i])
	for i in r.pilots.size():
		copy_fields(r.pilots[i],other.pilots[i])
		other.pilots[i].rng.state=r.pilots[i].rng.state
	other.resolver.contacts=r.resolver.contacts.duplicate()
	return other

func sample(seed_value:int,kind:String) -> void:
	var r:=Race.new(road,seed_value)
	var p:=r.riders[0]
	var totals:={}
	var entries:Array=[]
	var active:={}
	var previous:=Vector3i.ZERO
	var late:=0
	for tick in 14400:
		r.tick(next(r,kind,tick))
		var zone:=road.zone(p.s)
		if not totals.has(zone): totals[zone]=[0,0,0,0,0,0,0]
		var row:Array=totals[zone]
		var counters:=Vector3i(p.attack_id,p.hits,p.received)
		for j in 3: row[3+j]+=counters[j]-previous[j]
		previous=counters
		if p.finish>=0: break
		row[6]+=1
		if r.warnings: row[2]+=1
		var legal:=false
		var visible:=false
		for side:int in [-1,1]:
			var target:=Resolver.target(p,side*2,r.riders,r.traffic) if p.can_begin(side*2) else null
			var label:=Overlay.key_hint(r,side,{})
			var offered:=label.contains("U" if side<0 else "O")
			legal=legal or target!=null
			visible=visible or offered
			if offered and not target: errors+=1
			for category:String in ["range","label"]:
				var key:=category+str(side)
				if not target or (category=="label" and not offered):
					active.erase(key)
					continue
				var changed:bool=active.has(key) and active[key][3]!=target.id
				if not active.has(key) or changed or active[key][0]!=zone:
					var new_window:bool=not active.has(key) or changed
					var rec:=[zone,category,side,target.id,tick,0,int(changed)]
					active[key]=rec
					entries.append(rec)
					if new_window and category=="label" and kind!="key_replay":
						for delay:int in [0,6,12]:
							trial(fork(r,seed_value),kind,seed_value,tick,side,target.id,delay)
				active[key][5]+=1
		if legal:
			row[0]+=1
			if p.s>=2850: late+=1
		if visible: row[1]+=1
	for zone:String in totals:
		summary.store_line("%s,%d,%s,"%[kind,seed_value,zone]+",".join(totals[zone].map(str_value)))
	for item:Array in entries:
		spans.store_line("%s,%d,"%[kind,seed_value]+",".join(item.map(str_value)))
	print(kind," ",seed_value," late ",late," finish ",p.finish," rank ",r.order().find(p)+1," hits ",p.hits," falls ",p.falls)
	checks+=1
	if p.finish<0 or (kind!="pilot" and (absf(p.finish-91.050786)>0.001 or p.hits!=0 or p.falls!=0 or r.order().find(p)!=2)): errors+=1

func str_value(v:Variant) -> String:
	return str(v)

func trial(r:Race,kind:String,seed_value:int,tick:int,side:int,target:int,delay:int) -> void:
	var p:=r.riders[0]
	var zone:=road.zone(p.s)
	var move:=side*2
	var initial:=p.hits
	var q:=r.riders[target]
	var outcome:=""
	var ticks:=0
	var hit_id:=-1
	for j in delay:
		r.tick(next(r,kind,tick+1+j))
	if not p.can_begin(move): outcome="busy_before"
	elif not p.in_range(q,move): outcome="left_before"
	elif not Resolver.target(p,move,r.riders,r.traffic): outcome="blocked_before"
	elif Resolver.target(p,move,r.riders,r.traffic)!=q: outcome="switched_before"
	else:
		var blocked:=false
		var interrupted:=false
		var old:=p.attack_id
		for j in 26:
			var o:=next(r,kind,tick+1+delay+j)
			if not o: o=r.pilots[0].decide(p,r.riders,r.traffic,road,Race.STEP,r.lock<=Race.STEP)
			o.attack=move if j==0 else 0
			r.tick(o)
			ticks=j
			if p.hits>initial:
				hit_id=p.hit_target
				outcome="hit" if hit_id==target else "hit_other"
				break
			if not p.live() or p.attack_id==old:
				interrupted=true
				break
			if p.clock>=p.windup and p.clock<p.windup+p.fight.active_s[1]:
				if p.in_range(q,move) and not Resolver.target(p,move,r.riders,r.traffic): blocked=true
		if outcome=="": outcome="interrupted" if interrupted else ("blocked_active" if blocked else "windup_miss")
	reactions.store_line("%s,%d,%s,%d,%d,%d,%d,%s,%d,%d"%[kind,seed_value,zone,tick,side,target,delay,outcome,hit_id,ticks])
	branches+=1
