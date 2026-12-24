extends Node3D
var road := Road.new()
var race := Race.new(road)
var data := SaveStore.new()
var controls := Controls.new()
var showroom := Rider.new()
var views:Array[Bike]=[]
var cars:Array[TrafficView]=[]
var course := Course.new()
var camera := Camera3D.new()
var panel := Overlay.new()
var sound := RideSound.new()
var mode := "title"
var index := 0
var binding := false
var note := ""
var before_pause := "run"
var countdown := 3.0
var debug_visible := false
var tip := ""
var expiry := 0.0
var shown := {}
var dust:Array[MeshInstance3D]=[]
var playback:InputPlayback
var shots:=preload("res://view/capture_queue.gd").new()
var metrics:FileAccess
var last_frame := 0
var elapsed := 0.0
var resume_time := -1.0
var version:String=ProjectSettings.get_setting("application/config/version")


func _ready() -> void:
	controls.install(data.keys)
	add_child(course)
	course.build(road,4320)
	for p in race.riders:
		var bike := Bike.new()
		add_child(bike)
		bike.build(Color(Pilot.COLORS[p.id]),p.id)
		views.append(bike)
	for c in race.traffic:
		var car := TrafficView.new()
		add_child(car)
		car.build(c)
		cars.append(car)
	for i in 17:
		var puff := Facets.new()
		puff.tube(Vector3.ZERO,Vector3.UP*0.095,0.09,0.055,Color("dcaa71"),5)
		dust.append(puff.mount(self))
	add_child(camera)
	camera.near=0.08
	camera.far=720
	panel.game=self
	add_child(panel)
	add_child(sound)
	note=data.warning
	apply_screen()
	if "--play-input" in OS.get_cmdline_user_args() and FileAccess.file_exists("user://input.tsv"):
		playback=InputPlayback.new()
	if "--metrics" in OS.get_cmdline_user_args():
		shots.log_times=true
		metrics=FileAccess.open("user://metrics.csv",FileAccess.WRITE)
		metrics.store_line("mode,time,s,d,v,k,frame_ms,width,height,rank,falls,hits,boost,record,frame_id")
		print("GPU ",RenderingServer.get_video_adapter_name())
	print("Rift Riders ",version," ready")
	display(1.0)

func apply_screen() -> void:
	course.low=data.low
	for bike in views: bike.detail.visible=not data.low
	get_viewport().msaa_3d=Viewport.MSAA_DISABLED if data.low else Viewport.MSAA_2X
	if DisplayServer.get_name()=="headless": return
	if data.full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		var target := Vector2i(1920,1080) if data.hd else Vector2i(1280,720)
		DisplayServer.window_set_size(target)
		var screen := DisplayServer.window_get_current_screen()
		DisplayServer.window_set_position(DisplayServer.screen_get_position(screen)+(DisplayServer.screen_get_size(screen)-target)/2)

func options() -> PackedStringArray:
	match mode:
		"title": return ["Đua nhanh","Hướng dẫn","Cài đặt","Thoát"]
		"pause": return ["Tiếp tục","Đua lại","Về menu","Thoát"]
		"settings": return ["Cửa sổ|"+("1920 × 1080" if data.hd else "1280 × 720"),"Toàn màn hình|"+("Bật" if data.full else "Tắt"),"Hiệu ứng|"+("Thấp" if data.low else "Vừa"),"Rung camera|"+("Bật" if data.shake else "Tắt"),"Âm lượng|‹  %d  ›"%data.volume,"Đổi phím","Quay lại"]
		"keys":
			var list := PackedStringArray()
			for i in Controls.DEFAULT.size():
				var action:String=Controls.DEFAULT.keys()[i]
				list.append(Controls.LABELS[i]+"|"+("..." if binding and i==index else OS.get_keycode_string(data.keys.get(action,Controls.DEFAULT[action]))))
			list.append("Mặc định")
			list.append("Quay lại")
			return list
	return []

func change(next:String,selected:int=0) -> void:
	resume_time=race.time if mode=="pause" and next=="run" else -1.0
	mode=next
	index=selected
	binding=false
	note=""
	race.paused=mode=="pause"
	controls.release()
	panel.queue_redraw()

func start() -> void:
	race=Race.new(road,42)
	countdown=3
	shown.clear()
	expiry=0
	tip=""
	sound.last=[0,0,0,0]
	sound.hit_cues=0
	change("count")
	camera.fov=59
	display(1,0)

func pause_game() -> void:
	if mode in ["count","run"]:
		before_pause=mode
		change("pause")

