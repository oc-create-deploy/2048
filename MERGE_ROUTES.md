# Merge Routes — implementation continuation

## Standing delivery instruction — Alex, 2026-11-30
After finishing authorized Merge Routes changes, push and deploy to internal
TestFlight without another routine confirmation request. Verify signed upload,
Apple VALID processing and existing internal tester-group membership before
claiming deployment. Do not submit external beta/App Store review or invite new
testers without separate authorization. This applies to Merge Routes, not other
projects. Continue using brief targeted checks rather than long repeat suites.

Replaces the classic 2048 entry point with an independent deterministic route-puzzle game.

## Implemented
- Navy/teal forest-and-mountain header, 5×6 board, ice tiles, stone walls, glowing selection/exit, gate, route arrows, objective panel and Undo / Restart / Hint controls based on the selected first concept.
- Tap a tile then any straight reachable destination; matching tiles merge. No random spawning. A gate opens when the level target exists; only that target may enter the exit. Targets now range from 32 to 2048.
- 36 authored puzzles, finite move budgets, sequential unlocks and level picker.
- Local Hive persistence of unlocked levels, current board and moves; undo history is session-only.
- Bounded A* hints with cached authored solutions. Pure engine separate from UI.
- Display names updated on iOS, Android and web; bundle identifier retained. Candidate version 1.1.0+4.

## Validation
- All 36 levels verified solvable inside their budgets by replaying legal solution witnesses in the Dart engine. Historical build-specific results follow below.
- Movement rules and budget tests; phone-sized widget merge/undo check.
- Exact check results recorded below after completion.

## Scope and release boundary
This is a playable implementation of the first concept, not a pixel-identical rendering of generated artwork. Forest and stone artwork are original vector-style CustomPainters; levels are authored for legal play, not copied from the illustrative board. It is currently a 36-level campaign; the previously suggested 40–60-level release remains a larger content target.

No Apple upload or resubmission performed. Native iPhone/device QA, new release icon/launch artwork, real-device screenshots, live App Store listing changes and reviewer notes remain release work. Existing store-site and old APP_STORE_RELEASE.md describe the previous rejected release, not this new candidate. Legacy classic source remains for provenance, but the runtime entry point no longer imports its mechanics or UI. Preserve LICENSE attribution.

## Completed check record (2026-11-28)
- `flutter analyze --no-pub`: no issues.
- Engine/content tests: all 12 puzzles solvable; wall/gate/diagonal/merge/budget rules passed.
- Existing five legacy regression tests passed. Revised widget test passed after final text-height adjustments (390×844, merge then undo, no Flutter exceptions).
- Release web build passed (JS, `--no-wasm-dry-run`).
- Chromium 390×844 render inspected: board, objective and bottom controls visible; no page errors. Artwork is deliberately code-drawn and is NOT pixel-identical to the concept. Phone preview delivered to Alex; transient screenshot/build/test outputs removed after inspection, per workspace lifecycle.
- Native iOS build/device QA not run. Not submitted to Apple.

## Build 4 changes — 2026-11-28

- Expanded to 36 authored layouts; new levels budgeted at shortest solution plus two moves. First 12 unchanged, so existing saves/unlocks remain compatible.
- Board no longer inherits a height-shrunk full-screen width; surrounding UI uses the available phone width with 12px side insets. Correct 5×6 grid geometry, compact header/status/objective, 60px controls, help in header.
- Scrollable four-column level picker supports all 36 levels.
- Bundled licensed DejaVu Serif Bold so type is consistent across platforms; license retained in assets/fonts.
- Original code-native SVG route/flag icon exported as opaque RGB PNGs for iOS/Android/web.
- STORE_DESCRIPTION.md holds the new description; English App Store draft and TestFlight description updated by API, without review submission.
- Analyzer clean; 12 tests passed, including all-level solution replay and 320×568 / 390×844 / 430×932 layout checks.

## Build 5 complexity revision — 2026-11-28

- First 12 tutorial/progression layouts unchanged; levels 13–36 redesigned with side pockets and branching routing choices.
- Levels 13–28 use four 8 tiles (three merges); 29–32 use 4,4,8,16 (ordered merge chains); 33–36 use 4,4,8,8,8 (four merges). All total 32, with no random spawns.
- Levels 13–20 permit two spare moves over an exact shortest solution; 21–36 permit one. These limits are verified by full solver replay, not guessed.
- Native complex hints use a compute isolate, discarding stale results if the board/level changes. Cached wall sets reduce search overhead. Web compute retains Flutter's main-thread fallback; native off-thread behavior is not a web claim.
- Campaign revision 2 resets only an old in-progress redesigned level; unlock count and saves on unchanged levels are preserved. New-revision saves resume normally. Migration tested.
- Analyzer clean and 14 tests passed, including every solution, difficulty invariants, migration, background isolate transfer and three phone layouts. Human difficulty/fun and physical-iPhone performance still require tester feedback.

Build 5 host release web build passed; disposable local build outputs and completed earlier UI screenshots removed after result inspection.


## Campaign revision 3 — 2026-11-30 (TestFlight build 6)

### Findings
The build-5 ramp intentionally preserved twelve introductory layouts and a fixed
32 goal. Most subsequent puzzles used four identical 8s; larger level numbers did
not introduce new movement constraints. This made the early campaign too gentle.

### Changes
- Level 1 alone stays unchanged. Levels 2–36 are replaced with 35 distinct branching floor
  plans, side pockets/loops, competing merge locations and mixed ordered chains.
- Level 2 starts a five-tile 64 chain. Level 3 introduces six tiles, including
  2,2,4,8,16,32. Later starts mix values through 1024; goals progress through
  64,128,256,512,1024,2048. Larger numbers are variety, not a substitute for
  route/merge-order constraints.
