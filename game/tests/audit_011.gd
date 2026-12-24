extends SceneTree
# Diagnostic readout for Rift Riders v0.1, Godot 4.8.
# Run on an unpacked copy. Does not write any profile or change game files.
const SEEDS := [42,17,113,915,8108]
var errors := 0
var nominal := 0
var samples := 0
var occluded := 0
var cases := 0
var total_wrong := 0
var total_offers := 0
var total_punch := 0
var total_kick := 0
var total_old := 0

func check(ok:bool,msg:String) -> void:
	if not ok:
		errors+=1
		print("FAIL ",msg)

func _initialize() -> void:
	var road := Road.new()
	var course := Course.new()
	course.build(road,4320)
	var geometry:Array[PackedVector3Array]=[]
	for part in course.chunks:
		var mesh := (part as MeshInstance3D).mesh
		geometry.append(mesh.get_faces())
	print("Triangles of first chunk ",geometry[0].size()/3)
	for seed_value:int in SEEDS:
		measure(road,geometry,seed_value)
	for crest:float in [345,1920]:
		for d:float in [-4.5,0,4.5]:
			rays(road,geometry,crest-75,d,crest+75,-3.5)
	print("Visibility nominal clear ",nominal,"/10, additional blocked ",occluded,"/",samples)
	check(nominal==10 and samples>0,"nominal sight")
	course.free()
	check_hint()
	check_release()
	print("HUD total old=",total_old," labels=",total_offers," punches=",total_punch," kick_only=",total_kick," bad_punch=",total_wrong)
	check(total_old==1120 and total_wrong==0 and total_punch>0 and total_kick>0 and cases==5,"aggregate")
	print("Audit failures=",errors)
	quit(1 if errors else 0)

func rays(road:Road,geo:Array[PackedVector3Array],s:float,d:float,to:float,lane:float) -> void:
	var eye := road.frame(s-4.68,d*0.95).origin+Vector3.UP*2.21
	for h:float in [0.78,1.45]:
		samples+=1
		if obstruction(eye,road.frame(to,lane).origin+Vector3.UP*h,geo,s)!="clear":
			occluded+=1
			print("Static obstruction s=%.1f d=%.1f h=%.2f"%[s,d,h])

func car_blocks(eye:Vector3,point:Vector3,car:Rider,f:Transform3D) -> bool:
	var model := TrafficView.new()
	model.build(car)
	var faces:PackedVector3Array=model.get_child(0).mesh.get_faces()
	model.free()
	var a := f.affine_inverse()*eye
	var b := f.affine_inverse()*point
	for i in range(0,faces.size(),3):
		if Geometry3D.segment_intersects_triangle(a,b,faces[i],faces[i+1],faces[i+2])!=null: return true
	return false

func obstruction(eye:Vector3,point:Vector3,geo:Array[PackedVector3Array],s:float) -> String:
	# Test only 80 m chunks potentially visible along this part of the track.
	for j in range(maxi(0,floori(s/80)-1),mini(geo.size(),floori(s/80)+6)):
		var faces := geo[j]
		for i in range(0,faces.size(),3):
			var hit = Geometry3D.segment_intersects_triangle(eye,point,faces[i],faces[i+1],faces[i+2])
			if hit!=null:
				print("blocked at ",hit," triangle ",faces[i]," ",faces[i+1])
				return "blocked(chunk %d m)"%(j*80-80)
	return "clear"