func _notification(what:int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		pause_game()

func _input(event:InputEvent) -> void:
	if not event is InputEventKey or event.echo: return
	if not event.pressed:
		controls.receive(event)
		return
	if event.alt_pressed: return
	var key:int=event.keycode
	if mode=="run": controls.receive(event)
	if key==KEY_F12:
		capture()
		return
	if key==KEY_F11:
		data.full=not data.full
		apply_screen()
		data.save()
		return
	if key==KEY_F3 and OS.is_debug_build(): debug_visible=not debug_visible
	if mode in ["run","count"]:
		if key==KEY_ESCAPE: pause_game()
		return
	sound.cue("click",1.43)
	note=""
	var enter := key in [KEY_ENTER,KEY_KP_ENTER]
	if binding:
		if key!=KEY_ESCAPE:
			var action:String=Controls.DEFAULT.keys()[index]
			if key in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_ENTER,KEY_KP_ENTER,KEY_F3,KEY_R,KEY_ALT,KEY_CTRL,KEY_SHIFT]:
				note="Phím dành cho hệ thống"
				return
			for other:String in Controls.DEFAULT:
				if other!=action and data.keys.get(other,Controls.DEFAULT[other])==key:
					note="Phím đã dùng • Esc để hủy"
					return
			data.keys[action]=key
			controls.install(data.keys)
			data.save()
		binding=false
		return
	if key==KEY_ESCAPE:
		match mode:
			"pause": change(before_pause)
			"keys": change("settings",5)
			"title": index=3
			_: change("title")
		return
	if mode=="results":
		if enter or key==KEY_R: start()
		return
	if mode=="help":
		if enter: change("title",1)
		return
	if key in [KEY_UP,KEY_DOWN,KEY_W,KEY_S]:
		index=wrapi(index+(-1 if key in [KEY_UP,KEY_W] else 1),0,options().size())
		return
	if mode=="settings" and (enter or key in [KEY_LEFT,KEY_RIGHT]):
		match index:
			0: data.hd=not data.hd
			1: data.full=not data.full
			2: data.low=not data.low
			3: data.shake=not data.shake
			4: data.volume=clampi(data.volume+(-1 if key==KEY_LEFT else 1),0,10)
			5: change("keys")
			6: change("title",2)
		if mode=="settings" and index<=2: apply_screen()
		data.save()
	elif enter:
		match mode:
			"title":
				match index:
					0: start()
					1: change("help")
					2: change("settings")
					3: get_tree().quit()
			"pause":
				match index:
					0: change(before_pause)
					1: start()
					2: change("title")
					3: get_tree().quit()
			"keys":
				if index==10: change("settings",5)
				elif index==9:
					data.keys={}
					controls.install({})
					data.save()
				else: binding=true

func capture() -> void:
	var start:=Time.get_ticks_usec()
	if not shots.accept(start): return
	await RenderingServer.frame_post_draw
	if not is_inside_tree(): return
	var ready:=Time.get_ticks_usec()
	var image:=get_viewport().get_texture().get_image()
	shots.enqueue(image,mode,Engine.get_frames_drawn(),ready-start,Time.get_ticks_usec()-ready)

func _exit_tree() -> void:
	shots.finish()
	if metrics: metrics.close()

func _physics_process(dt:float) -> void:
	if playback:
		var prior := mode
		playback.step(mode)
		if prior!=mode: return
	if mode=="count":
		countdown-=dt
		if countdown<=0.000001:
			mode="run"
			controls.pending=0
			controls.pulse=false
	elif mode=="run":
		race.tick(controls.read())
		var p := race.riders[0]
		if p.finish>=0:
			data.hints=false
			data.record(p.finish)
			change("results")
		elif data.hints:
			if expiry<race.time: tip=""
			if race.time<2.8: prompt("gas","Giữ %s hoặc ↑ để tăng ga"%Controls.label(data.keys,"gas"))
			elif p.energy>=50: prompt("boost","%s  •  Dùng 50 điểm Lướt gió"%Controls.label(data.keys,"boost"))
			elif race.in_reach: prompt("hit","%s / %s   Đấm      %s / %s   Đạp"%[Controls.label(data.keys,"punch_l"),Controls.label(data.keys,"punch_r"),Controls.label(data.keys,"kick_l"),Controls.label(data.keys,"kick_r")])
			elif p.drafting: prompt("wind","Bám sau xe để nạp Lướt gió")

func prompt(id:String,text:String) -> void:
	if shown.has(id): return
	shown[id]=true
	tip=text
	expiry=race.time+2.8

