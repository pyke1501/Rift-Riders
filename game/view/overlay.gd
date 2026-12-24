class_name Overlay
extends Control
const NAVY := Color("0b1323")
const PANEL := Color("101e30ee")
const AQUA := Color("43f9d1")
const SNOW := Color("f6f5ec")
const ORANGE := Color("ff7749")
const SUB := Color("adbfce")
var game:Node
var normal := SystemFont.new()
var heavy := SystemFont.new()
var sport := SystemFont.new()

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	for font:SystemFont in [normal,heavy,sport]:
		font.font_names=PackedStringArray(["Segoe UI","Arial"])
		font.font_weight=600 if font==normal else 900
	sport.font_italic=true

static func clock(sec:float) -> String:
	var ms := roundi(sec*1000)
	return "%02d:%02d.%03d"%[ms/60000,(ms/1000)%60,ms%1000]

func rect(x:float,y:float,w:float,h:float,c:Color) -> void:
	draw_rect(Rect2(x,y,w,h),c)

func plate(x:float,y:float,w:float,h:float,c:Color,slant:float=10) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(x+slant,y),Vector2(x+w+slant,y),Vector2(x+w,y+h),Vector2(x,y+h)]),c)

func txt(x:float,y:float,value:String,px:int=20,c:Color=SNOW,bold:int=0,align:int=0) -> void:
	var font := normal if bold==0 else (heavy if bold==1 else sport)
	var point := Vector2(x-align*font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*0.5,y)
	draw_string(font,point,value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)

func fit(value:String,px:int,width:float,font:Font) -> int:
	var actual := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	return maxi(1,mini(px,floori(px*width/maxf(1,actual))))

static func key_hint(r:Race,side:int,keys:Dictionary) -> String:
	if r.danger(side): return "NÉ !"
	var bits := r.offer(side)
	var names := PackedStringArray()
	var suffix := "_l" if side<0 else "_r"
	if bits & Race.PUNCH: names.append(Controls.label(keys,"punch"+suffix))
	if bits & Race.KICK: names.append(Controls.label(keys,"kick"+suffix))
	return " / ".join(names)

static func wind_text(p:Rider) -> String:
	if p.energy>=100: return "ĐẦY"
	return "ĐANG NẠP" if p.drafting else "LƯỚT GIÓ"

func _draw() -> void:
	if not game: return
	var w := size.x
	var h := size.y
	var y := (h-720)/2
	var mode:String=game.mode
	if mode=="run" or mode=="count":
		racing(w,h)
		return
	if mode=="results":
		results(w,h)
		return
	if mode!="title": rect(0,0,w,h,Color("060b19a8"))
	var wide := mode=="help" or mode=="keys"
	var edge := 698 if wide else 485
	plate(-112,0,edge+112,h,Color("091322f5"),94)
	plate(edge+4,0,4,h,AQUA,94)
	for i in 3: plate(55+i*15,y+48,10,17,AQUA,7)
	txt(116,y+63,"ĐÈO GIÓ CẢNG     /     4,2 KM",15,SNOW,1)
	if mode=="title":
		txt(49,y+176,"RIFT",108,SNOW,2)
		txt(48,y+257,"RIDERS",100,AQUA,2)
		txt(57,y+297,"ĐUA ĐỐI KHÁNG     •     6 TAY ĐUA",16,SUB,1)
		plate(w-264,h-78,216,43,NAVY)
		txt(w-151,h-50,"CẢNG BIỂN    /    17:40",15,SNOW,1,1)
	else:
		txt(50,y+143,{"pause":"TẠM DỪNG","settings":"CÀI ĐẶT","help":"HƯỚNG DẪN","keys":"ĐỔI PHÍM"}[mode],50,AQUA,2)
	if mode=="help":
		var keys:Dictionary=game.data.keys
		var drive := "  ".join([Controls.label(keys,"gas"),Controls.label(keys,"brake"),Controls.label(keys,"left"),Controls.label(keys,"right")])
		var lines := ["Giữ ga và về đích trong ba hạng đầu để đạt.",
			drive+"  /  Mũi tên     Ga, phanh, trái, phải",
			"%s  /  %s     Đấm trái / phải khi chạy song song"%[Controls.label(keys,"punch_l"),Controls.label(keys,"punch_r")],
			"%s  /  %s     Đạp trái / phải, lấy đà lâu hơn"%[Controls.label(keys,"kick_l"),Controls.label(keys,"kick_r")],
			"Bám sau xe 4–14 m ở trên 70 km/h để nạp gió.",
			Controls.label(keys,"boost")+"     Dùng 50 điểm để tăng tốc 1,4 giây.",
			"Cảnh báo cam báo hướng sắp bị đánh.",
			"Tránh làn ngược chiều bên trái vạch vàng.",
			"Esc     Tạm dừng         F11     Toàn màn hình"]
		for i in lines.size(): txt(56,y+206+i*45,lines[i],fit(lines[i],20,615,normal),SNOW if i%3!=0 else AQUA)
	else:
		var options:PackedStringArray=game.options()
		var start := 349 if mode=="title" else 183
		for i in options.size():
			var selected:bool=i==game.index
			var top := y+start+i*(44 if mode=="keys" else 56)
			var width := 530 if wide else 384
			if selected:
				plate(51,top,width,42,AQUA)
				plate(40,top,6,42,ORANGE)
			var parts := options[i].split("|")
			txt(75,top+29,parts[0],21,NAVY if selected else SNOW,1)
			if parts.size()>1: txt(33+width,top+29,parts[1],fit(parts[1],19,width-194,heavy),NAVY if selected else AQUA,1,2)
			elif selected: txt(25+width,top+29,"»",25,NAVY,1,2)
	var help := "↑  ↓    Chọn      Enter    Xác nhận      Esc    Quay lại"
	if mode=="title": help="↑  ↓    Chọn      Enter    Xác nhận      F11    Toàn màn hình"
	if mode=="help": help="Enter  /  Esc    Quay lại"
	if game.binding: help="Nhấn phím mới hoặc Esc để hủy"
	if game.note!="": help=game.note
	txt(54,y+660,help,15,SUB)
	txt(54,y+691,"RIFT RIDERS    /    v"+game.version,13,AQUA,1)