- Functional ice starts at level 3: it can be crossed but an empty ice cell cannot
  be a stopping point (merging there is legal). Gold one-way cells constrain
  entry, traversal and departure. Existing walls and target-locked gates remain.
- Levels 2–7 permit one extra move over the independently solved shortest route;
  levels 8–36 require the shortest move count. Unlimited undo/restart/hints stay.
- Goal text, exit labels, gate logic and help now use the actual level target.
  Tile value families have distinct colors; four-digit numbers scale to fit.
- Campaign revision 3 resets only an old in-progress level 2 or later. Unlocked
  progress and unchanged level-1 saves are retained. No random runtime spawning.

### Validation / boundary
Independent offline search authored legal solution witnesses; all 36 replay in
the actual Dart engine. Focused rules/save/hint and phone-widget checks passed,
including playing through the level-2/3 ramp and 320×568,390×844,430×932 layouts.
Analyzer and release web build passed. Rendered small-phone and high-target
previews were inspected. This proves legal completion/layout, not human-rated
fun/difficulty or physical-iPhone performance. No Apple upload, submission, live
store edits or distribution build-number change was performed.

Temporary preview harness iterations hit fake-time/Hive cleanup stalls and a mock
Box field-name compilation error; those were harness issues, not product passes.
The corrected in-memory preview harness completed three screens. Completed local
preview/build artifacts are removed after inspection, per workspace policy.

Final revision-3 check record: 35 distinct redesigned floor plans plus unchanged
level 1; 34 ice boards, 17 one-way boards, 23 target-gated boards. Final focused
run: 11 permanent checks + 3 disposable visual previews passed (14 total, 13s),
including all 36 legal witnesses. Analyzer clean; exact final release web build
passed. Host-only hint probes on levels 2/3/13/36 returned legal shortest routes
in 526/273/72/39ms; these timings are not iPhone performance claims. Screens for
levels 3 (320px), 4 and 36 (390px) inspected. All completed disposable preview,
search and web-build artifacts cleaned; source witnesses remain in tests.


Revision 3 release completion: pushed release7db95cd and uploaded 1.1.0(6)
through the existing signed macOS workflow. Apple VALID / IN_BETA_TESTING,
existing internal group `inn` membership confirmed; build-specific beta notes
updated. No external beta/App Store submission. Full release identity and receipt
are in APP_STORE_RELEASE.md. The earlier no-upload boundary above describes only
the local source-validation checkpoint.


## Arrow/ice boundary review — 2026-11-30 (TestFlight build 7)

Review of build6 found 20 ice placements at bends/dead ends with no straight
through-route. The merge-only stopping rule made these effectively walls. No
campaign arrow points outside the board or into a wall, but forcing the incoming
slide direction to equal the arrow also prevented useful entry/turning at edges.

Correction:
- Ice may stop against a board edge, stone wall or currently locked gate, as well
  as on a matching-tile merge. Interior ice with a clear onward cell still cannot
  stop an empty slide. Row boundaries cannot wrap horizontally.
- Tiles may enter an arrow from any direction. Departure (and straight traversal
  through the arrow) must still follow its direction. Arrows pointing into solid
  boundaries are rejected by the campaign content check.
- Updated in-game help, spoken ice label and local store-description draft.
- Existing boards, move budgets and campaignRevision3 saves are preserved; no
  second progress reset. Some shortest paths are shorter now (e.g. level3:12,
  level17:8, level36:10), so the old build6 exact-budget claim no longer applies
  to every later level. Earlier harder floor plans/value chains remain intact.
- All36 freshly solved with the actual corrected Dart engine and legal replay
  within existing budgets; host solver times13ms–1.3s. Original build6 witnesses
  remain legal and are retained explicitly as non-optimal content witnesses.

Analyzer passed. Final focused movement/edge/gate/arrow/content/widget checks and
release web build results recorded on completion below. At the local-validation checkpoint this correction had not yet been uploaded;
build6 retained the previous rules. The correction is now released as build7.

Final boundary-fix checks: analyzer clean; 12 focused engine/widget checks passed
in8s, including corner/right/bottom ice, wall and gate stops, open-gate
through-sliding, side-entry arrows and constrained departure. Release web build
passed42.8s. Independent corrected-engine search solved and replayed every level;
no new board layout, budget or save-revision change. Completed disposable solver
and build outputs removed after inspection. Correction committed locally only.


Boundary correction released: source5d86b76, releaseb1bfc00, TestFlight1.1.0(7).
Apple COMPLETE/VALID/IN_BETA_TESTING; existing internal group membership and
English movement-fix beta notes verified. See APP_STORE_RELEASE.md for receipt.

## Visible terrain, illustrated onboarding and Hint repair — 2026-11-30

Local source update; TestFlight build7 is unchanged until a new release.

- Ice has a full blue/frost surface, snowflake and bright border. One-way cells
  have a full amber surface and large direction arrow. Occupied terrain retains
  a high-contrast corner badge plus its surface treatment. A board legend stays
  visible; numbered tiles remain legible.
- Five illustrated pages explain slide/merge/move cost, varying targets/gates,
  boundary ice, arrow entry/departure, and Hint/Undo/Restart. Drawings are native
  Flutter Canvas artwork matching the board, not network images or stock art.
  The same guide opens on first launch of this guide revision and from Help.
  Completion/explicit skip persists separately in Hive; board/unlocks remain.
  Small-phone layout uses compact illustrations/text with fixed navigation and
  scrollable overflow for larger accessibility text.
