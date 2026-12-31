# Current knowledge

Read this with [world records](content/world.json) and [the latest handoffs](handoffs/). Source of truth for implementation is the running project. User-approved direction lives in AGENTS.md. Never resolve inconsistent drafts by silently rewriting either side.

## Entry and ownership

Godot 4.8 stable, typed GDScript, Forward+, 1280 × 720 logical viewport. project.godot boots stories/curfew/Curfew.tscn. The root curfew.gd extends harbor_detail.gd and orchestrates home, options, story selection, launch, audio toggling, restart, exits and ending counts. shared/scripts/town_menu.gd draws the menu. Archive data lives in user://stories.cfg. Headless runs skip disk persistence. Check a disposable profile before certifying saves.

scenes/Player.tscn separates Collider, Model, Pivot/Arm/Camera. shared/scripts/player.gd owns exported tuning. hero.gd creates procedural anatomy and drives joints. GameplayLab.tscn and shared/scripts/lab.gd isolate movement, spring arm and door behavior. The root test_lab.gd forwards to tests/test_lab.gd. A human still needs to repeat the street-to-blue-door route. Keep BRIEF.md open until then.

## Story map

| Package and archive | Runtime and stakes | Evidence still needed |
|---|---|---|
| story.curfew · curfew · 4 | Ninety seconds of street time. Two arrivals compete at Number 12. Practice the family signal before the run. Vale widens the relay window with the copy clue. Shaw offers shelter. Tune two frequencies, then take the tape or listen live. At the gate two mistimed signals admit the copy unless listening live revealed how to disconnect it. story_director.gd owns shots and captions. | Review first-time player comprehension and the full mix in context. |
| story.watch · watch · 2 | Same director. The watch log precedes the phone call. A distress call challenges the rule to keep the beam on the water. Branches hold and turn. | Check both routes in the menu and archive with audio. Avoid inferring the watcher's identity from Adam. |
| story.lost · lost · 2 | lost_property.gd extends lost_stage.gd. Whistling recalls belongings, then the school recalls badges. Kit, the raincoat, shutter, copies and final whistle matter. lost_prompt.gd is also used by Curfew. | Review both outcomes, character voices, timed errors and restart. .agents/skills/town-stories/references/returns.md is an earlier exercise. |
| story.jars · jars · 3 | jars.gd extends cinema.gd, locations.gd and stage.gd in sequence. Trust, the marble, labels, ledger, truck and horn shape the endings. The driver speaks in code despite the silent Quiet Man in the draft. | Review the final mix in context. Compare runtime against stories/Raw Stories/01_thursday_jars.md, including Dad and pantry references. |

Menu order differs from the raw episode number. Shared names and actor banks do not settle continuity across standalone stories. docs/GAME_DESIGN.md preserves earlier phases, old paths and controls. Follow current launch(), _input(), scene_done() and tests/ for behavior. The two Play cmd files are Windows launchers. .agents/skills contains existing story craft and reference material. Reference shorts are examples, outside game canon.

## Art, animation and audio

shared/assets holds Harbor.blend, OldTown.blend, 16 harbor_kit and nine architecture GLBs. Inspection found meshes and materials, zero embedded GLB image or animation entries, and no standalone texture or concept art files in the indexed source tree. Procedural set dressing, characters, mouth shapes and motion are in the script function lists. Four shaders cover sky, pavement, siding and weave. See content/motion.json and content/world.json. Blender interiors, origins, rig parity and rendered appearance await review.

tools/build.py resets Blender, writes under tools and exports to a sibling harbor_kit. tools/houses.py executes a portion of build.py and exports to architecture. These destinations differ from the live shared/assets paths. tools/sound.py uses NumPy/SciPy and targets coastal_audio. Do not run generators in the live tree. tools/review.gd and hero_review.gd write graphical review frames to .godot. logs/ and .godot/ are local artifacts.

The supplied audio/inthistown_numbers.mp3 exists. The director owns Curfew and Watch playback, Jars borrows its score and Lost manages its own. Curfew resolves narrator keys to Adam files via story_words.gd. Adam.txt provides transcript evidence including adam1 without a timing key and adam2 restored to the opening with its transcript. The old narrator0–9 files, vale5 and Lost preview have no confirmed active binding in this scan. Curfew now uses stories/curfew/audio/dialogue.json for 37 ElevenLabs recordings including five ending variants. Adam voices Leo, Sarah voices Mom, Bill voices Vale and Lily voices Mrs. Shaw. The Night Mart route uses shoproute. The witness uses vale1 in the new bank. Preserve legacy WAVs and timings for Night Watch. Include the JSON in exports. The opening teaches the signal before the copy explanation. Flashes use word offsets from the lesson take. Lost maps TAKES and STARTS with adam, valf and sully stems. Existing scripts also synthesize whistle and tone effects.

Thursday Jars retains its seven Adam narration WAVs. stories/thursday_jars/audio/dialogue.json maps 87 exact speaker-prefixed keys to 44.1 kHz mono WAVs and 724 word starts. The user authorized ElevenLabs dialogue production. Leo uses Adam, Milo uses Will, Mom uses Sarah, Vale uses Bill, Finch uses Alice, Pike uses Roger and the Driver uses Callum. Preserve Vale's one-syllable pronunciation and read Pike's WHO as a word. See content/jars_voice.json for take provenance. The runtime looks up exact strings, including punctuation. Revalidate timing on edits. Ensure dialogue.json is included as a non-resource file when configuring an export.

## What to do next

Use tasks for live ownership. Start with lab when a human tester is available, watch or lost for branch QA, or art for source provenance. mix waits for recordings, watch and lost. Keep creative decisions and paid operations with the owner.