func racing(w:float,h:float) -> void:
	var race:Race=game.race
	var p := race.riders[0]
	var pos := race.order().find(p)+1
	plate(24,24,251,79,PANEL,16)
	txt(54,83,str(pos),54,AQUA,2)
	txt(94,81,"/ 6",23,SNOW,2)
	txt(145,54,race.road.zone(p.s),15,SNOW,1)
	txt(145,80,"Còn %d m"%maxi(0,4200-int(p.s)),16,SUB)
	plate(24,103,251,5,Color("314357"),1)
	plate(24,103,maxf(1,251*p.s/4200),5,AQUA,1)
	plate(w-235,24,195,55,PANEL)
	txt(w-133,61,clock(race.time),26,SNOW,2,1)
	plate(24,h-89,247,64,PANEL)
	txt(47,h-61,"THĂNG BẰNG",16,SNOW,1)
	txt(246,h-61,str(int(p.balance)),18,AQUA,2,2)
	meter(44,h-49,201,p.balance,ORANGE if p.balance<43 else AQUA)
	plate(w-305,h-132,257,107,PANEL,20)
	txt(w-126,h-75,str(roundi(p.v*3.6)),56,SNOW,2,2)
	txt(w-108,h-75,"km/h",18,AQUA,2)
	txt(w-275,h-46,wind_text(p),15,AQUA,1)
	meter(w-174,h-58,106,p.energy,ORANGE if p.turbo>0 else AQUA)
	rect(w-121,h-58,2,10,NAVY)
	var cam:Camera3D=game.camera
	var reserved:Array[Rect2]=[Rect2(12,10,300,112),Rect2(w-250,10,250,92),Rect2(w/2-145,95,290,100),Rect2(0,h-115,290,115),Rect2(w-326,h-145,326,145),Rect2(w/2-248,h-82,496,82)]
	var contenders := race.riders.duplicate()
	contenders.sort_custom(func(a:Rider,b:Rider) -> bool: return absf(a.s-p.s)<absf(b.s-p.s))
	for q in contenders:
		if q.id==0 or q.finish>=0 or q.s-p.s>21 or q.s-p.s< -1.8 or q.state!=Rider.RIDING: continue
		if game.mode=="count" and q.s-p.s>5: continue
		var world:Vector3=game.views[q.id].global_position+Vector3.UP*1.95
		if cam.is_position_behind(world): continue
		var anchor := cam.unproject_position(world)
		for offset:Vector2 in [Vector2.ZERO,Vector2(0,-32),Vector2(-44,-28),Vector2(44,-28)]:
			var pt := anchor+offset
			var rect_tag := Rect2(pt-Vector2(42,26),Vector2(84,33))
			if not Rect2(Vector2.ZERO,size).encloses(rect_tag): continue
			if reserved.any(func(box:Rect2) -> bool: return box.intersects(rect_tag)): continue
			reserved.append(rect_tag)
			plate(pt.x-39,pt.y-23,74,23,PANEL,4)
			txt(pt.x,pt.y-6,Pilot.NAMES[q.id],14,SNOW,1,1)
			meter(pt.x-39,pt.y,74,q.balance,Color(Pilot.COLORS[q.id]),4)
			break
	for side:int in [-1,1]:
		var label := key_hint(race,side,game.data.keys) if p.live() else ""
		var x := w*0.5+side*w*0.33
		if label!="":
			var width := clampf(heavy.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+38,88,255)
			plate(x-width/2-5,h*0.55,width,36,ORANGE if race.danger(side) else AQUA)
			txt(x,h*0.55+25,label,fit(label,18,width-24,heavy),NAVY,1,1)
		if p.flash>0 and p.hit_side==side:
			plate(x-65,h*0.64,120,38,PANEL)
			txt(x,h*0.64+27,"TRÚNG!",22,AQUA,2,1)
		if p.hurt>0 and p.hurt_side==side:
			plate(x-80,h*0.71,150,38,PANEL)
			txt(x,h*0.71+27,"BỊ ĐÁNH",22,ORANGE,2,1)
	var msg := ""
	if game.mode=="count": msg=str(ceili(game.countdown))
	elif race.time<0.65 and p.state==Rider.RIDING: msg="ĐI !"
	elif p.state!=Rider.RIDING:
		if p.down<0.76: msg="NGÃ XE"
		elif p.down<1.34: msg="ĐỨNG DẬY"
		elif p.down<1.79: msg="TỚI CHỖ XE"
		elif p.down<2.30: msg="DỰNG XE"
		elif p.down<2.60: msg="DẮT XE"
		else: msg="LÊN XE"
	elif p.guard>0: msg="BẢO VỆ"
	elif p.turbo>0: msg="LƯỚT GIÓ"
	elif absf(p.d)>5.25: msg="TRỞ LẠI ĐƯỜNG"
	if msg!="":
		var big:bool=game.mode=="count" or (race.time<0.65 and p.state==Rider.RIDING)
		plate(w/2-128,109,240,75 if big else 40,PANEL,16)
		txt(w/2,166 if big else 137,msg, 50 if big else 20,AQUA,2,1)
	if game.tip!="" and p.state==Rider.RIDING:
		plate(w/2-202,h-62,396,37,PANEL)
		txt(w/2,h-37,game.tip,fit(game.tip,17,370,heavy),SNOW,1,1)
	if game.shots.last_error!="":
		txt(w/2,h-105,"Không lưu được ảnh F12. Kiểm tra thư mục hồ sơ.",16,ORANGE,1,1)
	if game.debug_visible:
		txt(39,151,"%.1f FPS   s %.2f   d %.2f   k %.5f"%[Engine.get_frames_per_second(),p.s,p.d,race.road.curvature(p.s)],17,AQUA)
		for dir:int in [-1,1]:
			for j in 2:
				var line := PackedVector2Array()
				for v:Vector2 in [Vector2(0,-1),Vector2(1,-1),Vector2(1,1),Vector2(0,1),Vector2(0,-1)]:
					line.append(cam.unproject_position(race.road.frame(p.s+v.y*p.fight.along_m[j],p.d+dir*lerpf(0.75,p.fight.reach_m[j],v.x)).origin+Vector3.UP))
				draw_polyline(line,AQUA if j==0 else ORANGE,2)

