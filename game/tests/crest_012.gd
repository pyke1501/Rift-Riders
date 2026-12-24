extends "res://tests/audit_011.gd"
# Synthetic paths and a frozen seed-17 encounter. Static + traffic + frustum are separate.
var game:Node
var geo:Array[PackedVector3Array]=[]
var csv:FileAccess
var folder:=ProjectSettings.globalize_path("res://")+"../.work/012/crest/"
var graphics:=false
var points:=0
var pictures:=0
var hard:=0
var hidden:=0
var env:Environment
var origins:={}

func _initialize() -> void:
	call_deferred("run_paths")

func run_paths() -> void:
	graphics=DisplayServer.get_name()!="headless"
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.data.hints=false
	game.start()
	game.change("run")
	for chunk:MeshInstance3D in game.course.chunks: geo.append(chunk.mesh.get_faces())
	for node in game.course.get_children():
		if node is WorldEnvironment: env=node.environment
	var hd:bool="--hd" in OS.get_cmdline_user_args()
	game.data.hd=hd
	folder+="1080/" if hd else "720/"
	DirAccess.make_dir_recursive_absolute(folder)
	csv=FileAccess.open(folder+"visibility.csv",FileAccess.WRITE)
	csv.store_line("scenario,path,setting,t,player_s,player_d,vehicle_s,clearance_m,ttc_s,side_overlap,future_intersection,static_lamp,static_roof,dynamic_blocked,roof_in_frame,actual_lamps_clear,cab_clear,box_top_clear")
	var base:=Race.new(game.road,17)
	var p:=base.riders[0]
	var car:=base.traffic[4]
	for tick in 2800:
		base.tick(null)
		if (car.s-p.s-(p.length+car.length)*0.5)/(p.spec.boost_mps-car.v)<=2.0: break
	print("seed17 first bumper TTC <=2 ",p.s," d ",p.d," car ",car.s," v ",car.v," id ",car.id)
	var target_s:=car.s
	check(absf(p.s-1313.1)<1.0,"seed 17 waypoint")
	var fixtures:=[[262.5,427.5,4.5,-18.0],[p.s,target_s,p.d,car.v],[1845.0,1995.0,-4.5,-18.0],[270.0,420.0,4.5,-18.0]]
	for other in base.traffic: origins[other.id]=other.s
	game.race=base
	for q in base.riders:
		if q.id!=0: q.finish=0.1
	for low:bool in [false,true]:
		game.data.low=low
		game.apply_screen()
		if graphics: await process_frame
		for idx in fixtures.size():
			for lane:String in ["same","stay","merge"]:
				await pass_car(idx,fixtures[idx],lane,low)
	csv.close()
	check(points==4*3*2*12,"path coverage")
	if graphics: check(pictures>=96,"no captures")
	print("Sight samples ",points," simultaneous occlusion ",hidden," currently overlapping ",hard," pictures ",pictures," failures ",errors)
	quit(1 if errors else 0)

func pass_car(idx:int,fixture:Array,lane:String,low:bool) -> void:
	var r:Race=game.race
	var p:=r.riders[0]
	var car:=r.traffic[4]
	var starts:float=fixture[0]
	var initial:float=fixture[2]
	p.v=p.spec.boost_mps
	p.turbo=1
	car.v=fixture[3]
	var closing:=p.v-car.v
	var margin:=(car.length+p.length)*0.5
	var until:float=(fixture[1]-starts-margin)/closing
	var width:=(car.width+p.width)*0.5
	var setting:="low" if low else "medium"
	var path:="case%d_%s_%s"%[idx,lane,setting]
	for step in 12:
		var t:float=[-0.10,0.0,0.05,0.1,0.15,0.20,0.25,0.35,0.50,0.75,1.0,1.35][step]
		p.s=starts+p.v*t
		var drift:=smoothstep(0,1.28,t) if lane=="merge" else 0.0
		p.d=car.d if lane=="same" else lerpf(initial,car.d,drift)
		p.snapshot()
		for other in r.traffic:
			if other==car: other.s=fixture[1]+t*car.v
			elif idx==1:
				# Recreate the other cars at the same seed time.
				other.s=origins[other.id]+other.v*t
				other.snapshot()
			else: continue
		car.snapshot()
		r.time=17+t
		var distance:=car.s-p.s-margin
		var overlap:=absf(car.d-p.d)<=width
		var future:=overlap or (lane=="merge" and absf(car.d-lerpf(initial,car.d,smoothstep(0,1.28,until)))<=width)
		game.mode="run"
		game.resume_time=-1.0
		game.camera.fov=72
		game.display(1,0)
		var eye:Vector3=game.camera.position
		var center:=r.road.frame(car.s,car.d).origin
		var result:=[0,0]
		var dynamic:=0
		for j in 2:
			var aim:=center+Vector3.UP*(0.78 if j==0 else 1.45)
			result[j]=int(obstruction(eye,aim,geo,p.s)!="clear")
			for k in r.traffic.size():
				var other:=r.traffic[k]
				if idx!=1:
					if other!=car: game.cars[k].visible=false
					continue
				if other==car or other.s<p.s or other.s>car.s: continue
				if car_blocks(eye,aim,other,game.cars[k].transform):
					dynamic+=1
					break
		var in_view:bool=game.camera.is_position_in_frustum(center+Vector3.UP*1.45)
		if result==[1,1]:
			hidden+=1
			if overlap: hard+=1
		# The historical rays hit the centerline at sedan heights. Also test
		# both real front lamps, outer windshield corners and top of the box.
		var visible:=[0,0,0]
		var veh:Transform3D=game.cars[4].global_transform
		for side:int in [-1,1]:
			var probe:=[Vector3(side*car.width*0.34,0.778,-car.length/2-0.032),Vector3(0.92*side,2.02,-3.95),Vector3(0.97*side,3.3,-1.78)]
			for j in 3:
				if unobstructed(eye,veh*probe[j],p.s): visible[j]+=1
		points+=1
		csv.store_line("%d,%s,%s,%.2f,%.3f,%.3f,%.3f,%.3f,%.4f,%d,%d,%d,%d,%d,%d,%d,%d,%d"%[idx,lane,setting,t,p.s,p.d,car.s,distance,distance/closing,int(overlap),int(future),result[0],result[1],dynamic,int(in_view),visible[0],visible[1],visible[2]])
		if step==1 and not low: print(path," vis ",result," gap ",distance," TTC ",distance/closing)
		if graphics and step in [0,1,3,6,7,8,10]:
			await snap_sight(path+"_%02d"%step)
			if step==1 and idx in [0,1] and lane=="same":
				env.fog_enabled=false
				await snap_sight(path+"_no_fog")
				env.fog_enabled=true

func unobstructed(eye:Vector3,aim:Vector3,s:float) -> bool:
	for j in range(maxi(0,floori(s/80)-1),mini(geo.size(),floori(s/80)+6)):
		var faces:=geo[j]
		for i in range(0,faces.size(),3):
			if Geometry3D.segment_intersects_triangle(eye,aim,faces[i],faces[i+1],faces[i+2])!=null: return false
	return true

func snap_sight(name:String) -> void:
	for n in 5:
		game.mode="run"
		game.race.paused=false
		game.panel.queue_redraw()
		await RenderingServer.frame_post_draw
		if game.mode=="run": break
	var img:=root.get_texture().get_image()
	check(img.get_width()==(1920 if game.data.hd else 1280) and game.mode=="run","screen")
	check(img.save_jpg(folder+name+".jpg",0.96)==OK,"capture")
	pictures+=1
