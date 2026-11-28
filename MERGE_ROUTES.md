# Merge Routes — implementation continuation

Replaces the classic 2048 entry point with an independent deterministic route-puzzle game.

## Implemented
- Navy/teal forest-and-mountain header, 5×6 board, ice tiles, stone walls, glowing selection/exit, gate, route arrows, objective panel and Undo / Restart / Hint controls based on the selected first concept.
- Tap a tile then any straight reachable destination; matching tiles merge. No random spawning. A gate opens when a 32 exists; only 32 may enter the exit.
- 12 authored starter puzzles, finite move budgets, sequential unlocks and level picker.
- Local Hive persistence of unlocked levels, current board and moves; undo history is session-only.
- Breadth-first shortest-solution hints. Pure engine separate from UI.
- Display names updated on iOS, Android and web; bundle identifier retained. Candidate version 1.1.0+3.

## Validation
- All 12 levels verified solvable inside their budgets by replaying solver output in a test.
- Movement rules and budget tests; phone-sized widget merge/undo check.
- Exact check results recorded below after completion.

## Scope and release boundary
This is a playable implementation of the first concept, not a pixel-identical rendering of generated artwork. Forest and stone artwork are original vector-style CustomPainters; levels are authored for legal play, not copied from the illustrative board. It is a 12-level starter campaign, not the previously suggested 40–60-level production release.

No Apple upload or resubmission performed. Native iPhone/device QA, new release icon/launch artwork, real-device screenshots, live App Store listing changes and reviewer notes remain release work. Existing store-site and old APP_STORE_RELEASE.md describe the previous rejected release, not this new candidate. Legacy classic source remains for provenance, but the runtime entry point no longer imports its mechanics or UI. Preserve LICENSE attribution.

## Completed check record (2026-11-28)
- `flutter analyze --no-pub`: no issues.
- Engine/content tests: all 12 puzzles solvable; wall/gate/diagonal/merge/budget rules passed.
- Existing five legacy regression tests passed. Revised widget test passed after final text-height adjustments (390×844, merge then undo, no Flutter exceptions).
- Release web build passed (JS, `--no-wasm-dry-run`).
- Chromium 390×844 render inspected: board, objective and bottom controls visible; no page errors. Artwork is deliberately code-drawn and is NOT pixel-identical to the concept. Phone preview delivered to Alex; transient screenshot/build/test outputs removed after inspection, per workspace lifecycle.
- Native iOS build/device QA not run. Not submitted to Apple.
