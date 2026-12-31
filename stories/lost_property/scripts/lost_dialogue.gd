extends AudioStreamPlayer
const COPIES := "Behind the drawer was a classroom. Twenty years of lost kids. Every time a parent whistled, the school sent home a replacement. I found Kit's desk. He'd been here since Tuesday. So who'd been sleeping in the bunk above mine?"
const BOWING := "I did the dumbest thing I could think of. I clapped. Both Kits took a bow. Then one of them pointed at my coat. Sewn inside the collar was a little number. I had a desk too."
const REVERSE := "I gave Kit the whistle. He called for his big brother. I waited to see who came out of the drawer. Then my feet left the floor. He caught me. For the first time in twenty years, somebody had called a copy by mistake. And kept it."

const TAKES := {
	COPIES: "adam_copies",
	BOWING: "adam_bowing",
	REVERSE: "adam_reverse",
	"Kit had scratched a K on the school.": "adam_initial",
	"Then the shirts whistled for their kids.": "adam_owners",
	"In this town, if you lose something, you whistle and it comes running.": "adam_rule",
	"My little brother lost his front tooth at school.": "adam_tooth",
	"It brought the desk.": "adam_desk",
	"Kit borrowed my raincoat. Then it started raining.": "adam_rain",
	"I forgot to ask him to take it off.": "adam_coat",
	"I wasn't whistling.": "adam_silence",
	"The school was calling back its badges.": "adam_badges",
	"My coat was still back at the shop.": "adam_shop",
	"Catch the sleeve, Kit!": "adam_sleeve",
	"It flew straight through the office window.": "adam_window",
	"Then I saw who else was wearing one.": "adam_uniforms",
	"A brass whistle. Jammed in the electric sharpener.": "adam_brass",
	"He tried to whistle. Just air.": "adam_air",
	"He put his tooth back in.": "adam_tooth_back",
	"Kit. Don't.": "adam_stop",
	"The school got its uniforms back.": "adam_school",
	"I'm putting my initial on it.": "valf_initial",
	"Now I can get it back for the test.": "valf_test",
	"Thank you! I'll be here all week.": "valf_bow",
	"It's the pin! Get it OFF!": "valf_pin",
	"Now!": "valf_now",
	"See the K? I had detention on Tuesday.": "valf_detention",
	"Lift it and the desk comes out. Shut it and those kids hit the shutter.": "valf_warning",
	"Everybody duck!": "valf_duck",
	"What? We've got finals.": "valf_finals",
	"Arms up! Slip out!": "valf_arms",
	"For once, every shirt was present.": "sully_present"
}

