# In This Town workspace

Read [AGENTS.md](../AGENTS.md), [current knowledge](MEMORY.md), [BRIEF](../BRIEF.md), [production gates](WORKFLOWS.md) and [session history](handoffs/). [Plan](PLAN.md) records the baseline. [Decisions](DECISIONS.md) explains the boundaries. Python 3.10+ and the standard library suffice. Run commands from the project root. On hosts configured for RTK, prefix each command with `rtk proxy`.

```sh
python -B .gdos/gdos.py status
python -B .gdos/gdos.py tasks
python -B .gdos/gdos.py show story.watch
python -B .gdos/gdos.py show watch
python -B .gdos/gdos.py validate
python -B .gdos/gdos.py validate --godot
python -B .gdos/test_workspace.py
```

Set GODOT or pass the 4.8 stable console executable after --godot. On the audited Windows host it is C:/Games/godot/Godot_v4.8-stable_win64_console.exe. Fresh checkouts need a Godot import before testing. Review import side effects in an isolated checkout with Blender configured. Keep .godot local. The two desktop mix tests require real audio. Use --strict to make known gaps fatal. A green default check verifies structural integrity only. Exceptions exit nonzero.

## One unit of work

Use a unique lowercase agent ID. Example syntax below illustrates a sequence. Substitute real notes, file paths, evidence and IDs. Never execute illustrative completion text as proof.

```sh
python -B .gdos/gdos.py claim art artist07
python -B .gdos/gdos.py progress art artist07 "Reviewed source pivots, export comparison pending"
python -B .gdos/gdos.py sync
python -B .gdos/gdos.py register art artist07 asset.harbor.example shared/assets/example.glb "Reviewed prop" "Owner-provided source" --dep asset.source.harbor
python -B .gdos/gdos.py handoff art artist07 "Summarize actual checks and blockers" --next "Identify the exact next check"
```

Claim a paused task to resume. After meeting acceptance criteria, use `complete TASK OWNER "proof and residual risks" --output ID --next "review and integration step"` instead of handoff. Repeat --output for existing IDs. New registrations attach automatically. Progress accepts --output too. For research, register evidence by referencing the reviewed record and include observations in the note. A task can finish without certifying the entire story. Keep open risks in the handoff. Store long-term facts in MEMORY.md and decisions in DECISIONS.md.

Review source changes before sync. It rewrites inventory.json, never game files. It refuses lost paths. For an approved rename, review all consumers, migrate the old inventory path and references together, retain the semantic ID and reconcile with sync. Update curated records in content/ alongside new files. A new story needs a package and adapter review. See [contracts](CONTRACTS.md). Add tasks as separate JSON files modeled on tasks/lab.json, with empty owner, progress and outputs, real acceptance criteria and narrow path scopes. Validate before claiming. Changes outside scope need a separate reservation.

## Parallel work

At audit time this folder lacked Git metadata. No repository was initialized. Local writers share ignored .gdos/local reservations. Use a single checkout until a reviewed Git baseline exists. Never publish the supplied audio or assets without rights and approval.

In a Git checkout, first integrate the task definitions into the shared base. From a clean base use e.g. `git worktree add -b work/watch ../town-watch HEAD`. Enter the new tree before claiming. Use one branch per agent. Keep the branch and path fixed until handoff. Claims reserve task ID and path ancestors/descendants in Git's common directory. Concurrent writes fail closed, retry after the writer finishes. These are cooperative local locks. Other clones require a single coordinator to serialize claims through a shared branch. Never commit local lock files.

Commit reviewed task, content and handoff files with the changes when authorized. Transfer a paused task only after integrating its handoff commit into the receiving checkout. Reservations end on pause or completion. Refresh stale branches before claiming, including after another branch finishes. Reconcile semantic records by ID. Regenerate the combined inventory from the reviewed integrated sources, then validate again. Do not replace unrelated work with a branch's snapshot.

If interrupted, resume in the same branch, path and owner. If a writer.lock or reservation remains after a crash, verify the process and other worktrees are idle, compare the task, private lease and handoff timestamps, and obtain approval before repairing stale records. The lock covers each CLI mutation. Atomic replacement applies per file. Never infer abandonment from age.

## Interfaces

[workspace.py](workspace.py) exposes audit, assignments, change and godot. [discovery.py](discovery.py) contains read-only source adapters. [gdos.py](gdos.py) is a JSON CLI. A future MCP transport should authenticate ownership, scope paths, allowlist the engine binary and expose these functions without arbitrary shell access. No server runs now.