func meter(x:float,y:float,width:float,value:float,col:Color,height:float=9) -> void:
	rect(x,y,width,height,Color("354960"))
	if value>0: rect(x,y,width*value/100,height,col)

func results(w:float,h:float) -> void:
	var race:Race=game.race
	var p := race.riders[0]
	var list := race.order()
	var rank := list.find(p)+1
	var x := (w-960)/2
	var y := (h-590)/2
	rect(0,0,w,h,Color("050d1ac4"))
	plate(x,y,935,590,PANEL,40)
	txt(x+69,y+67,"ĐÈO GIÓ CẢNG     /     KẾT QUẢ",18,AQUA,1)
	txt(x+65,y+149,"HẠNG %d"%rank,67,SNOW,2)
	txt(x+70,y+199,"ĐẠT   /   TOP 3" if rank<=3 else "CHƯA ĐẠT   /   TOP 3",22,AQUA if rank<=3 else ORANGE,1)
	var labels := ["Thời gian","Kỷ lục cá nhân","Đòn trúng","Hạ đối thủ","Số lần ngã"]
	var values := [clock(p.finish),clock(game.data.best),str(p.hits),str(p.knockouts),str(p.falls)]
	for i in 5:
		txt(x+69,y+264+i*43,labels[i],19,SUB)
		txt(x+384,y+264+i*43,values[i],20,SNOW,1,2)
	for i in list.size():
		var q := list[i]
		var line := y+112+i*58
		plate(x+448,line,404,49,AQUA if q==p else Color("243349"))
		var col := NAVY if q==p else SNOW
		txt(x+476,line+32,str(i+1),20,col,2)
		txt(x+520,line+32,Pilot.NAMES[q.id],19,col,1)
		txt(x+830,line+32,clock(q.finish) if q.finish>=0 else "Chưa về đích",19,col,0,2)
	plate(x+59,y+498,260,48,AQUA)
	txt(x+194,y+530,"R  /  ENTER     ĐUA LẠI",18,NAVY,1,1)
	txt(x+362,y+530,"Esc    Về menu",18,SNOW)
