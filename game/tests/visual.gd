extends SceneTree
var game:Node
var folder := ""
var fails := 0
func _initialize() -> void:
	call_deferred("play")

func snap(key:String) -> void:
	var intended:String="count" if key=="start" else (key if key in ["pause","results"] else ("title" if key=="menu" else "run"))
	for attempt in 6:
		game.mode=intended
		game.race.paused=intended=="pause"
		game.resume_time=-1.0
		game.display(1,0.0166667)
		game.panel.queue_redraw()
		await RenderingServer.frame_post_draw
		if game.mode==intended: break
	if game.mode!=intended: fails+=1
	var image := root.get_texture().get_image()
	if image.save_png(folder+key+".png")!=OK: fails+=1
	print("capture ",key," ",image.get_size())

func play() -> void:
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.data.hd="--hd" in OS.get_cmdline_user_args()
	game.data.low=false
	game.apply_screen()
	folder=ProjectSettings.globalize_path("res://")+"../.work/012/"+("1080/" if game.data.hd else "720/")
	DirAccess.make_dir_recursive_absolute(folder)
	await process_frame
	await snap("menu")
	game.start()
	await snap("start")
	game.mode="run"
	var r:Race=game.race
	var labels := {38:"pack",445:"bend",880:"port",2490:"pass",4010:"bridge",5100:"finish"}
	var sight := false
	for i in 7600:
		if game.mode=="pause": game.change("run")
		r.tick(null)
		var p := r.riders[0]
		game.camera.fov=59+minf(p.v/9.3,6)+minf(1,p.turbo*4)*7
		if labels.has(i): await snap(labels[i])
		if i==445:
			game.pause_game()
			await snap("pause")
			game.change("run")
		if not sight and p.s>1279:
			sight=true
			for low:bool in [false,true]:
				game.data.low=low
				game.apply_screen()
				await snap("visibility_low" if low else "visibility_medium")
			game.data.low=false
			game.apply_screen()
		if p.finish>=0:
			game.mode="results"
			game.data.best=p.finish
			await snap("results")
			break
	print("Visual race ",r.time)
	quit(1 if r.riders[0].finish<0 or fails else 0)
