extends SceneTree
# Isolated pose review. No profile writes or changes to the normal race.
var game:Node
var frame:=0
var loops:=0
func _initialize() -> void:
	call_deferred("setup")

func setup() -> void:
	game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.data.hints=false
	begin()

func begin() -> void:
	game.start()
	game.change("run")
	var r:Race=game.race
	var p:=r.riders[0]
	p.s=710.0 if loops==0 else 3020.0
	p.d=1.65
	p.v=40.0
	p.snapshot()
	for q in r.riders:
		if q!=p: q.finish=0.1
	for car in r.traffic:
		car.s=-400.0
		car.v=0.0
		car.snapshot()
	r.all.assign([p])
	for car in game.cars: car.visible=false
	game.camera.fov=63.3

func _physics_process(dt:float) -> bool:
	if not game: return false
	if Input.is_key_pressed(KEY_ESCAPE): return true
	if game.mode=="pause": return false
	var r:Race=game.race
	var p:=r.riders[0]
	if frame==40:
		p.lateral=2.0 if loops==0 else -2.0
		p.fall()
	var o:=Orders.new()
	o.gas=true
	r.tick(o)
	game.display(1,dt)
	game.panel.queue_redraw()
	frame+=1
	if frame>=265:
		loops+=1
		if loops>=2:
			print("Demo complete, two recoveries")
			return true
		frame=0
		begin()
	return false
