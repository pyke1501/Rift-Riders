extends SceneTree
# Integration probe for the unmodified v0.1 main scene. Run headless in an isolated profile.
var game:Node
func key(code:Key,pressed:bool):
	var e := InputEventKey.new()
	e.keycode=code
	e.pressed=pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func _initialize() -> void:
	call_deferred("probe")
func probe() -> void:
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.data.keys={}
	game.controls.install({})
	game.start()
	game.change("run")
	var p:Rider=game.race.riders[0]
	p.v=50
	p.snapshot()
	game.race.tick(Orders.new())
	game.display(0.5)
	key(KEY_U,true)
	print("U held, pending before pause = ",game.controls.pending)
	key(KEY_ESCAPE,true)
	key(KEY_ESCAPE,false)
	key(KEY_U,false)
	print("Paused mode = ",game.mode," U released inside pause")
	game.display(0.05)
	var loc:Vector3=game.views[0].position
	var fov:float=game.camera.fov
	game.display(0.95)
	print("Between alpha .05 and .95 paused: bike movement m=",loc.distance_to(game.views[0].position)," FOV difference=",game.camera.fov-fov)
	key(KEY_ENTER,true)
	key(KEY_ENTER,false)
	key(KEY_U,true)
	print("Mode = ",game.mode," first new U pending = ",game.controls.pending," (expected -2)")
	key(KEY_U,false)
	key(KEY_U,true)
	print("Second new U pending = ",game.controls.pending)
	key(KEY_U,false)
	quit()
