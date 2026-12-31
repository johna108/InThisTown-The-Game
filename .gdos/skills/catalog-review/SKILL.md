---
name: catalog-review
description: Reconcile a changed checkout with its GDOS inventory without regenerating game assets.
---

1. Read AGENTS.md and the current claim. Compare the source diff and inventory paths. Inspect the existing canonical ID before accepting a new name. On a non-Git checkout compare SHA-256 observations against the original snapshot.
2. Inspect references in both directions. Check literal paths, dynamic keys, actor bank, word timing, generated geometry and source tools. Stop on unavailable rights or conflicting lore.
3. Update the relevant authored record or add an adapter. Run sync only after reviewing changes. Use register for a newly observed asset, then link its ID in consuming records. Keep unreviewed work unverified.
4. Run validate, review strict gaps, run affected engine tests and compare the inventory diff. Record changed IDs, evidence, blockers and next operation. Never regenerate missing media as a side effect of discovery.
