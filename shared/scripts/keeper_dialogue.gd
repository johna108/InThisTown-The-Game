extends RefCounted

const LINES := {
	"start":"Those knocks? I heard them coming from the water.",
	"route":"Go left at the barricade. Jump the low board.",
	"copy":"Check the relay box on your left. I left a tape inside.",
	"tape":"You found it. Play it for your mother before nine."
}
var current := ""
var clue := false
var heard := {}

func reset() -> void:
	heard.clear()
	current = ""
	clue = false

func next_page(has_tape:bool) -> String:
	if has_tape: return "" if heard.has("tape") else "tape"
	for topic in ["start","copy","route"]:
		if not heard.has(topic): return topic
	return ""

func enter(topic:String) -> void:
	current = topic
	if topic!="": heard[topic]=true
	if topic=="copy": clue=true

func choice(key:int) -> String:
	if key==KEY_E or key==KEY_ESCAPE: return ""
	if current!="tape":
		if key==KEY_1 and not heard.has("route"): return "route"
		if key==KEY_2 and not heard.has("copy"): return "copy"
	return current

func replies() -> PackedStringArray:
	var options := PackedStringArray()
	if current!="tape":
		if not heard.has("route"): options.append_array(["1","Which way home?"])
		if not heard.has("copy"): options.append_array(["2","Any proof?"])
	options.append_array(["E","Leave"])
	return options

func message() -> String:
	return "MR. VALE   /   NIGHT MART                       CURFEW CLOCK PAUSED\n\n"+LINES[current]