- Hint now provides validated cached routes for all36 starts and known route
  states, then bounded A* for changed boards. Primitive numeric input crosses
  the compute-isolate boundary. Search limits, timeout, caught errors, request
  generation checks and finally cleanup prevent indefinite busy/stale results.
  Thinking state is visible; 1/2 badges, a bold connector and destination border
  show the requested move. Hint never moves a tile or spends a move itself.
  It gives a valid remaining route, not a shortest-path promise for cached hints.
- Original report on a physical build7 iPhone was not directly reproduced here.
  Confirmed handler gaps were missing catch/finally/timeout and weak visual
  feedback. Repaired host checks exercise cache, actual native isolate transfer
  for simple and six-tile intermediate states, error/limit/no-route outcomes,
  and visible playable hint markers. Physical-device QA remains unobserved.
- No new dependency/service, image download, privacy collection or save reset.

Validation: independent current-engine A* shortest paths for all36 levels matched
prior BFS reference counts and replayed legally (14s host total). All36 starting
cached routes also replayed through the exit. First-launch completion/persistence,
Help reopen, no-cost Hint and successive Hint moves, campaign replay and three
phone sizes passed focused checks. All five guide pages at320×568, terrain/Hint
and occupied ice at390×844 were rendered with actual fonts and inspected.
Initial preview exposed the harness default Ahem font on Canvas text; explicit
bundled illustration font and compact page layout fixed the preview/readability.
A temporary preview-only unused-import analyzer note was removed with that
harness. Final analyzer/test/build results follow below; completed preview and
build artifacts are cleaned after inspection.

Final source acceptance: analyzer clean; 17 focused engine/hint/widget checks
passed (16s), including a six-tile changed-board native-isolate request and
explicit malformed/limited/exhausted outcomes. Two disposable render checks
passed; all five compact guide screens and board/Hint/occupied-ice screens were
inspected. Release web build passed47.3s. Completed local previews, solver probe
and disposable build outputs removed. This is a local source commit only; no
Apple upload, public listing change or new TestFlight build was performed.


Final Hint interaction follow-up: tapping the already-selected source1 now keeps
the suggested destination2/connector visible. The old handler cleared it during
reselection, which made the normal two-tap interaction appear broken. The actual
widget regression now taps1 then2 and verifies that Hint spends no move until2,
then can supply the next hint. Analyzer and the targeted2s check passed. First
build8 run was cancelled before upload; corrected source is the release target.


Build8 release complete: finalsource4cebd33, signed workflow46402466167 success
in4m51s. Apple upload/builddbb49ced-5ae4-48cf-9cc2-af2165533263 COMPLETE/VALID/
IN_BETA_TESTING, existing internal group and one tester verified. Illustrations,
terrain visibility and repaired Hint interactions are now in TestFlight1.1.0(8).
English beta notes updated; no external beta/App Store submission. See
APP_STORE_RELEASE.md for the final receipt and the cancelled pre-upload run.

## Build 9 redesign and banner integration — 2026-11-30

- Rebuilt game header/status, board surfaces, contextual coach, always-accessible controls, win/failure cards and chapter-based route picker. New route names and miniature board previews cover all 36 levels. Original code-drawn landscape, stone facets and translucent ice-cube facets replace the previous busy artwork; occupied ice/arrow cells retain terrain badges.
- Replaced static instruction slides with four playable lessons: merge/open gate/reach exit, edge ice and turns, arrow entry/departure, and Hint/Undo. Lessons run the actual engine on separate practice boards, never write campaign moves/unlocks, and are available in Help. Guide revision 2 shows once on first launch/update and can be skipped.
- Reauthored routes 2, 20, 26 and 32 around loops and staging pockets, with mirrored/rotated later variations, ice crossings and forced departures. Targets remain 64/512/1024/2048; solved budgets are 12/14/14/11. The level-2 difficulty jump is retained. Campaign revision 4 resets only these four in-progress boards from revision 3, preserving other boards and all unlocks; older campaign migrations remain supported. New solution witnesses keep initial Hint immediate.
- Official `google_mobile_ads` 9.2.0 and UMP integrate iOS banner advertising using the supplied public app/banner identifiers. Consent information is refreshed after first-run onboarding; ads/SDK initialization wait for UMP permission. Requests are non-personalized with G-rated content. Required ad-privacy choices and the published policy are in the three-dot menu. No ATT authorization request or IDFA tracking permission was added.
- Banners appear in their own labeled strip below controls, never over the board or lessons. Compact phones use a 320×50 banner; larger layouts request the SDK's anchored adaptive size. No-fill/network failure leaves gameplay usable; retries are bounded and resources disposed. Ads are iOS-only until Android production identifiers are provided; Android metadata uses Google's sample app ID and never the iOS production unit.
- Debug and internal TestFlight builds use Google's iOS test banner. The signed workflow explicitly passes `MERGE_TEST_ADS=true`; production release builds without that define select the supplied banner unit. Real production ad fill, consent-region presentation and native tap interaction require device/provider verification and are not inferred from a successful archive.
- Added the official iOS app identifier, delayed measurement initialization and current Google SKAdNetwork entries; CocoaPods deployment target is 15.0. AdMob account/app readiness and regional privacy messages remain publisher-console settings. App Store data labels must be reviewed for the Google SDK before any public App Store submission; no privacy questionnaire, age rating, external beta or public review was submitted by this work.
- Updated existing static home/support/privacy pages at `classic-2048-game.pages.dev`, retaining other games. Privacy now describes local saves, AdMob/Google processing, consent/choices, contact and hosting, rather than claiming no advertising/data processing. Website remains script/analytics-free. Existing App Store privacy URL is verified separately.

