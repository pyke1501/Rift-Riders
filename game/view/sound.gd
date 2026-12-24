class_name RideSound
extends Node
var voices:Dictionary={}
var hit_cues := 0
var last := [0,0,0,0]
func _ready() -> void:
	for bus:String in ["Motor","Effects"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count-1,bus)
	for key:String in ["engine","wind","brake","impact","hit","click"]:
		var file := "res://audio/"+key+".wav"
		if not ResourceLoader.exists(file): continue
		var player := AudioStreamPlayer.new()
		add_child(player)
		voices[key]=player
		var clip:AudioStreamWAV=load(file)
		player.stream=clip
		player.bus="Effects"
		if key=="hit": player.max_polyphony=6
		if key in ["engine","wind"]:
			clip.loop_mode=AudioStreamWAV.LOOP_FORWARD
			clip.loop_end=int(clip.get_length()*clip.mix_rate)
			player.bus="Motor"
			player.volume_db=-65
			if DisplayServer.get_name()!="headless": player.play()

func cue(key:String,pitch:float=1.0) -> void:
	if not voices.has(key): return
	var a:AudioStreamPlayer=voices[key]
	a.volume_db=-8
	a.pitch_scale=pitch
	if DisplayServer.get_name()!="headless": a.play()

func mix(p:Rider,running:bool,volume:int) -> void:
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(volume/10.0,0.0001)))
	AudioServer.set_bus_mute(1,not running)
	if not running: return
	if voices.has("engine"):
		voices.engine.pitch_scale=0.62+p.v*0.024
		voices.engine.volume_db=-16 if p.state==Rider.RIDING else -36
	if voices.has("wind"): voices.wind.volume_db=-46+p.v*0.47
	if p.bumps>last[0] or p.falls>last[1]: cue("impact",0.77)
	for i in maxi(0,p.hits+p.received-last[2]-last[3]):
		cue("hit",0.71)
		hit_cues+=1
	last=[p.bumps,p.falls,p.hits,p.received]
	if p.braking and p.v>15 and voices.has("brake") and not voices.brake.playing: cue("brake",0.91)
