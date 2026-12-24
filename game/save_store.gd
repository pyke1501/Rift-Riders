class_name SaveStore
extends RefCounted
var best := 0.0
var full := false
var hd := false
var low := false
var shake := true
var volume := 7
var hints := true
var keys := {}
var path:String
var warning := ""

func _init(folder:String="user://") -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	path=folder.path_join("profile.cfg")
	if not FileAccess.file_exists(path): return
	var cfg := ConfigFile.new()
	# Parse a copy so a malformed profile does not flood the engine log.
	var err := cfg.parse(FileAccess.get_file_as_string(path))
	var valid:bool= err==OK and cfg.get_value("data","version",0)==1
	var defaults := values()
	for key:String in defaults:
		if not cfg.has_section_key("data",key) or typeof(cfg.get_value("data",key))!=typeof(defaults[key]): valid=false
	if valid:
		var map:Dictionary=cfg.get_value("data","keys")
		for action in map:
			if typeof(action)!=TYPE_STRING or typeof(map[action])!=TYPE_INT: valid=false
	if not valid:
		var backup := path+".bad-"+str(Time.get_unix_time_from_system())
		DirAccess.copy_absolute(path,backup)
		warning="Đã dùng mặc định • Hồ sơ cũ được giữ riêng"
		return
	for key:String in defaults: set(key,cfg.get_value("data",key))
	volume=clampi(volume,0,10)
	if not is_finite(best) or best<0: best=0

func values() -> Dictionary:
	return {"best":best,"full":full,"hd":hd,"low":low,"shake":shake,"volume":volume,"keys":keys,"hints":hints}

func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("data","version",1)
	var data := values()
	for key:String in data: cfg.set_value("data",key,data[key])
	if cfg.save(path)!=OK: warning="Không thể ghi hồ sơ"

func record(t:float) -> void:
	if t>0 and (best<=0 or t<best): best=t
	save()


