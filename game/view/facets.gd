class_name Facets
extends RefCounted
# Batch static facets by track sector or articulated part.
static var material:StandardMaterial3D
var st := SurfaceTool.new()
var tr := Transform3D.IDENTITY
var count := 0
func _init() -> void:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if not material:
		material=StandardMaterial3D.new()
		material.vertex_color_use_as_albedo=true
		material.cull_mode=BaseMaterial3D.CULL_DISABLED
		material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED

func face(a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color,lit:bool=true) -> void:
	var n := tr.basis*(b-a).cross(c-a).normalized()
	var light := 0.63+0.24*absf(n.y)+0.24*absf(n.dot(Vector3(-0.8,0.4,0.45))) if lit else 1.0
	st.set_color(Color(col.r*light,col.g*light,col.b*light))
	for p:Vector3 in [a,b,c,a,c,d]:
		st.add_vertex(tr*p)
	count+=1

func box(p:Vector3,size:Vector3,col:Color,rot:Basis=Basis.IDENTITY) -> void:
	var x := rot.x*size.x*0.5
	var y := rot.y*size.y*0.5
	var z := rot.z*size.z*0.5
	for signum:float in [-1.0,1.0]:
		var q := p+x*signum
		face(q-y-z,q+y-z,q+y+z,q-y+z,col)
		q=p+y*signum
		face(q-x-z,q+x-z,q+x+z,q-x+z,col)
		q=p+z*signum
		face(q-x-y,q+x-y,q+x+y,q-x+y,col)

func tube(a:Vector3,b:Vector3,r:float,t:float,col:Color,n:int=8,scale:Vector3=Vector3.ONE,caps:bool=true) -> void:
	var axis := (b-a).normalized()
	var x := axis.cross(Vector3.UP if absf(axis.y)<0.95 else Vector3.FORWARD).normalized()
	var y := axis.cross(x)
	var u := x*scale
	for i in n:
		var angle := TAU*(i+1)/n
		var w := (x*cos(angle)+y*sin(angle))*scale
		face(a+r*u,a+r*w,b+t*w,b+t*u,col)
		if caps:
			face(a,a+r*u,a+r*w,a,col)
			face(b,b+t*w,b+t*u,b,col)
		u=w

func mount(parent:Node3D) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	parent.add_child(node)
	if count>0:
		node.mesh=st.commit()
		node.material_override=material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node
