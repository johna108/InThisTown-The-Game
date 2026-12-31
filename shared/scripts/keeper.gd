extends "res://shared/scripts/hero.gd"

var visitor:Node3D
var chatting := false

func paint(c:String) -> Material:
	var swatches := {HAIR:"a89b92","351a16":"685e57","603323":"d3c7b7","50291c":"938477","512819":"877569","562c1e":"b5a89b",RED:"d8bc94",HEM:"a88b65","efaa1d":"613c2d",SKIN:"c88653"}
	return super(swatches.get(c,c))

func _ready() -> void:
	chest = joint(self,"Cardigan",Vector3(0,.618,0))
	box(chest,Vector3(0,.258,0),Vector3(.716,.663,.49),.085,RED)
	box(chest,Vector3(0,.17,-.243),Vector3(.664,.66,.07),.034,"235345")
	box(chest,Vector3(0,.084,-.288),Vector3(.395,.194,.042),.02,"356854")
	box(chest,Vector3(-.154,.38,-.285),Vector3(.196,.086,.018),.009,IVORY)
	for s in [-1,1]:
		build_limb(s)
		box(chest,Vector3(s*.235,.53,-.206),Vector3(.085,.22,.106),.041,"235345")
	build_head()
	for s in [-1,1]:
		oval(head,Vector3(s*.071,-.133,-.306),Vector3(.185,.089,.09),"ede3ca").rotation.z = -.32*s
	oval(head,Vector3(0,-.087,-.318),Vector3(.103,.084,.094),SKIN)
	pack = joint(chest,"Anchor",Vector3.ZERO)
	scale = Vector3(1.08,1.03,1.08)

func _physics_process(dt:float) -> void:
	if not visitor: return
	var offset := visitor.global_position-global_position
	var near := offset.length()<6.
	var angle := atan2(-offset.x,-offset.z) if near else -2.1
	rotation.y = lerp_angle(rotation.y,angle,1.-exp(-6.*dt))
	animate(dt,Vector3.ZERO,true)
	if chatting: head.rotation.x += sin(elapsed*7.)*.095
	var greet := .86 if chatting else .51 if near else .06
	arms[0].rotation.x = greet*(.96+.16*sin(elapsed*4.))
	arms[0].rotation.z -= greet*.41