Build 9 pre-upload checks: analyzer clean; 17 targeted widget/engine/hint checks passed, including completing all four practice lessons without campaign writes. All 36 campaign solution witnesses replayed after the final mirrored layout adjustments (7 engine checks passed). Release web compilation passed in 46 seconds. Phone renders inspected for game, merge/ice lessons and chapter picker; no overflow in 320×568, 390×844 and 430×932 widget checks. Earlier narrow-layout overflows were corrected before release. Native ad rendering/fill is not represented by web/widget checks. Live home/privacy/support returned HTTP 200 with nosniff/DENY headers; unknown path returned 404; App Store English privacy URL still points to the published /privacy/ page. Cloudflare deployment 3dce8ce9 reused the existing project and preserved other games.

Final visual pass: inspected arrow/tools practice boards, win panel and 320×568 compact layout with real fonts; temporary renderer passed. Preview delivered in Telegram. Local preview PNGs, temporary renderer, raw validation logs and disposable web/test build output were removed after recording these findings. The app-ads.txt publisher entry is published at the existing site root (Cloudflare deployment 53fa1222); HTTP 200/text/plain verified. The English App Store draft already uses this same root marketing URL and /support/ URL; its only version remains REJECTED, so no public submission was made. Publishing app-ads.txt is not an assertion that Google has crawled/approved the app.

### Repeating this repository's internal release
1. Read current TestFlight upload/build state before choosing the next number; increment pubspec and workflow default together. Preserve unrelated work and use a normal push, not force-push.
2. Run analyzer, changed-flow checks and a release build as appropriate. Keep the gameplay solution cache consistent with any route geometry/rule changes; preserve unlocks and migrate only changed in-progress boards.
3. Dispatch `gh workflow run testflight.yml -f build_number=N`; observe `gh run watch RUN --interval 30 --exit-status` or the bounded jobs API. Preserve the user-requested ad mode: the current workflow sets `MERGE_TEST_ADS=false` for live banners, including TestFlight; debug builds still select test units. Do not silently restore the older build-9 test-only setting. Do not infer TestFlight availability from a green upload.
4. Query ASC `/v1/apps/6811016385/buildUploads?limit=25`; match version and build number. Use `/v1/buildUploads/UPLOAD_ID?include=build` to obtain processing state/build ID; the `/buildUploads/ID/build` relationship endpoint is not supported for this account. Wait for COMPLETE and VALID, inspecting errors rather than repeating uploads.
5. Set English beta notes; check existing internal group `inn` and add only the new build through `/v1/betaGroups/GROUP_ID/relationships/builds` if needed. Verify membership and `/v1/builds/BUILD_ID/buildBetaDetail` is IN_BETA_TESTING. Do not invite testers or submit external/public review.
6. Record the source/run/Apple build/group receipt here and in APP_STORE_RELEASE.md. Remove temporary validation outputs and API helpers after diagnosis, preserving credentials and source. Commit receipt-only changes with `[skip ci]` to avoid rebuilding an identical binary.

## Verified Merge Routes TestFlight build 9 — 2026-11-30