# Seconds from clip start. Adam ending cues use ElevenLabs alignment.
const STARTS := {
	"adam_copies": [0, 0.44, 0.56, 1.04, 1.16, 1.28, 2.56, 3.04, 3.44, 3.6, 4, 5.04, 5.28, 5.52, 5.76, 6, 6.72, 6.8, 7.2, 7.44, 7.64, 8, 9.04, 9.2, 9.52, 9.84, 10.64, 10.84, 10.96, 11.24, 11.44, 12.72, 13.2, 13.52, 13.68, 14.04, 14.16, 14.32, 14.56, 14.88],
	"adam_bowing": [0, 0.16, 0.32, 0.64, 1.12, 1.36, 1.56, 1.76, 2, 2.84, 3.04, 4.32, 4.56, 4.96, 5.093, 5.2, 6.16, 6.4, 6.56, 6.72, 6.88, 7.2, 7.36, 7.68, 8.4, 8.72, 9.2, 9.4, 9.84, 10, 10.16, 10.4, 11.36, 11.48, 11.6, 12, 12.4],
	"adam_reverse": [0, 0.24, 0.48, 0.68, 0.8, 1.68, 1.96, 2.16, 2.24, 2.48, 2.64, 3.6, 3.76, 4.08, 4.24, 4.4, 4.56, 4.8, 4.92, 5, 5.12, 6.16, 6.72, 7.04, 7.36, 7.68, 7.96, 8.72, 9, 9.2, 9.92, 10.08, 10.32, 10.64, 10.88, 11.04, 11.52, 12.24, 12.72, 13, 13.2, 13.36, 13.8, 13.92, 15, 15.2, 15.52],
	"adam_initial": [0, 0.32, 0.56, 0.96, 1.12, 1.6, 1.76, 1.84],
	"adam_owners": [0, 0.28, 0.4, 0.8, 1.28, 1.48, 1.84],
	"adam_rule": [0.0, 0.16, 0.28, 0.9, 1.16, 1.26, 1.44, 2.36, 2.42, 2.74, 3.24, 3.32, 3.5],
	"adam_tooth": [0.0, 0.14, 0.32, 0.52, 0.84, 1.06, 1.3, 1.56, 1.78],
	"adam_desk": [0.0, 0.14, 0.32, 0.52],
	"adam_rain": [0.0, 0.2, 0.48, 0.7, 1.72, 1.78, 1.88, 2.14],
	"adam_coat": [0.0, 0.22, 0.42, 0.6, 0.76, 0.96, 1.06, 1.24, 1.36],
	"adam_silence": [0.0, 0.14, 0.42],
	"adam_badges": [0.0, 0.12, 0.28, 0.52, 0.74, 1.02, 1.2],
	"adam_shop": [0.0, 0.14, 0.36, 0.54, 0.74, 0.96, 1.08, 1.16],
	"adam_sleeve": [0.0, 0.22, 0.4, 0.88],
	"adam_window": [0.0, 0.12, 0.3, 0.72, 0.94, 1.08, 1.3],
	"adam_uniforms": [0.0, 0.14, 0.24, 0.44, 0.6, 0.78, 0.98, 1.28],
	"adam_brass": [0.0, 0.12, 0.42, 1.52, 1.9, 1.96, 2.04, 2.32],
	"adam_air": [0.05, 0.14, 0.36, 0.46, 1.25, 1.55],
	"adam_tooth_back": [0.0, 0.1, 0.24, 0.34, 0.54, 0.84],
	"adam_stop": [0.0, 0.58],
	"adam_school": [0.0, 0.14, 0.32, 0.58, 0.72, 0.92],
	"valf_initial": [0.0, 0.26, 0.46, 0.74, 1.18, 1.6],
	"valf_test": [0.0, 0.36, 0.68, 0.82, 1.0, 1.12, 1.34, 1.6, 1.72],
	"valf_bow": [0.0, 0.24, 0.86, 1.1, 1.24, 1.54, 1.72],
	"valf_pin": [0.0, 0.34, 0.46, 1.12, 1.38, 1.54],
	"valf_now": [0.0],
	"valf_detention": [0.0, 0.28, 0.48, 1.22, 1.52, 1.74, 2.06, 2.46],
	"valf_warning": [0.0, 0.26, 0.48, 0.68, 0.78, 1.0, 1.28, 1.8, 2.02, 2.2, 2.4, 2.58, 2.86, 3.14, 3.26],
	"valf_duck": [0.0, 0.38],
	"valf_finals": [0.0, 0.74, 0.94, 1.06],
	"valf_arms": [0.0, 0.26, 0.8, 0.94],
	"sully_present": [0.0, 0.3, 1.22, 1.48, 1.82, 2.06],
}

var word_age := 0.
var playhead := 0.

func word_at(line:String) -> String:
	if current!=line or playhead>=duration: return ""
	var starts:Array = STARTS[TAKES[line]]
	var index := starts.bsearch(playhead,false)-1
	if index<0: return ""
	word_age = playhead-float(starts[index])
	return line.get_slice(" ",index).to_upper()

var clips:Dictionary[String,AudioStreamWAV] = {}
var heard:Dictionary[String,bool] = {}
var current := ""
var elapsed := 0.
var duration := 0.
var samples := PackedByteArray()
var overlap := 0

func _ready() -> void:
	volume_db = -3.
	for words:String in TAKES:
		var path := "res://stories/lost_property/audio/%s.wav"%TAKES[words]
		var clip:AudioStreamWAV = load(path) if ResourceLoader.exists(path,"AudioStreamWAV") and (OS.has_feature("template") or FileAccess.file_exists(path+".import")) else AudioStreamWAV.load_from_file(path)
		if clip: clips[words] = clip

func speak(words:String,dt:float,silent:bool) -> float:
	elapsed += dt
	if words in clips and words not in heard:
		if elapsed < duration-.04:
			print("Overlap ",current," ",duration-elapsed," ",words)
			overlap += 1
		stop()
		heard[words] = true
		current = words
		var clip := clips[words]
		stream = clip
		duration = clip.get_length()
		samples = clip.data
		elapsed = 0.
		if not silent and AudioServer.get_driver_name()!="Dummy": play()
	if silent and playing: stop()

	# Sample only this actor's PCM. Music, footsteps and whistle cannot open a mouth.
	var t := elapsed
	if playing: t = maxf(0,get_playback_position()+AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency())
	playhead = t
	if t>=duration: return 0.
	var start := int(t*44100)*2
	var energy := 0.
	var count := 0
	for i in range(start,mini(start+3000,samples.size()-1),16):
		var amplitude := samples.decode_s16(i)/32768.
		energy += amplitude*amplitude
		count += 1
	return clampf(sqrt(energy/maxi(1,count))*6.5,0.,1.)
