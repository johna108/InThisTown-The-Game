# In This Town agent instructions

This file is canonical for all agents. Start with [.gdos/README.md](.gdos/README.md), [.gdos/MEMORY.md](.gdos/MEMORY.md), the latest relevant handoff and BRIEF.md. Run `python -B .gdos/gdos.py status` and `python -B .gdos/gdos.py tasks`. Use RTK as a command prefix where configured. No personal configuration is required for GDOS.

Claim an available task before editing. Respect its scope, prerequisites and neighboring reservations. Follow .gdos/WORKFLOWS.md. Check IDs, scripts, drafts and existing assets before creating anything. Keep runtime and proposals distinct. Stop for approval on destructive changes, major architectural modifications, paid generation or external publication. Never put secrets, credentials or signed links in commands, output, records or version control. Preserve human changes and editable art.

Register new files and dependencies, validate, then leave progress and an explicit handoff or completion record with evidence. Run the project test below after changes. Follow the full playback and rendered route checks whenever delivering game changes. Infrastructure checks alone cannot approve a story.

## Engine and audio

Use Godot 4.8 stable and typed GDScript. Keep movement tuning exported on Player. Run Godot --headless --fixed-fps 60 --script test_lab.gd after changes. Check the route in BRIEF.md before expanding scope.

Use ElevenLabs for newly generated spoken dialogue. Use Adam for main-character narration. Non-dialogue sound effects may be synthesized locally.

## Standing rules for every game and playable episode

- Use Thursday Jars as the quality benchmark when revisiting older episodes. Let players discover a personal habit through play, test it under pressure and see how it changes the ending.

- Use "Numbers" by Temporex as the default soundtrack. Start playback from the supplied project file `res://audio/inthistown_numbers.mp3` when the episode begins. Respect mute and volume settings, keep dialogue audible, and stop the track on exit so replays never stack music. If the file is missing, ask the user for their copy.
- Hook players early with an action that reveals the story's central rule. Let players experiment safely, then change the stakes. Each major interaction should reveal a clue, change a relationship, or affect what happens next. Make the climax depend on something the player learned by playing.
- Keep gameplay text to closed captions for audible dialogue and sounds, plus short action prompts for nearby, available targets. Clear prompts immediately on leaving range or completing the action. Keep act names, control lists, directions, status readouts and explanatory text off the gameplay screen.
- Teach mechanics at first use with a brief visual demonstration or animated key icons. Distinguish taps, holds, releases and combinations. Use motion, shapes and color for timing windows and success or failure. Let the world show consequences. Check rendered gameplay for clutter.
- Whenever the user raises a complaint, record the resulting preference in these standing rules and apply it to the current work.
- Require ElevenLabs only for spoken dialogue; local procedural synthesis is permitted for non-dialogue sound effects.
- Give each speaking character a consistent individual voice, with Adam for Leo. Sync scene cuts and short pop-up captions to recorded speech. Use rounded prompts and feedback. Prefer one intuitive input at a time. Avoid requiring simultaneous movement and interaction holds for timing challenges.
- Audit the entire route, including optional actions, failures, dialogue and alternate endings, without waiting for individual complaints. Track promises, debts and discoveries across branches. Give the cast distinct silhouettes, faces, clothes and occupations. Stage actions in appropriate playable spaces with meaningful transitions. Keep people off the road unless the scene gives them a reason to be there.
- Before presenting a meaningful choice, show the specific event that provoked it, the character’s personal stake and why each option is tempting. Show the consequence of the selected option before teaching the next mechanic. A general explanation of the town rule alone does not establish motivation.
- Give every major story beat and unfamiliar mechanic a clear directed scene. Establish who wants what, demonstrate the action and its effect before asking the player to perform it, then show the characters reacting to the outcome. Use expressive faces, gestures, movement, sound and purposeful camera cuts. Keep explanations in the scene and leave gameplay clear. Verify that the story makes sense without reading the design notes.
- Design interaction prompts around the target. Use consistent key glyphs and short verbs, with distinct bindings for simultaneous choices. Keep faces and hands visible. Show hold progress around the active glyph only while pressed. Avoid inline control strings, slash-separated choices and idle progress bars. Verify idle, active and cancelled states in rendered gameplay.
- Give each story the world, locations, mechanics and controls its premise needs. Reuse shared systems where they fit. Existing episodes do not dictate the structure of a new one.
- Default to the current In This Town look. Each story may use its own original character models and visual style within the game's stylized, blocky or Roblox-like aesthetic. Realistic and photorealistic art styles are prohibited.
- Before delivery, check soundtrack playback, mute, restart and exit. Play through first-use tutorials, entering and leaving interaction range, and any timed successes and misses. Verify that player actions visibly affect the story. Ask the user when a required asset or creative decision is missing.

- Open town stories with a voiced “In this town…” hook. Build suspense through playable discoveries before the payoff. Keep doubles visibly distinct, show the protagonist noticing, and establish which entrance each person uses. Check map edges from playable angles and test NPC paths against solid scenery.

- Start on the protagonist before cutting to what they describe. Show each ending in a directed scene before the replay card. Keep speaker names, captions and replies in separate areas. Carry knowledge and solved mechanics forward. Check that doors pivot opposite the handle and their collision follows the panel.
