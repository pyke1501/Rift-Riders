extends SceneTree
func _initialize() -> void:
	var target := ProjectSettings.globalize_path("res://").path_join("../GODOT_LICENSES.txt")
	var file := FileAccess.open(target,FileAccess.WRITE)
	file.store_string(Engine.get_license_text()+"\n")
	for component in Engine.get_copyright_info():
		file.store_line(component.name)
		for part in component.parts:
			file.store_line("  "+part.license)
			for line in part.copyright: file.store_line("  "+line)
	var texts := Engine.get_license_info()
	for key:String in texts:
		file.store_line("\n"+key+"\n"+texts[key])
	file.close()
	quit()
