class_name Course
extends Node3D
var road:Road
var chunks:Array[Node3D]=[]
var rng := RandomNumberGenerator.new()
var low := false

func build(path:Road,end:int) -> void:
	road=path
	rng.seed=481
	var env := Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	var sky := ShaderMaterial.new()
	sky.shader=preload("res://view/coast.gdshader")
	env.sky.sky_material=sky
	env.fog_enabled=true
	env.fog_light_color=Color("ffd4ab")
	env.fog_density=0.0021
	env.fog_sky_affect=0
	var world := WorldEnvironment.new()
	world.environment=env
	add_child(world)
	sea()
	for start in range(-80,end+100,80):
		var f := Facets.new()
		for i in range(start,start+80,4):
			strip(f,i,4,-7,7,-0.05,Color("988682"))
			strip(f,i,4,-5.25,5.25,0,Color("494457") if i%8==0 else Color("474255"))
			for x:float in [-5.1,-1.75,5.1]:
				strip(f,i,4,x-0.07,x+0.07,0.012,Color("ffc444") if x==-1.75 else Color("fff3d9"))
			if i%12==0: strip(f,i,4,1.67,1.83,0.015,Color("fff7e4"))
			f.tr=path.frame(i)
			decor(f,i)
			for side:float in [-1.0,1.0]:
				f.box(Vector3(side*7,0.38,0),Vector3(0.15,0.92,0.18),Color("453d52"))
				f.box(Vector3(side*7,0.58,-2),Vector3(0.16,0.22,4.12),Color("bfb1a6"))
				f.box(Vector3(side*6.92,0.79,0),Vector3(0.2,0.12,0.22),Color("ff7238"))
			f.tr=Transform3D.IDENTITY
		chunks.append(f.mount(self))

func strip(f:Facets,s:float,len_m:float,x:float,y:float,h:float,c:Color) -> void:
	var a := road.frame(s)
	var b := road.frame(s+len_m)
	f.face(a*Vector3(x,h,0),a*Vector3(y,h,0),b*Vector3(y,h,0),b*Vector3(x,h,0),c,false)

func cull(s:float) -> void:
	for i in chunks.size():
		var ds := i*80-80-s
		chunks[i].visible=ds>=-125 and ds<(260 if low else 440)

