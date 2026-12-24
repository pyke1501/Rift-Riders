extends RefCounted
# The worker owns one detached CPU image. No node, texture or viewport crosses threads.
const LIMIT:=2
var worker:=Thread.new()
var pending:Array[Dictionary]=[]
var errors:=0
var completed:=0
var rejected:=0
var last_press:=-1000000
var serial:=0
var log_times:=false
var last_error:=""

func accept(usec:int) -> bool:
	if usec-last_press<250000 or pending.size()+int(worker.is_started())>=LIMIT:
		rejected+=1
		return false
	last_press=usec
	return true

func enqueue(image:Image,mode:String,frame:int,wait_us:int,read_us:int) -> void:
	if pending.size()+int(worker.is_started())>=LIMIT:
		rejected+=1
		return
	if not image or image.is_empty():
		report("Không đọc được hình")
		return
	var name:String
	while true:
		serial+=1
		name="user://%s-%d-%d-%d.png"%[mode,int(Time.get_unix_time_from_system()),Time.get_ticks_usec(),serial]
		if not FileAccess.file_exists(name): break
	pending.append({"image":image,"path":name,"frame":frame,"wait":wait_us,"read":read_us})
	poll()

static func save(job:Dictionary) -> Dictionary:
	var before:=Time.get_ticks_usec()
	var bytes:PackedByteArray=job.image.save_png_to_buffer()
	job.erase("image")
	var encoded:=Time.get_ticks_usec()
	var f:=FileAccess.open(job.path,FileAccess.WRITE) if not bytes.is_empty() else null
	var ok:=false
	if f:
		ok=f.store_buffer(bytes)
		f.flush()
		ok=ok and f.get_error()==OK and f.get_length()==bytes.size()
		f.close()
	job.ok=ok
	job.encode=encoded-before
	job.write=Time.get_ticks_usec()-encoded
	return job

func report(message:String) -> void:
	errors+=1
	last_error=message
	push_error(message)

func poll(drain:bool=false) -> void:
	if worker.is_started() and (drain or not worker.is_alive()):
		var job:Dictionary=worker.wait_to_finish()
		if job.ok: completed+=1
		else: report("Không thể lưu ảnh "+str(job.path))
		if log_times:
			print("CAPTURE ",job.path," frame ",job.frame," wait/read/encode/write_us ",job.wait," ",job.read," ",job.encode," ",job.write," ok ",job.ok)
	if not pending.is_empty() and not worker.is_started():
		var task:Dictionary=pending.pop_front()
		var status:=worker.start(save.bind(task),Thread.PRIORITY_LOW)
		if status!=OK: report("Không khởi động được luồng lưu ảnh")

func finish() -> void:
	while worker.is_started() or not pending.is_empty(): poll(true)
