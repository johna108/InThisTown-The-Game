extends SceneTree

func _initialize() -> void:
	var h = preload("res://shared/scripts/hero.gd").new()
	root.add_child(h)
	verify.call_deferred(h)

func verify(h:Node3D) -> void:
	var poses := 0
	var valid := true
	var largest := 0.
	for motion in [[0.,0.,true],[5.2,0.,true],[8.5,0.,true],[8.5,8.1,false],[8.5,-7.,false],[5.2,0.,true],[0.,0.,true]]:
		for i in 40:
			var before:float = h.legs[0].rotation.x
			h.animate(1./60.,Vector3(0,motion[1],motion[0]),motion[2])
			largest = maxf(largest,absf(h.legs[0].rotation.x-before))
			for n in [h.chest,h.head,h.pack,h.legs[0],h.feet[1],h.arms[0]]:
				valid = valid and n.global_transform.is_finite()
			poses += 1
	print("Animation frames: ",poses,"  peak leg rotation per frame: ",largest)
	quit(0 if valid and largest<.32 and h.air<.01 and h.speed<.01 else 1)
