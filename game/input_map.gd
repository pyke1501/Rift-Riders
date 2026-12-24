class_name Controls
extends RefCounted
const DEFAULT := {"gas":KEY_W,"brake":KEY_S,"left":KEY_A,"right":KEY_D,"punch_l":KEY_J,"punch_r":KEY_L,"kick_l":KEY_U,"kick_r":KEY_O,"boost":KEY_SPACE}
const LABELS := ["Ga","Phanh","Lái trái","Lái phải","Đấm trái","Đấm phải","Đạp trái","Đạp phải","Lướt gió"]
const ALT := {"gas":KEY_UP,"brake":KEY_DOWN,"left":KEY_LEFT,"right":KEY_RIGHT}
var blocked := {}
var pending := 0
var pulse := false
static func label(keys:Dictionary,action:String) -> String:
	return OS.get_keycode_string(keys.get(action,DEFAULT[action]))

func install(keys:Dictionary) -> void:
	blocked.clear()
	pending=0
	pulse=false
	for action:String in DEFAULT:
		if InputMap.has_action(action): InputMap.erase_action(action)
		InputMap.add_action(action)
		for code:int in [keys.get(action,DEFAULT[action]),ALT.get(action,0)]:
			if code==0: continue
			var event := InputEventKey.new()
			event.keycode=code
			InputMap.action_add_event(action,event)

func release() -> void:
	pending=0
	pulse=false
	blocked.clear()
	for action:String in DEFAULT:
		if Input.is_action_pressed(action): blocked[action]=true

func receive(event:InputEventKey) -> void:
	for key:String in DEFAULT:
		if event.is_action_released(key) and not Input.is_action_pressed(key): blocked.erase(key)
		if blocked.has(key) or not event.is_action_pressed(key): continue
		match key:
			"punch_l": pending=-1
			"punch_r": pending=1
			"kick_l": pending=-2
			"kick_r": pending=2
			"boost": pulse=true

func pressed(action:String) -> bool:
	if not Input.is_action_pressed(action):
		blocked.erase(action)
		return false
	return not blocked.has(action)

func read() -> Orders:
	var o := Orders.new()
	o.gas=pressed("gas")
	o.brake=pressed("brake")
	o.turn=float(pressed("right"))-float(pressed("left"))
	o.attack=pending
	o.boost=pulse
	pending=0
	pulse=false
	return o
