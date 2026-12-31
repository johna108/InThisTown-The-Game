# Architectural decisions

## 001 · Offline overlay

The runtime builds much of its world in scripts. Requiring a migration to new resources would alter production code. Keep source files in place and discover them read-only. GDOS stays ignored by Godot. No external service, background process or vendor account is required.

## 002 · Separate observation from approval

Inventory is generated from disk. Human-maintained content, decisions, tasks and history live separately. Typed ID references resolve in memory. Refresh cannot certify quality or erase curated approvals. Recheck evidence against changed inputs. An approved migration must account for removed paths.

## 003 · Coordination boundary

Small task and handoff files minimize conflicts. Local Git worktrees share private reservations and a writer mutex. Independent clones need serialized integration. No repository initialization, automatic staging, pushing or credential storage. A cooperating agent can resume from repository records after a clean handoff.

## 004 · Verification levels

Structural validation catches malformed records, reference drift and several legacy bank errors. Strict mode also fails on known production gaps. Godot checks exercise runtime integration separately. Desktop audio, rendered route review and human approval remain distinct gates. The project owner controls destructive changes, major architecture and paid generation.
