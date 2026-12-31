# In This Town
Short standalone stories share a third-person character and a stylized suburban setting. GameplayLab tests the controls first.

## Roadmap
1. Playtest stairs, jumps and camera alley. Tune Player.tscn.
2. Add interaction feedback and one dressed suburban street.
3. Prototype The Curfew with a timed choice and two endings.
4. Validate a second episode before expanding the hub.

## Current build
The Curfew is a single street prototype. Enter starts a 90-second run. E interacts and R restarts. L opens GameplayLab from the title or endings. Run test_curfew.gd with --headless --fixed-fps 60 --script to check four routes.

## Phase 03B
Curfew now extends harbor.gd. Forward+ environment with batched architecture, procedural sky and wet road. Run --fixed-fps 60 --script review.gd in graphical mode to capture day, night and barrier frames under .godot. Home remains at the end of the route.

## Phase 03C
Model uses hero.gd with velocity-driven procedural joint animation. Keep collision and Pivot independent. Run test_hero.gd, test_lab.gd and test_curfew.gd headlessly at fixed 60 fps. hero_review.gd renders three poses in .godot/hero.png.

## Harbor polish and shopkeeper
Curfew extends harbor_detail.gd. Number 12 is on the left beside the water. Its blue gate and front door both count as home. Mr. Vale at Night Mart offers optional route or relay clues. E to speak and leave, 1 or 2 for questions. Dialogue pauses the clock and player movement. Run test_keeper.gd alongside test_curfew.gd, test_hero.gd and test_lab.gd.

## Blender harbor kit and dusk behavior
The editable library lives in source_art/Harbor.blend. build.py regenerates the source and harbor_kit GLBs from scratch, overwriting manual edits. Preserve hand-edited versions separately. Model origins are local pivots. sound.py uses NumPy and SciPy to regenerate non-musical effects. Import the project after regenerating assets. M toggles audio. Run test_harbor.gd headlessly and test_mix.gd on an audio-capable desktop.

## Old Town architecture
source_art/OldTown.blend contains three house designs, the store, doors and two interiors. houses.py uses build.py helpers and replaces the blend and nine GLBs when run. Back up manual edits first. The two buildings nearest the start have accessible ground floors. Proximity doors and two timed resident routes run on episode time. Use test_rooms.gd to check access and restart.

## Two knocks, then one
Enter starts the full episode. Story Director owns the cinematic camera and subtitles. E advances, Space skips and 1 or 2 selects a reply. At the gate, E plays the tape if found. F knocks instead. In the tape ending, tap E three times to flash the kitchen window. The scene waits for input and accepts any tempo. Space skips to the result. The street clock compresses 8:53 to 9 PM into 90 seconds of play. In gameplay R restarts without the opening. The clock pauses for dialogue and scenes. Use test_story.gd for the cinematic flow. Direct begin() is the free-play test entry. Sound voices use mom0-7 for the call, vale0-2 for the red door witness and vale3-7 for Mr. Vale.