func decor(f:Facets,i:int) -> void:
	var pier := i<600
	# Keep the inside of the coast bend and the ridge sightline open.
	var setback := 6.0 if (i>=1272 and i<=1436) or (i>=1832 and i<=1996) else 0.0
	var bridge := i>=2850 and i<3650
	var hill := i>=1650 and i<2850
	var steel := Color("254055")
	var hot := Color("e36135")
	var cream := Color("ffeed2")
	if i%40==0:
		for side:float in [-1.0,1.0]:
			if side>0 and i%320!=0: continue
			var x := side*rng.randf_range(170,275)
			var top := rng.randf_range(12,34) if side>0 else rng.randf_range(12,58)
			f.tube(Vector3(x,-30,0),Vector3(x+14,top,4),87,6,Color("695874") if x<0 else Color("696581"),6)
	if not bridge:
		f.box(Vector3(-16,-2,0),Vector3(19,3.78,4.25),Color("a57150") if pier else Color("917751"))
		if i%8==0 and not pier:
			var h := rng.randf_range(6,19) if hill else rng.randf_range(2,8)
			var x := rng.randf_range(-19,-14)-setback
			f.tube(Vector3(x,-5,0),Vector3(x-2,h,0),7.8,4.7,Color(["925d50","784e4a","aa7057"][rng.randi()%3]),6)
			f.tube(Vector3(x-2,h,0),Vector3(x-3,h+1.4,0),4.82,3.1,Color("525534"),6)
		if i%12==0:
			var x := -rng.randf_range(8.9,11.9)-setback
			var h := rng.randf_range(3.7,8.1)
			f.tube(Vector3(x,-0.3,0),Vector3(x+0.28,h,0),0.21,0.09,Color("523740"),5)
			for j in 3:
				f.tube(Vector3(x+0.23,h*(0.44+j*0.19),0),Vector3(x+0.23,h*(0.97+j*0.17),0),h*(0.24-j*0.044),0.02,Color(["1c4242","286154","53724c"][j]),7)
		if pier:
			f.box(Vector3(15,-2,0),Vector3(17.0,3.72,4.35),Color("806564"))
			if i%16==0:
				for j in rng.randi_range(1,3):
					var c := Color(["af4340","316586","e5943c","55817a"][rng.randi()%4])
					f.box(Vector3(-14,1.24+2.56*j,0),Vector3(3.1,2.54,11.9),c)
					for r in 12: f.box(Vector3(-12.41,1.24+2.56*j,r-5.5),Vector3(0.1,2.5,0.2),c.darkened(0.18))
			if i%80==16:
				for side:float in [-1.0,1.0]:
					f.box(Vector3(15+side*3,7,0),Vector3(0.95,14,1.36),hot,Basis(Vector3.FORWARD,-side*0.12))
				f.box(Vector3(19,14,0),Vector3(24,1,1.4),hot)
				f.box(Vector3(15,16,0),Vector3(1.2,9,1.2),hot)
				f.tube(Vector3(15,20,0),Vector3(30,14,0),0.082,0.082,steel,4)
				f.tube(Vector3(15,20,0),Vector3(8,14,0),0.082,0.082,steel,4)
				f.tube(Vector3(25,14,0),Vector3(25,6,0),0.053,0.053,steel,4)
				f.box(Vector3(25,5.6,0),Vector3(1.35,0.75,1.35),cream)
	else:
		for side:float in [-1.0,1.0]:
			f.box(Vector3(7.47*side,1.17,-2),Vector3(0.44,0.34,4.06),steel)
			if i%24==0:
				f.box(Vector3(7.58*side,2.5,0),Vector3(0.8,16,1.15),steel)
				f.box(Vector3(7.53*side,5.5,-6),Vector3(0.44,0.48,15),Color("46677c"),Basis(Vector3.RIGHT,0.65))
				f.box(Vector3(7.53*side,5.5,-18),Vector3(0.44,0.48,15),steel,Basis(Vector3.RIGHT,-0.65))
		if i%24==0:
			f.box(Vector3(0,10,0),Vector3(16,0.87,1.2),steel)
			var shade := Color("303145") if i%48==0 else Color("363447")
			f.box(Vector3(0,0.021,0),Vector3(13.5,0.009,1.15),shade)
			for lateral:float in [-1.0,1.0]:
				f.box(Vector3(lateral*4,0.019,-3.15),Vector3(0.58,0.007,8.5),shade,Basis(Vector3.UP,lateral*0.73))
	if i%40==0 and not bridge:
		var x := -7.7 if i%80==0 else 7.7
		f.tube(Vector3(x,-1,0),Vector3(x,6,0),0.116,0.065,steel)
		f.tube(Vector3(x,6,0),Vector3(x*0.72,6.48,0),0.076,0.076,steel)
		f.box(Vector3(x*0.72,6.46,0),Vector3(1.17,0.14,0.4),cream)
	var k := road.curvature(i+37)
	if absf(k)>0.0027 and i%20==0:
		var x := -7.42*signf(k)
		f.box(Vector3(x,1.25,0),Vector3(0.12,2.5,0.16),steel)
		f.box(Vector3(x,2.1,0),Vector3(1.35,1.35,0.12),Color("ffbe31"))
		for j:float in [-1.0,1.0]:
			f.box(Vector3(x,j*0.23+2.1,0.08),Vector3(0.27,0.78,0.05),Bike.INK,Basis(Vector3.BACK,j*signf(k)*0.81))
	if i in [0,4200]:
		for side:float in [-1.0,1.0]: f.box(Vector3(6.85*side,3,0),Vector3(0.54,7,0.85),hot)
		f.box(Vector3(0,6.22,0),Vector3(14.4,1.62,0.78),steel)
		for j in 24:
			f.box(Vector3((j-11.5)*0.44,0.034,0),Vector3(0.44,0.014,0.68),cream if j%2==0 else Bike.RUBBER)
		sign_text(i,Vector3(0,6.22,0.43),"R I F T    /    R I D E R S" if i==0 else "Đ Í C H    /    4 200 M",0.016)
	if i in [500,1000,1500,2000,2500,3000,3500,3700,4000]:
		f.box(Vector3(7,2,0),Vector3(0.12,4,0.22),steel)
		f.box(Vector3(6.25,3.1,0.45),Vector3(3.4,1.18,0.16),Color("05615c"))
		sign_text(i,Vector3(6.25,3.1,0.55),"Còn %d m"%(4200-i) if i>=3700 else ("Km %.1f"%(i/1000.0)).replace(".",","),0.0095)

func sign_text(i:int,p:Vector3,value:String,pixel:float) -> void:
	var tag := Label3D.new()
	tag.text=value
	tag.pixel_size=pixel
	tag.font_size=52
	tag.outline_size=0
	tag.visibility_range_end=218
	add_child(tag)
	tag.transform=road.frame(i)*Transform3D(Basis.IDENTITY,p)

func sea() -> void:
	var f := Facets.new()
	f.box(Vector3(0,-3.7,-2000),Vector3(7000,1,6000),Color("08608c"))
	for j in 1400:
		var z := rng.randf_range(-4600,50)
		f.box(Vector3(rng.randf_range(-800,900),-3.12,z),Vector3(rng.randf_range(6,32),0.06,0.6),Color("5b9ea6"))
	f.mount(self)