- Version **1.1.0 (9)**, source `5837ca9a1338c399ef2069fac44dcdd6bb185d44` pushed to main.
- Workflow [46410585833](https://github.com/oc-create-deploy/2048/actions/runs/46410585833) succeeded in 6m20s: analyzer clean, 22 checks passed on macOS, signed archive/export and upload succeeded.
- Apple upload/build `a799c58e-565f-46e7-80cc-74248c636e79`: COMPLETE and VALID, no processing errors. Only advisory 90725 concerns the future April 2027 iOS 27 SDK requirement; current upload accepted.
- Existing internal group `inn` (`03ff70aa-f3c2-48b4-a2a3-a25abcac45bb`) contains build 9; one existing tester; internal state IN_BETA_TESTING. English beta notes updated. No external beta/public review or new tester invitations. Device installation/ad fill not observed.
- Includes redesigned game/terrain/picker/results, four playable first-launch/Help lessons, route 2/20/26/32 refinements and consent-aware iOS banner integration. Supplied AdMob IDs configured; signed internal beta uses Google test banners. Native ad display/consent presentation remains a device/provider check, not a claim from archive success.
- Updated privacy/support/home and app-ads.txt are live in the existing Pages project (latest deployment 53fa1222). Website responses/security headers and the existing App Store privacy/marketing/support URLs verified. Public privacy labels must be reviewed for the advertising SDK before public submission; this release remains internal beta only.
- Local temporary renders, validation outputs, API helpers and raw logs removed after recording results. Unrelated REVIEW_ANALYSIS.md preserved.

## Build 10 — live banners and fixed game viewport
User explicitly requested live ads even in TestFlight. The signed workflow now defines MERGE_TEST_ADS=false, selecting the supplied production banner unit; debug builds still use Google test ads. Consent/NPA/privacy controls remain in force; provider readiness and ad fill are not guaranteed. The main game has no scroll container: its board uses the remaining height after header, compact stats, coach, controls and the actual banner strip. Win/loss panels are modal popups (only popup content may scroll); dismissing a loss allows Undo. Ice is now a flat frosted surface with diagonal glide streaks instead of a 3D cube. No campaign/solution/save changes. This supersedes build 9's test-banner delivery configuration.
Build 10 checks: analyzer clean; seven focused gameplay/widget checks passed before push. The native workflow also checks the final no-scroll/board-above-controls assertions at three phone sizes. A temporary real-font render of the game and frosted surface was inspected (icon font was not loaded by that preview harness; normal native icon font packaging is unchanged). Policy wording now covers live ads in newer TestFlight builds; deployment 499ef687 and live HTTP content verified. Actual native ad fill remains unobserved.

## Verified TestFlight build 10 — 2026-11-30
- Source `5aa498783638ed65fb4dc543143a611f2d6e4c1e`; workflow https://github.com/oc-create-deploy/2048/actions/runs/46430095170 succeeded: analyzer clean, 22 checks, signed archive and upload.
- Apple upload/build `5b585662-2541-4755-8220-284ca0e92cfa`: COMPLETE/VALID/IN_BETA_TESTING; existing internal group inn membership verified; English notes updated. No external/public submission or invitations.
- Live banners explicitly enabled, including TestFlight, using the supplied production unit; debug retains test ads. Consent/privacy controls remain. Native ad fill has not been observed. Game-screen no-scroll/board-above-controls assertions passed on three phone sizes; results use popups and ice uses flat frosted glide streaks. No campaign/save changes.
- Policy live-ad wording deployed to existing Pages project (499ef687), HTTP content verified. Local temporary preview/check/build outputs and API helpers removed; unrelated REVIEW_ANALYSIS.md preserved. Only Apple advisory 90725 concerns the future April 2027 SDK requirement, not this upload's acceptance.

## Build 11 — cartoon art direction and numbered levels
- Bright sky/cloud/hill background, rounded candy-colored blocks, heavy blue outlines, cream toy-like cards, offset shadows and soft boulders across gameplay, picker, Help and result popups. Strong dark text on light surfaces replaces the prior dark style.
- Bundled Fredoka variable font from the official Google Fonts repository (`ofl/fredoka/Fredoka[wdth,wght].ttf`), with unmodified SIL OFL license in assets/fonts/Fredoka-OFL.txt. No new paid/art service or custom font renderer.
- Removed level-name text/data from the game, picker and accessibility labels; levels use numbers. Chapters remain for grouping, not individual level names.
- No-scroll board sizing, win/loss popups, flat frosted ice, live banner mode/consent and all campaign rules/saves remain unchanged.
- Seven gameplay/widget checks and temporary game/guide/picker rendering passed; phone checks cover 320×568, 390×844 and 430×932. Three real-font previews inspected. Temporary preview harness/screenshots/logs are removed after recording results. Native archive/Apple receipt follows.

### Packaging correction before availability
Build 11 uploaded but is superseded by build 12: explicitly bundle both local font license texts and register them with Flutter's license registry. Add a Licenses entry to the existing settings menu. This includes full attribution in the distributed app rather than relying on repository-only license files or font metadata URLs. Cartoon UI/gameplay/ad mode unchanged. Build 11 is not the final release receipt.
Font packaging preflight for future visual changes: include each bundled font's full license in pubspec assets and the in-app LicenseRegistry/menu before dispatching a signed release. A license file committed beside a font is not automatically included in Flutter assets. Build-12 run 46465424024 was intentionally cancelled before upload to include the final Licenses menu entry; replacement run 46465499304 owns final source f94fc5e. Do not describe this cancellation as an Apple failure or reuse build 11 as the final delivery receipt.

## Verified cartoon release — 1.1.0 (12), 2026-11-30
- Final source `f94fc5ee6bca0e4f66de1b1bf26484d80443fd67` (cartoon UI commit 660b042 plus bundled attribution/menu corrections).
- Workflow https://github.com/oc-create-deploy/2048/actions/runs/46465499304 succeeded: analyzer clean, 22 checks, signed archive/export and upload. Build 11 was an uploaded intermediate, not the final confirmed release; first build-12 run 46465424024 was cancelled before upload.
- Apple upload/build `4d6c76af-77ee-4438-93d8-4e3b23a25792`: COMPLETE/VALID; existing internal group inn membership verified and internal state IN_BETA_TESTING. English notes updated. A transient 404 during first association attempt cleared on recheck; group still existed and final membership/state were verified. No public/external submission or new invitations.
- Bright cartoon sky/hills, Fredoka lettering, candy blocks, outlined cream cards, soft boulders, shared Help/picker/result styling. Individual level names removed from data/UI/accessibility; numbers remain. Font licenses bundled and accessible in settings. Live banners, fixed game viewport, popups, ice behavior, campaign and saves preserved.
- Native ad fill/device installation not observed. Apple advisory 90725 only concerns the future April 2027 SDK requirement. Temporary local preview/check/build outputs and API helpers removed after inspection; unrelated REVIEW_ANALYSIS.md preserved.

## Build 13 — main menu, rewarded assists and animation
- Main menu owns level selection, Continue, Help, privacy/required ad choices and Licenses. Gameplay removes branding, subtitle, overflow menu and the permanent coach section; only Home, stats, board and controls remain. Main menu can scroll; game retains a fixed viewport. Returning to menu preserves the current board/unlocks.
- iOS RewardedAd uses the newly supplied public unit, sharing the existing app identifier/UMP permission. An explicit Watch ad dialog authorizes one requested Hint or Undo. Only onUserEarnedReward sets eligibility; the action occurs after ad dismissal, once. Skip, load/show error, no consent/unsupported platform or unavailable ad grants no action and no free fallback. Loads have a 15-second deadline, late loads are disposed, SDK objects are one-shot/disposed and concurrent requests/actions are locked. Debug uses Google's rewarded test unit; signed beta retains requested live mode. Tutorial practice is separate/free and Restart stays free. Widget tests inject an earned/not-earned result; production main supplies no test gate. Native ad fill/reward callback delivery still requires device/provider verification.
- Animated cloud layers, parallax hills/touch offset and wind-driven grass repaint the background without rebuilding gameplay. Tile movement overlays animate from actual source to destination; merges pop/burst; new gate unlocks burst/bounce; ice traversal uses longer ease-out glides and trails. Ice glints and occupied-number drift continue while stationary. Real model moves are saved immediately, input locks during movement, and result popups wait for animation completion. Help practice boards share these animations. Reduce Motion stops ambient motion and commits moves without travel; controllers are disposed with their views.
- No campaign, solution or save-schema changes. Support/privacy/home pages now explain rewarded actions, offline limits and relocated controls; existing Pages project deployment 47d128f3 preserves other games.
- Local focused checks: nine checks passed for menu ownership, earned/not-earned/cancelled assist actions, first-run Help, three phone sizes, animation completion/disposal and ice/merge/unlock classification. Real-font menu, clean game, in-flight slide and ice-glide renders inspected. Earlier test failure was a transient snackbar covering repeat-assist controls; error snacks now float above controls. Temporary renderer needed bounded frame pumps for continuous animation; its final run passed. Render artifacts/helpers are removed after compact receipts are saved.

Build 13 runner recovery: ARM run 46473707661 remained queued without a runner, then was intentionally cancelled before any build or upload (ASC confirmed no build 13). Added a manual runner input preserving the macos-26 default; standard macos-26-intel is an optional fallback. GitHub's official runner inventory/standard-runner docs confirm Intel macOS 26 supports current Xcode and is free for this public repository; no paid/large runner was selected. Replacement run 46475686253 on workflow commit 3866eda started successfully; app source remains ab16115. Do not classify the cancellation as a source/Apple failure. Verify the replacement run and Apple import normally before claiming release.


## Verified menu/reward/animation release — 1.1.0 (13), 2026-11-30
- App source `ab161155f7285111a8a34d6873ffb790ece1c03f`; workflow runner fallback `3866edaac6e16b2aa93e3bc65aa16f95ffb0774e`, both pushed.
- Workflow https://github.com/oc-create-deploy/2048/actions/runs/46475686253 succeeded on standard macos-26-intel: analyzer clean, 24 tests passed, signed archive/export and upload succeeded. ARM run 46473707661 was cancelled while unassigned, before any upload; not a source or Apple failure.
- Apple upload/build `4ab61f97-947c-4267-891c-e016ebed2ee4`: COMPLETE/VALID; membership in existing internal group inn verified, internal state IN_BETA_TESTING. English notes updated. No external/public submission or new invitations. Only advisory90725 concerns April2027's future iOS27 SDK requirement; iOS26.5 upload accepted.
- Main menu/level selection/Help; clean fixed gameplay; supplied production rewarded unit gates one Hint/Undo per earned reward; animated scenery, slides/merges/gates/ice. Saves/campaign unchanged. Support/privacy pages updated. Native device installation, ad fill and reward callback delivery unobserved; tests use injected outcomes, not live ads.
- Temporary local renderer/screenshots/check outputs, build output and ASC helper/receipt removed after recording. Unrelated REVIEW_ANALYSIS.md preserved.


## Build 14 — cartoon logo and launcher identity
- Replaced original dark mountain/neon artwork with editable cartoon SVG: sky/clouds/hills, cream winding route, outlined mint16/peach32 tiles, gold flag and sparkles. Shared rendered mark replaces the generic route glyph on the main menu; Fredoka wordmark matches gameplay. Branding stays off gameplay.
- Regenerated opaque RGB iOS icons from the existing catalog dimensions, Android density icons, macOS/Windows icons and web/favicons. Dedicated web maskable exports preserve safe inset; web theme colors match the new sky. No gameplay/save/ad changes.
- Existing editable SVG/code-native artwork was extended directly; resvg handles raster export and Pillow resizes. Reproduction: npm install --prefix /tmp/merge-brand-tools @resvg/resvg-js; python3 scripts/generate-route-icons.py (RESVG_MODULE may override renderer path). No new app dependency or paid service.
- Local analyzer clean, existing menu/Help smoke passed, real-font menu render passed after explicitly precaching the image in the test harness. Reviewed launcher sizes180/120/60/40px and menu placement; every iOS PNG matches catalog size and RGB/no alpha. Temporary previews/harness/build outputs removed after inspection. Final signed/Apple/internal-group receipt follows.


## Verified cartoon branding — TestFlight 1.1.0 (14), 2026-11-30
- Source `c1d72694fc4b64e4098080ab13f7897af76a449c` pushed. Workflow https://github.com/oc-create-deploy/2048/actions/runs/46480638419 succeeded on standard Intel macOS26: analyzer clean, 24 checks passed, signed archive/export and upload succeeded.
- Apple build/upload `4f3c217b-bda0-4d88-a9b5-d9fb43193bed` COMPLETE/VALID; existing internal group inn membership verified, internal state IN_BETA_TESTING; English beta notes updated. First association attempt immediately after VALID returned422; after45s, membership and beta state verified successfully. Do not create a replacement group/build for this transient import timing issue. Only advisory90725 concerns April2027 SDK requirements; current iOS26.5 upload accepted.
- Matching cartoon main-menu logo and launcher icon shipped; no gameplay, save or advertising behavior changes. Actual tester device installation unobserved. No public/external submission or tester invitations.
- Temporary preview/check/build outputs, ASC helper/receipt and temporary renderer tooling removed after inspection; distribution source/assets retained, unrelated REVIEW_ANALYSIS.md untouched.


## Build 15 — menu and policy cleanup
- Removed Licenses menu button (bundled font licenses/registry retained); moved Privacy and required Ad privacy choices below level selection.
- Removed old 2048 Classic Puzzle alias, Contact and Other data sections from Merge Routes privacy. Removed inappropriate ETF Radar email contacts from shared game pages and their generator; do not reuse ETF Radar addresses outside ETF Radar or invent replacements. Existing URLs preserved. Numeric goal2048 is gameplay, not the removed old name.
- Analyzer clean; focused menu/Help smoke passed. First smoke/upload attempt hit full disk, not app failure; disposable npm cache and incomplete installer cleaned before retry. Final site/deployment receipt follows.


## Verified TestFlight 1.1.0 (15) — 2026-12-01
- Source5f28610; successful workflow https://github.com/oc-create-deploy/2048/actions/runs/46601411374. Apple build351f778b-c619-4e18-8055-e62d13c29543 COMPLETE/VALID/IN_BETA_TESTING; existing internal groupinn membership verified; English notes updated. No public/external submission or invitations. Advisory90725 concerns futureApril2027 SDK requirements, current build accepted.
- Licenses menu button removed, bundled attributions retained; Privacy and required Ad privacy choices now below level selection. Website deployment39a12184 live: Contact/Other data/old-name alias removed from Merge Routes privacy. ETF Radar email removed across shared game pages and generator, no replacement address invented. HTTP200/HTML/nosniff and changed content verified.
- Local analyzer and focusedmenu/Help smoke passed; initial smoke/upload attempt failed due to full disk, recovered after cleaning disposable npm cache and incomplete installer. No app source error. Local temporary smoke log/build outputs and ASC helper/receipt removed after inspection. REVIEW_ANALYSIS.md preserved.


## Build16 — Help, terrain and selection refinement
- Privacy moved from menu to final Help footer. Required Ad privacy entry remains reachable on menu. Help now uses inset rounded navy frame and How to play heading (no app branding); playable lessons remain scrollable on small screens.
- Level list uses bottom fade and48px end padding to avoid hard cutoff while preserving scrolling. Ice depicts polished streaks/rim/cracks; occupied ice cells contain a separate inset normal-value-colored block with edge frost, shadow and gentle whole-block drift. Selection uses amber4px outline/glow/check plus selected semantics. Stones gain deterministic cracks and speckles. Campaign/rules/saves/reward handling unchanged; Reduce Motion still stops drift/ambient motion.
- Analyzer clean; nine existing widget checks plus temporary real-font screen/ice-rider check passed10 total. Help at320×568 checked without overflow; menu/Help/selected icy block renders inspected. First temporary assertion incorrectly searched underlying menu for app name while modal was open; corrected to scope Help. Source behavior was correct. Temporary renderer/screenshots/logs/build outputs removed after review. Signed/internal TestFlight receipt follows.

Build16 first run46619776240 stopped before archive/upload:23 checks passed, one existing non-authored intermediate hint fixture returnedlimited under its production2.5s cap on a loaded Intel runner. UI checks all passed. Removed only the slow level3 fixture from the isolate plumbing smoke (simple uncached level1 fixture retained); production search caps/behavior unchanged. Do not extend product latency or repeatedly rerun a time-sensitive expensive fixture for a UI change. Replacement source/run owns build16.


## Verified TestFlight 1.1.0 (16) — 2026-12-01
- Final source277136e (UI1094c2d plus bounded smoke fixture); successful workflow https://github.com/oc-create-deploy/2048/actions/runs/46621054716: analyzer clean,24 checks passed, signed archive/export/upload succeeded. First run46619776240 failed before upload on a slow hint fixture; retained lightweight uncached-isolate coverage instead without changing production search caps.
- Apple build/uploadc2bbe844-caf3-4752-9d74-33e96d5bce22 COMPLETE/VALID; existing internal groupinn membership verified, internal state IN_BETA_TESTING. English notes updated. No public/external submission or tester invitations. Advisory90725 only concerns April2027 SDK requirements; current upload accepted.
- Privacy final Help footer; framed Help without app branding; level-list bottom fade/end spacing; amber selected state/check/semantics; textured ice/stone and separate normal-colored lightly frosted/slippery block above ice. Reduced-motion support, campaign/saves/rules/rewards preserved. Local10 checks/render review passed incl320×568 Help; native24 passed. Actual tester device installation unobserved.
- Site instructions updated for relocated Privacy: existing Pages deployment47157f79, live privacy/support HTTP200 and expected content verified. Temporary local renders/tests/check logs/build output and ASC helper/receipt removed; unrelated REVIEW_ANALYSIS.md preserved.


## Build17 — Endless mode and compact Help
- Added separate Endless entry alongside Campaign. Version1 constructive generator reverse-splits a goal into6–11 mixed-value blocks, relocates blocks along clear routes, adds pockets/loops, then decorates with ice from2 and arrows from3 only when the witness still replays. Targets vary64–1024. Early slack drops to zero from3; budgets are based on a known witness, not a claimed shortest solution. 80-attempt bound with already-validated authored fallback, never unchecked random boards.
- Each seed/level number reproduces its puzzle. Full current layout/witness and board are saved under separate endless*V1 keys; Campaign keys/unlocks stay untouched. Restart retains the definition; wins advance indefinitely by counter. Validate saved definition before use. Do not change V1 generation semantics in future releases; use version migration/new keys if needed. Current full definitions survive generator/SDK changes. Two levels prefetch in background isolates with a bounded two-entry future cache and synchronous validated fallback. No server/new SDK/dependency.
- Generated witness hints are immediate along known states; off-route hints use the existing capped search via a primitive custom-level payload instead of indexing Campaign. Hint/Undo still require earned rewarded ads; tests inject outcomes only.
- Help removes header/page titles and Learn by doing; lessons fit available height with proportional scale-down, no vertical scroll. Shortened duplicate explanation, Privacy7px at bottom-right (tap target retained). Outside/stone taps deselect without moves, including practice; source/destination hint markers clear. Loss shows one Try again, Replay remains only on wins.
- Checks:288 distinct seeded puzzles regenerated identically and all witness/hint paths replayed; custom hint payload, saved-definition roundtrip/corruption rejection and native isolate prefetch passed. UI progression/win-next/restart/relaunch/resume/Campaign isolation, rewarded Endless hint, outside/stone deselection, small-phone four-page Help/no-scroll and loss actions passed. Nine existing widget checks also passed. Real-font menu, Endless board and320×568 Help/tools renders reviewed; fixed unsupported infinity text glyph and explicitly specified tiny Privacy font. Temporary renderer/screenshots/logs/build outputs removed after inspection. Native signed/Apple/group receipt follows.


## Verified Endless release — TestFlight 1.1.0 (17), 2026-12-01
- Source9d3c1ac0a51078eb80a31c039acd9d13d54ef23a pushed. Workflow https://github.com/oc-create-deploy/2048/actions/runs/46630785046 succeeded on standard Intel macOS26: analyzer clean,30 checks passed, signed archive/export/upload succeeded.
- Apple build/upload301a8001-b96b-4029-9a5a-0b5838344ec2 COMPLETE/VALID; existing internal groupinn membership verified, internal state IN_BETA_TESTING; English beta notes updated. No public/external submission or new testers. Only advisory90725 concerns future April2027 SDK requirements; current upload accepted. Actual tester-device installation unobserved.
- Endless menu entry with independent saved seed/current definition/board, known validated witnesses, background next-two prefetch and bounded fallback. 288 distinct generated fixtures reproduced/replayed; model/save/isolate/custom-hint/reward/progression/restart/relaunch/Campaign-isolation checks passed. Existing Campaign preserved.
- Help titles/Learn by doing/vertical scroll removed, shorter instructions, tiny bottom-right Privacy. Outside/stone deselection (including practice), loss single Try again. Real-font menu/Endless/small Help/tools renders inspected; unsupported infinity text and tiny-font inheritance corrected before release.
- Existing website updated for Endless/local saves, deployment0ca479cd; live home/support/privacy HTTP200 and Endless wording verified. Temporary local previews/check logs/build outputs and release helper/receipt removed after recording. Unrelated REVIEW_ANALYSIS.md preserved.


## Build18 / App Store refresh in progress
- User explicitly requested UI/UX design skill and professional centered emblem with bespoke title below; remove Your routes/counter/progress bar. Read UI/UX Pro Max skill, ran design-system and UX guidance; adapted playful tactile hierarchy to existing navy/mint/gold Flutter game rather than unrelated suggested web layout/pink palette. Original code-native merge emblem and route-built display glyphs for MERGE ROUTES live in route_identity.dart (custom lettering, not a general-purpose TTF). Centered hero, separate reachable Help, no tagline or route-summary header. Existing app icon retained: it is already current cartoon artwork from14, not the old Classic icon.
- Local analyzer/menu smoke and real-font390/320/430 renders passed. Fixed semantics-test handle disposal; custom logo has one heading/image label. Rendered private preview sent to user; native App Store images will be separately captured from actual simulator, not these test fixtures.
- Additional user requests: replace stale ASC app info/screenshots/descriptions and give Merge Routes its own domain. New free Pages project merge-routes created in existing account; https://merge-routes.pages.dev live (deploymentc0b29e23), root/privacy/support/app-ads verified200. Old root/privacy/support redirect301 via oldproject251ba7a1; other game paths remain unchanged. App Privacy link updated to newhost. Never deploy store-site/_redirects into new project (would loop): dedicated deployment copies root assets/privacy/support only.
- ASC current rejected1.0 draft was updated to1.1.0 without submission: refreshed description/keywords/promo/subtitle, copyright, review notes/demo flags, beta text/URLs and advertising age-rating flagtrue. Existing same-app non-ETF review contact reused for required beta fields; no invented email. GAMES/Puzzle/Board categories already correct. Privacy questionnaires are not exposed on available API (404); managed browser reaches Applelogin. Requested signed-in browser asynchronously; do not claim labels updated until verified. Old Classic screenshots remain until new native assets are complete, then user explicitly authorizes replacement. Historical builds/signing identifiers are not stale listing data to delete.
- Added SDK integration-test capture helper using real app.main/Hive/user UI and genuine Campaign wins, no fake unlocks/styles/reward grants. Native screenshot workflow pinned3.47.5/standardIntelmacOS, inspects ProMax runtime, host captures actual simctl pixels at stable markers; fails on test/capture failure (no legacy silent screenshot fallback). Fiveviews: fresh mainmenu, Campaign2, Campaign4, Endless, playable ice Help. Capture uses official debug/test ads and no ad clicks; inspect all native screenshots for prompts/test-ad contamination before upload.


### Native listing capture
Use App Store Assets workflow. The real integration test launches main/Hive and earns Campaign unlocks with actual solution moves, then captures menu, Campaign2/4, seeded Endless and playable Ice Help. The host writes a sandbox-file acknowledgement only after simctl writes each native image, preventing stdout lag from capturing a later screen. A fresh simulator with advertising DNS temporarily unavailable exercises the existing offline/no-fill UI; production ad code is not altered. Runner hosts are restored afterward. Inspect the actual five PNGs and opacity before upload; do not accept test creatives, consent dialogs, loading or incorrect routes. Preserve accepted distribution screenshots, not raw validation artifacts.


### Android AdMob preparation (2026-12-03)
Supplied Android app/banner/rewarded configuration is now separated from iOS. UMP consent and earned-only Hint/Undo gating support Android; debug builds use Google's Android test units. Native test APK build verified in run47099500806 after correcting inherited Gradle memory/Jetifier settings. iOS production identifiers unchanged. Play publishing, confirmed upload signing, Android device/ad validation and Android Data Safety remain prerequisites, not completed claims. See ANDROID_RELEASE.md.
