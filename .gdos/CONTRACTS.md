# Content contracts v1

[schema.json](schema.json) is the executable field specification used by workspace.check. Each content/*.json is a nonempty array. See world.json, motion.json and assets.json for working records. Supply exactly the common fields plus the fields for the chosen kind. Task and handoff objects each occupy one file named after their ID.

* IDs start with a lowercase letter and contain lowercase letters, digits, dots, underscores or hyphens. Use kind.slug for authored content. Never reuse retired IDs. deps is a list of prerequisite IDs. Typed references also become edges in the resolved graph returned by show. Keep the graph acyclic. Stable authored IDs survive display name changes.
* text is nonblank. string permits empty evidence on pending work. ids are unique arrays, paths are project-relative scopes with forward slashes. ref selects one typed record, refs a nonempty list. positive is an integer greater than zero. times is a nonempty sorted array of nonnegative seconds. Duplicate keys, duplicate records, unknown fields and dangling edges fail.
* missing identifies a known absent deliverable, unverified an observed implementation, partial an integrated item awaiting further work. complete requires evidence with test, result, reviewer and scope. Keep raw inventory observations unverified. Certify the associated authored record after review. Reopen affected approvals after dependency changes.
* story binds one menu package to the host scene, entry script, rule, endings count, cast, locations, music and tests. Include source documents, animation and authored dialogue IDs in deps. Existing cue groups are attached by the legacy adapter. Add new packages under stories/<slug>/ without relocating older work. Keep the semantic package in content/<slug>.json.
* character binds one canonical name to a role, voice and dependencies on actor scripts or models. Preserve episode-specific relationships. Unknown voices remain explicitly unresolved. Keep Adam for Leo. location names one staging script and its playable purpose. animation binds a real script method. Add rig, source and export dependencies when applicable.
* asset binds one file ID to a reusable semantic identity, purpose, origin and source dependencies. Record approval and license provenance in evidence. No expiring links. requirement gives a project-relative target and reason. When supplying the Jars manifest, update its requirement status before sync.
* An authored spoken line looks like the following shape. Replace placeholders with actual content and file IDs. The record needs real audio. Track planned recordings as requirements until available.

```json
{"id":"line.episode.beat.take","kind":"line","name":"Beat","status":"unverified","deps":[],"evidence":"","speaker":"character.leo","text":"<approved transcript>","audio":"file.stories.episode.audio.take.wav","starts":[0.0]}
```

Match word offsets to the recording, verify the last onset precedes its end, check pronunciation, clipping, silence, mix and visible mouth/caption sync. Use project WAV conventions and retain original masters. Jars consumes a dictionary keyed by the exact full speaker-prefixed subtitle with values containing path (res:// WAV) and starts. Curfew and Lost use script constants. Never feed offline records to gameplay directly.

## Discovery contract

inventory.json is a reproducible array of source observations. File IDs normalize path punctuation to dots. Collisions fail. Text fingerprints normalize CRLF. Physical file IDs change on rename. Preserve the authored asset ID. Dialogue cue IDs use take keys, shot positions or a digest of exact Jars subtitle text. These identify legacy source versions. Use authored line IDs for durable editorial links. Caption rows preserve non-voice shot text. The same take can have multiple uses.

Discovery covers project scripts, scenes, shaders, documents, media and common art formats listed in discovery.KINDS. Skip local caches, logs, imports, UIDs, secrets and GDOS itself. It inspects GLB JSON, WAV frames, literal resource paths, script functions and selected dynamic banks. No general GDScript interpreter, Blender evaluation or audio recognition is implied. Add adapters for new dynamic loading, formats, external dependencies and changed constant layouts. Inspect scene UIDs, compressed resources, embedded data and export behavior in Godot. Unused and design-only records require human triage.

## Integration contract

Keep gameplay operational without Python, network or .gdos. Use the current host menu, launch and cleanup hooks. Preserve section keys and ending IDs. Instantiate the episode with explicit host, player, camera and audio ownership. Connect completion once, release input and camera on exit, free episode nodes and stop or return borrowed audio. Verify no duplicate listeners, saved endings or playback on re-entry. Keep changes typed and use res:// paths with exact casing. The supplied music is the default. Do not synthesize replacements.
