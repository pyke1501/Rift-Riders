extends SceneTree
# Fixed-step real game render, JPEG frames at 24 fps. No changes to production controls.
var game:Node
var dest:=ProjectSettings.globalize_path("res://")+"../.work/012/reel/"
var failed:=0
var frame:=0
var labels:=["sport","short","twin"]

func _initialize() -> void:
	call_deferred("run")

func frame_image() -> Image:
	for attempt in 5:
		game.mode="run"
		game.race.paused=false
		game.panel.queue_redraw()
		await RenderingServer.frame_post_draw
		if game.mode=="run": break
	if game.mode!="run": failed+=1
	return root.get_texture().get_image()

func lineup() -> void:
	game.panel.visible=false
	game.start()
	game.change("run")
	var r:Race=game.race
	for car in r.traffic: car.s=600
	for i in 6:
		var p:=r.riders[i]
		p.s=75
		p.d=(i-2.5)*1.83
		p.v=45
		p.snapshot()
	game.display(1)
	var base:=r.road.frame(75)
	game.camera.fov=43
	game.camera.look_at_from_position(base*Vector3(0,1.45,8.8),base*Vector3(0,0.9,0))
	var pic:=await frame_image()
	if pic.save_png(dest+"lineup.png")!=OK: failed+=1
	for distance:float in [5,15]:
		for p in r.riders:
			p.s=75+distance if p.id!=0 else 75
			p.d=(p.id-3)*2.05 if p.id!=0 else 0.0
			p.snapshot()
		game.camera.fov=64
		game.display(1)
		pic=await frame_image()
		if pic.save_png(dest+"follow_%d.png"%distance)!=OK: failed+=1
	game.panel.visible=true

func run() -> void:
	if DisplayServer.get_name()=="headless":
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(dest)
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.data.hd=false
	game.data.low=false
	game.data.hints=false
	game.apply_screen()
	await process_frame
	await lineup()
	for low:bool in [false,true]:
		game.data.low=low
		game.apply_screen()
		for id in 3:
			for side:int in [-1,1]:
				await clip(id,side,low)
	print("Clips 12 frames ",frame," failures ",failed)
	quit(1 if failed else 0)

func clip(id:int,side:int,low:bool) -> void:
	var name:="%s_%s_%s"%[labels[id],"L" if side<0 else "R","low" if low else "medium"]
	var tmp:Bike=game.views[0]
	game.views[0]=game.views[id]
	game.views[id]=tmp
	game.start()
	game.change("run")
	var r:Race=game.race
	var p:=r.riders[0]
	p.s=[710.0,1825.0,3020.0][id]
	p.d=-side*4.8
	p.v=47
	p.snapshot()
	r.time=15
	for q in r.riders:
		if q!=p: q.finish=0.1
	for c in r.traffic:
		c.s=-400
		c.v=0
		c.snapshot()
	r.all.assign([p])
	game.camera.fov=64
	var b:Bike=game.views[0]
	var step:=0
	var slow:=side==1
	var rate:=0.5 if slow else 1.0
	var count:=192 if slow else 96
	var off:=0
	var first:=frame
	for i in count:
		var t:=i*rate/24.0
		var ticks:=t*60.0
		while step<=floori(ticks):
			if step==12:
				p.lateral=side*2.0
				p.fall()
			r.tick(Orders.new())
			step+=1
		game.mode="run"
		r.paused=false
		game.resume_time=-1
		game.display(ticks-floorf(ticks),1.0/24*rate)
		if low:
			var frame_road:=r.road.frame(p.s+p.visual_shift().x,p.d+p.visual_shift().y)
			game.camera.look_at_from_position(frame_road*Vector3(side*3.1,2,4.4),frame_road*Vector3(side*0.72,0.82,0))
		for point:Vector3 in [b.human.global_position,b.body.global_position,b.human.to_global(Vector3(0,0.72,-0.35)),b.legs[0].end.global_position,b.legs[1].end.global_position]:
			if not game.camera.is_position_in_frustum(point): off+=1
		var pic:=await frame_image()
		if pic.save_jpg(dest+"%05d.jpg"%frame,0.89)!=OK: failed+=1
		if id==0 and side==1 and not low and i in [15,39,60,73,87,101,116,127,141,159,174]:
			if pic.save_png(dest+"pose_%03d.png"%i)!=OK: failed+=1
		frame+=1
	print(name," speed ",rate," first ",first," count ",count," outside ",off," falls ",p.falls)
	if off or p.falls!=1 or p.state!=Rider.RIDING: failed+=1
	game.views[id]=game.views[0]
	game.views[0]=tmp
