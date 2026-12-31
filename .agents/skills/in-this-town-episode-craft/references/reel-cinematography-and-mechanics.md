# Reel Cinematography & Bespoke Mechanics

Reference cookbook for turning Short-form visual storytelling into rich, non-repetitive Godot 4.8 gameplay.

## 1. Reel Shot Cookbook (Godot `Camera3D` Grammar)

| Shot Type | FOV & Placement | Motion / Cut Trigger | Narrative Job |
|---|---|---|---|
| **Macro Object Insert** | `FOV 22–28`, 0.4–0.9m from prop/hands | Crisp cut on tactile click, snap, or frost puff | Plant clues (lid click, collar frost, twitching ribbon) without explaining them |
| **Monumental Low-Angle** | `FOV 44–52`, knee/ground height looking steeply up | Slow upward tilt or subtle push-in | Establish impossible scale (Doorman, cloud strings, towering truck/vat) |
| **Overhead Choreography** | `FOV 36–42`, 6–12m above street/square | Slow lateral drift | Make crowds funny (market tangles) or eerie (pajama procession) |
| **Two-Plane Deep Frame** | `FOV 28–34`, foreground character + background window/door | Rack or hold until background moves | Let the viewer spot danger behind a smiling NPC before the hero does |
| **Dread Push-In** | `FOV` narrows `38 -> 26` while `origin` lerps closer | Cut the instant eyes snap wide or sound stops | Compress tension right before a reveal or failed fix |
| **Seamless Gameplay Handoff** | Cutscene camera lerps over `0.4–0.7s` directly to player follow rig | Release input lock as camera settles | Eliminate jarring black cuts between Short narration and live control |

### Anti-Static Rule
No cutscene shot may sit completely motionless for more than `1.8s` unless holding intentionally for a player decision. Every shot has either **camera drift**, **foreground/background motion**, or a **micro-cut** on a beat.

---

## 2. Bespoke Mechanic Palette (Pick & Evolve Per Episode)

Do **not** lock every episode to basic third-person walking + single `E` prompts. Mix and evolve mechanics that embody the story's physical object:

| Story Rule Archetype | Act I (Playful) | Act II (Investigative / Flawed) | Act III (Set-Piece Tension) | Act IV (Climax) |
|---|---|---|---|---|
| **Containers / Secrets** *(e.g. Jars, Envelopes)* | Breathe/seal + swap labels to spark funny neighbor reactions | Uncap decoy jars to distract patrol sightlines & eavesdrop | Moving-vehicle stealth + balancing rattling crates around turns | Pressure-valve tug: hold against surges, release before shatter |
| **Tethers / Strings / Kites** | Braid/tangle friends in overhead crowd play; wind/slack test | Pull tension test on friend's taut line; trace physical scrape marks | Vertical climb timing: pull between wind gusts / spotlight sweeps | Catch falling weight + snip unexpected back-tether |
| **Thresholds / Mirrors / Doors** | Peek/knock habits; compare safe vs. forbidden reflections | Spot micro-differences in two-plane rooms (delay, wrong hand) | Chase/labyrinth navigation where looking back changes geometry | Step through the unpopular door & bear the watcher's view |
| **Noise / Voice / Breath** | Playful echo pranks; rhythm mimicry at Night Mart | Hold breath / mute footsteps when patrol sweeps | Precision rhythm/timing call-and-response under rising clock | Flood or shatter the collector's quiet with shared human noise |

### Keeping 6–10 Minutes Engaging
- **Micro-Choices with Visible Ripple:** Even Act I pranks or conversations should visibly alter NPC behavior in Act II/IV (e.g., an annoyed neighbor leaves their porch unlocked, or a befriended kid saves you later).
- **Playable Epilogue:** Never jump straight from climax to a static title card. Give the player 20–30 seconds to walk (or drive) through the altered town so they *feel* what they broke or saved.