func measure(road:Road,geo:Array[PackedVector3Array],seed_value:int) -> void:
	var r := Race.new(road,seed_value)
	var p := r.riders[0]
	var both := 0
	var kick_only := 0
	var busy := 0
	var seen := {}
	var spans := []
	var frames := 0
	var offers := 0
	var wrong := 0
	var new_count := 0
	var new_wrong := 0
	var punches := 0
	var only := 0
	for tick in 14400:
		r.tick(null)
		if p.finish>=0: break
		for dir:int in [-1,1]:
			var label := Overlay.key_hint(r,dir,{})
			if label=="" or label=="NÉ !": continue
			new_count+=1
			if label.contains("J" if dir<0 else "L"):
				punches+=1
				var possible := false
				for other in r.riders:
					if p.in_range(other,dir): possible=true
				if not possible or not Resolver.target(p,dir,r.riders,r.traffic): new_wrong+=1
			else: only+=1
			check(p.can_begin(dir) and Resolver.target(p,dir*2,r.riders,r.traffic)!=null,"HUD kick")
		if r.in_reach:
			frames+=1
			for side:int in [-1,1]:
				if r.warning==side: continue
				if not (r.hint_left if side<0 else r.hint_right): continue
				offers+=1
				var valid := false
				for other in r.riders:
					if other!=p and p.in_range(other,side): valid=true
				if not valid: wrong+=1
			if p.attack!=0: busy+=1
			var punch := false
			for q in r.riders:
				if q!=p and (p.in_range(q,-1) or p.in_range(q,1)): punch=true
			if punch: both+=1
			else: kick_only+=1
		elif frames>0:
			spans.append(frames)
			frames=0
		for car in r.traffic:
			if car.v>=0 or seen.has(car.id) or car.s-p.s>150: continue
			seen[car.id]=true
			if seed_value!=42: continue
			var eye := road.frame(p.s-4.68,p.d*0.95).origin+Vector3.UP*2.21
			var f := road.frame(car.s,car.d)
			var vis := []
			for height:float in [0.78,1.45]:
				vis.append(obstruction(eye,f.origin+Vector3.UP*height,geo,p.s))
			var dynamic := 0
			for height:float in [0.78,1.45]:
				var top := f.origin+Vector3.UP*height
				for other in r.traffic:
					if other.s>p.s and other.s<car.s and car_blocks(eye,top,other,road.frame(other.s,other.d)):
						dynamic+=1
						break
			for dir:float in [-4.5,-1.5,1.5,4.5]: rays(road,geo,p.s,dir,car.s,car.d)
			nominal+=vis.count("clear")
			var mid := Transform3D(Basis.IDENTITY,eye.lerp(f.origin,0.5)-Vector3.UP*1.105)
			var shadow := car_blocks(eye,f.origin+Vector3.UP*1.45,r.traffic[0],mid)
			check(shadow,"truck positive control")
			print("car ",car.id," dynamic blocked ",dynamic,"/2 synthetic truck ",shadow," boost TTC=%.3f"%((car.s-p.s)/(p.spec.boost_mps-car.v)))
			print("Seed 42 car ",car.id," s=%.2f speed=%.1f TTC=%.2f lamp/roof heights "%[p.s,p.v*3.6,(car.s-p.s)/(p.v-car.v)],vis)
	if frames>0: spans.append(frames)
	print("new ",seed_value," offered=",new_count," punch=",punches," only=",only," wrong=",new_wrong)
	total_old+=offers
	total_punch+=punches
	total_offers+=new_count
	total_kick+=only
	total_wrong+=new_wrong
	cases+=1
	print("seed ",seed_value," any_kick_ticks=",both+kick_only," no_punch_ticks=",kick_only," busy_ticks=",busy," offered_side_ticks=",offers," punch_out_of_range=",wrong," spans_ticks=",spans)

func check_hint() -> void:
	var r := Race.new(Road.new())
	var p := r.riders[0]
	for q in r.riders:
		if q!=p: q.s=100
	var b := r.riders[3]
	b.s=p.s
	b.d=p.d-2
	r.measure()
	check(Overlay.key_hint(r,-1,{})=="U","2m label")
	print("2m left: hint=",r.offer(-1)," punch=",p.in_range(b,-1)," kick=",p.in_range(b,-2))
	p.begin(-2)
	for i in 17:
		p.tick(Race.STEP)
		r.resolver.strike(p,r.riders,[])
	r.measure()
	check(not r.offer(-1) and b.balance==58,"active")
	print("During kick: hits=",p.hits," busy=",p.attack!=0," hint=",r.offer(-1)," balance=",b.balance)

func check_release() -> void:
	# Reproduce release outside run, when main.gd doesn't forward the key-up to receive().
	var ctrl := Controls.new()
	ctrl.install({})
	Input.action_press("kick_l")
	ctrl.release()
	Input.action_release("kick_l")
	ctrl.release()
	var e := InputEventKey.new()
	e.keycode=KEY_U
	e.pressed=true
	ctrl.receive(e)
	var pending := ctrl.read().attack
	check(pending==-2,"first U")
	print("First U after simulated pause release: ",pending," (expected -2)")
