class_name Road
extends RefCounted

const LENGTH := 4200.0
const START := -100
var points := PackedVector3Array()
var bends := PackedFloat32Array()

func _init() -> void:
	var pos := Vector3.ZERO
	var heading := 0.0
	for i in range(START,4601):
		var s := float(i)
		var k := bend(s,115,250,-0.0041) + bend(s,300,465,0.0033)
		k += bend(s,700,1040,0.002) + bend(s,1220,1500,-0.0026)
		k += bend(s,1680,1960,-0.0049) + bend(s,2080,2360,0.0053)
		k += bend(s,2470,2700,-0.003) + bend(s,3680,3970,0.0024)
		var grade := bend(s,180,345,0.033) + bend(s,345,520,-0.033)
		grade += bend(s,1320,1920,0.07) + bend(s,2110,2710,-0.034) + bend(s,3610,4140,-0.038)
		points.append(pos)
		bends.append(k)
		heading += k
		pos += Vector3(sin(heading),grade,-cos(heading)).normalized()

func bend(s:float,a:float,b:float,peak:float) -> float:
	return peak*sin(PI*(s-a)/(b-a)) if s>a and s<b else 0.0

func curvature(s:float) -> float:
	return bends[clampi(roundi(s)-START,0,bends.size()-1)]

func center(s:float) -> Vector3:
	var f := clampf(s-START,0,points.size()-2)
	return points[int(f)].lerp(points[int(f)+1],f-floorf(f))

func frame(s:float,d:float=0) -> Transform3D:
	var forward := (center(s+1)-center(s-1)).normalized()
	var right := forward.cross(Vector3.UP).normalized()
	return Transform3D(Basis(right,right.cross(forward),-forward),center(s)+right*d)

func zone(s:float) -> String:
	if s<600: return "BẾN CẢNG"
	if s<1650: return "BỜ BIỂN"
	if s<2850: return "ĐÈO ĐÁ"
	if s<3650: return "CẦU THÉP"
	return "DỐC VỀ ĐÍCH"