func _process(delta:float) -> void:
	elapsed+=delta
	shots.poll()
	display(Engine.get_physics_interpolation_fraction(),delta)
	sound.mix(race.riders[0],mode=="run",data.volume)
	panel.queue_redraw()
	if metrics:
		var now := Time.get_ticks_usec()
		var size := DisplayServer.window_get_size()
		var p := race.riders[0]
		metrics.store_csv_line([mode,str(race.time),str(p.s),str(p.d),str(p.v),str(road.curvature(p.s)),str((now-last_frame)*0.001),str(size.x),str(size.y),str(race.order().find(p)+1),str(p.falls),str(p.hits),str(p.turbo),str(data.best),str(Engine.get_frames_drawn())])
		if mode!="run" and Engine.get_frames_drawn()%60==0: metrics.flush()
		last_frame=now

func display(alpha:float,delta:float=Race.STEP) -> void:
	if mode in ["pause","results"]: return
	# Hold the presented sample until a new physics tick exists.
	if mode=="run" and race.time==resume_time: return
	var p := race.riders[0]
	var menu := mode in ["title","settings","keys","help"]
	var s := lerpf(p.last_s,p.s,alpha) if not menu else 28.0
	var d := lerpf(p.last_d,p.d,alpha) if not menu else 1.0
	if not menu:
		var offset:=p.visual_shift(alpha)
		s+=offset.x
		d+=offset.y
	course.cull(s)
	for q in race.riders:
		var bike := views[q.id]
		bike.visible=q==p or (q.s-s> -2.35 and q.s-s<210 and q.finish<0)
		if menu:
			bike.visible=q==p
			if q==p:
				bike.transform=road.frame(s,d)
				bike.pose(showroom)
				bike.visible=true
		else:
			var shift:=q.visual_shift(alpha)
			bike.transform=road.frame(lerpf(q.last_s,q.s,alpha)+shift.x,lerpf(q.last_d,q.d,alpha)+shift.y)
	# Sample all frames before resolving either direction of a trade.
	if not menu:
		for q in race.riders:
			var bike:=views[q.id]
			if not bike.visible: continue
			var active:=q.flash>0 and q.hit_target>=0 and q.hit_target<views.size()
			var victim:Bike=views[q.hit_target] if active else null
			bike.pose(q,road,alpha,victim)
	for i in cars.size():
		var c := race.traffic[i]
		cars[i].visible=not menu and c.s-s> -2.0 and c.s-s<(245 if data.low else 350)
		if cars[i].visible:
			cars[i].transform=road.frame(lerpf(c.last_s,c.s,alpha),c.d)
			if c.v<0: cars[i].rotate_object_local(Vector3.UP,PI)
	for i in dust.size():
		var node := dust[i]
		node.visible=not menu and not data.low and absf(d)>5.25 and p.v>8
		if node.visible:
			var phase := fmod(race.time*2+i*0.071,1)
			node.position=road.frame(s-0.82-phase*3,d+sin(i*7)*phase*0.47).origin+Vector3.UP*phase*0.59
	if menu:
		camera.fov=40
		camera.position=road.frame(s,d).origin+Vector3(2.38+sin(elapsed*0.24)*0.29,1.14,2.62)
		camera.look_at(road.frame(s,d).origin+Vector3(-0.71,0.92,0.62))
	else:
		var target := 59+minf(p.v/9.3,6)+minf(1,p.turbo*4)*7
		camera.fov=lerpf(camera.fov,target,1.0-exp(-9.05*delta))
		var eye := road.frame(s-4.68,d*0.95).origin+Vector3.UP*2.21
		var look := road.frame(s+14,d*0.92).origin+Vector3.UP*0.34
		if p.state!=Rider.RIDING:
			var t:=maxf(0,p.down-(1.0-alpha)/60.0)
			var weight:=smoothstep(0,0.46,t)*(1-smoothstep(2.30,2.99,t))
			var frame:=road.frame(s,d)
			var pan:=frame.basis.x*p.fall_side
			eye+=(pan*1.84+Vector3.UP*0.35+frame.basis.z*0.6)*weight
			var focus:=frame.origin+pan*0.93+Vector3.UP*0.77
			look=eye+((look-eye).normalized().lerp((focus-eye).normalized(),weight)).normalized()*16
		camera.look_at_from_position(eye,look)
		if data.shake:
			camera.position+=camera.basis.x*(p.hurt+p.flash)*sin(race.time*110)*0.19
