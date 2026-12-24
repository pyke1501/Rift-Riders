class_name InputPlayback
extends RefCounted
# Optional QA key trace, explicitly enabled with -- --play-input.
# No scripted actions, speed overrides or direct access to simulation state.
var lines:PackedStringArray
var index := 0
var age := 0
var previous := ""
var focus_ticks := 0

func _init() -> void:
	lines=FileAccess.get_file_as_string("user://input.tsv").strip_edges().split("\n",false)

func step(mode:String) -> void:
	# Reapply the trace's explicit resume key if the desktop interrupted a test.
	if mode=="pause" and index<lines.size() and not lines[index].begins_with("pause\t"):
		focus_ticks+=1
		if focus_ticks==90:
			for down:bool in [true,false]:
				var resume := InputEventKey.new()
				resume.keycode=KEY_ESCAPE
				resume.pressed=down
				Input.parse_input_event(resume)
			Input.flush_buffered_events()
			focus_ticks=0
		return
	focus_ticks=0
	if mode!=previous:
		previous=mode
		age=0
	while index<lines.size():
		var fields := lines[index].strip_edges().split("\t")
		if fields.size()!=4:
			index+=1
			continue
		if fields[0]!=mode or int(fields[1])>age: break
		index+=1
		var e := InputEventKey.new()
		e.keycode=OS.find_keycode_from_string(fields[2])
		e.pressed=fields[3]=="1"
		Input.parse_input_event(e)
	Input.flush_buffered_events()
	age+=1

