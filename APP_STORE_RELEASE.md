# Merge Routes TestFlight candidate

- Display/listing name: Merge Routes
- Bundle ID retained: com.gamedevplayable.ttte
- Candidate: 1.1.0 (8)
- Release scope: internal TestFlight only, not App Review resubmission
- Source acceptance: campaign revision 3, all 36 levels solvable; focused rules, migration and phone widget checks passed; web release built. Native signing/upload is checked by TestFlight CI.
- Existing icon/launch artwork retained for this beta.

## Historical rejected 2048 release (not current candidate)

# App Store release

## App configuration

- Product name: `2048`
- App Store Connect name: `2048 Classic — Number Merge` (Apple ID `6811016385`)
- Bundle ID: `com.gamedevplayable.ttte`
- Marketing version: `1.0.0`
- Current production candidate: App Store version `1.0`, binary version `1.0.0`, build `2`
- Minimum iOS version: 13.0
- Supported device family and orientation: iPhone only, portrait
- Network access, tracking, advertising, analytics, accounts, and sensitive-device permissions: none
- Local data: current board and best score are stored only on the device with Hive

The app includes a full-size opaque 1024×1024 App Store icon and a static, lightweight launch screen. It does not request camera, microphone, photo, location, contacts, Bluetooth, tracking, or notification permissions.

## App Store Connect listing

- Subtitle: `Slide, merge, reach 2048`
- Primary category: Games → Puzzle, Board
- Secondary category: Entertainment
- Age rating: 4+
- Price: Free
- Availability: all 175 current App Store territories, including future territories
- Release method: manual release after approval
- Build: `2` (VALID; export compliance cleared)
- App privacy source-of-truth: no data collected and no tracking
- Third-party content: declared (the original game source is MIT licensed)

## Public product pages

- Product page: `https://classic-2048-game.pages.dev/`
- Support: `https://classic-2048-game.pages.dev/support/`
- Privacy policy: `https://classic-2048-game.pages.dev/privacy/`

## Validation

On Linux, run:

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web --release
```

An Android debug build can also be used as a cross-platform compile check when an Android SDK is installed: `flutter build apk --debug`.

## TestFlight workflow

The manual **TestFlight** GitHub Actions workflow validates the app, creates a signed IPA on macOS, and uploads it with an App Store Connect API key. Configure these GitHub Actions repository secrets:

- `ASC_KEY_ID`
- `ASC_ISSUER_ID`
- `ASC_PRIVATE_KEY` (the complete `.p8` text)
- `BUILD_CERTIFICATE_BASE64` (base64-encoded Apple Distribution `.p12`)
- `P12_PASSWORD`
- `BUILD_PROVISION_PROFILE_BASE64` (base64-encoded App Store provisioning profile named `2048 App Store`)

Run **Actions → TestFlight → Run workflow** and enter a build number higher than every build previously uploaded for version 1.0.0. The workflow derives the Apple team identifier and provisioning UUID from the profile; neither value nor any signing credential is committed.

## macOS-only verification before first upload

1. Confirm the bundle ID exists in the intended Apple Developer team and the App Store Connect app record uses it.
2. Open `ios/Runner.xcworkspace` in the current stable Xcode and verify the Release signing identity/profile.
3. Run `flutter build ipa --release --build-name 1.0.0 --build-number 1` with the distribution profile installed, or run the TestFlight workflow.
4. Inspect the archive with Xcode Organizer and validate it with App Store Connect.
5. Complete App Store Connect metadata, screenshots, age rating, content rights, category, support/privacy URLs, and the privacy questionnaire. Based on the current source, the app collects no data and does not track users; re-review this answer whenever dependencies or features change.

## Verified TestFlight deployment — 2026-11-28

- App Store Connect name verified: **Merge Routes** (existing app 6811016385).
- Release source: `2dfdd54`, pushed to main.
- macOS workflow: https://github.com/oc-create-deploy/2048/actions/runs/46119730835 — success (format/analyze/tests, signing, archive/export and upload).
- Version **1.1.0**, build **3**, build ID `4e8d1344-61a2-41f1-8374-ec9f9bc1dc82`.
- Apple processing: `VALID`; encryption declaration false; internal state `READY_FOR_BETA_TESTING`.
- Existing internal group `inn` confirmed to contain build 3; existing tester membership verified (prior tester state INSTALLED). New build installation not observed.
- External state `READY_FOR_BETA_SUBMISSION`: not submitted for external beta review or App Store review.
- TestFlight beta notes describe the controls, scope and retained early icon/launch artwork.
- Local bulky validation artifacts from the earlier web run removed after result inspection; retain this compact record.

## Verified TestFlight build 4 — 2026-11-28

- Release source `57241ca`; workflow https://github.com/oc-create-deploy/2048/actions/runs/46121377923 passed.
- Version 1.1.0 (4), build ID `f6b0eb8b-a659-4408-b5ff-69220476909e`.
- Apple processing VALID; internal state IN_BETA_TESTING; build present in existing `inn` group with one existing tester. New installation not observed.
- 36 levels (+24), individually verified by legal shortest-solution replay. New level budgets are shortest solution +2. Original 12 levels/save ordering retained.
- Larger board, compact/tightened spacing, top-aligned UI, correct grid height, native dropdown icon, scrollable level picker, bundled licensed serif type.
- New original route/flag icon: opaque 1024px RGB master plus platform assets.
- App Store draft and TestFlight English descriptions updated; build-specific beta notes updated. No external beta review or App Store submission.
- Analyzer clean; 12 tests passed. Final layout-only follow-up: all four widget tests passed at 320×568 / 390×844 / 430×932. macOS CI reran the complete checks successfully.
- Release web build passed. Three phone-size browser renders inspected with no page errors; compact-phone controls fit. Actual UI preview delivered; local bulky validation/build outputs removed after inspection.

## Verified TestFlight build 5 — 2026-11-28

- Release source `1915916`; https://github.com/oc-create-deploy/2048/actions/runs/46123636154 — success.
- Version 1.1.0 (5), build ID `cc9c8d4f-5abf-4c6d-80bb-1e81f5a69cff`; VALID, IN_BETA_TESTING, present in existing internal group with one tester. New installation not observed.
- Redesigned 24 later puzzles: four/five starting tiles, branching side pockets, mixed-value chains, 3–4 merges, optimal budgets +1/+2. All 36 solutions replayed successfully.
- Native complex hints run in an isolate; old in-progress redesigned board restarts, unlocked progress retained. First 12 layouts and tutorial saves unchanged.
- Analyzer, 14 tests and release web build passed; macOS source validation, signed archive/export and upload passed. Beta notes updated; no external review or App Store submission.
- Local disposable validation/build outputs cleaned after inspection; compact results retained here and in MERGE_ROUTES.md.


## Build 6 release in progress — 2026-11-30

- User explicitly authorized push and TestFlight deployment for campaign revision 3.
- Campaign source b091523: harder progression from level 2, 35 distinct redesigned
  layouts, goals through 2048, ice/one-way obstacles, mixed starts including 2.
- Last Apple build verified as 5; next upload is 1.1.0 (6). Existing internal group
  `inn` retained. No App Store/external beta review submission authorized here.
- Local checks and boundary are recorded in MERGE_ROUTES.md. Signed macOS build,
  Apple processing and internal group availability remain pending below.


## Verified TestFlight build 6 — 2026-11-30

- Campaign source `b091523`; release source `7db95cd20d8ed7d5468d50b3bd084ea17c4a51da`
  pushed to main. Native workflow https://github.com/oc-create-deploy/2048/actions/runs/46388211150
  succeeded in 5m06s: format/analyze/tests, distribution signing, archive/export,
  and Apple upload. Bundle `com.gamedevplayable.ttte`, version 1.1.0 (6).
- Upload receipt and build ID `f8411f59-f05d-483d-a832-3351f6d504b8`.
  Apple upload COMPLETE, build VALID, encryption declaration false;
  internal state IN_BETA_TESTING. Build present in existing `inn` internal group
  with one existing tester. New installation on a tester's device not observed.
- English build-specific beta notes updated for level-2 difficulty, ice/one-way
  rules, variable targets and saved-unlock migration. No new tester invitations,
  external beta review or App Store review submission.
- Apple import took several minutes after upload success. Read
  `/v1/apps/{app}/buildUploads`, then `/v1/buildUploads/{id}?include=build` to
  distinguish delivery/import from build availability. The direct
  `/buildUploads/{id}/build` relationship rejects GET; include is supported.
- Non-blocking Apple SDK notice 90725: this archive uses iOS26.5; SDK27 becomes
  required April2027. No current upload/processing errors. Existing deployment
  credentials reused without changing signing or certificate/profile secrets.
- Local disposable validation outputs were already cleaned; temporary API helper
  removed after recording this result. Unrelated REVIEW_ANALYSIS.md preserved.


## Build 7 release preparation — 2026-11-30

- Explicit user push/deploy request for movement correction5d86b76.
- Version1.1.0(7); verified last Apple upload6, no duplicate7 upload exists.
- Ice stops at solid boundaries; arrows allow side entry but constrain departure.
  Existing layouts/budgets/saves preserved. All36 corrected-engine solutions
  replayed; analyzer,12 focused checks and release web build passed locally.
- Native signed workflow, Apple processing and internal distribution pending.


## Verified TestFlight build 7 — 2026-11-30

- Movement correction source5d86b76; release source
  `b1bfc0061182a1851eb9f3dd0babc6c9c70322c5`, pushed to main.
- Signed macOS workflow https://github.com/oc-create-deploy/2048/actions/runs/46393315574
  succeeded in5m32s (source checks, signing, archive/export, upload).
- Version1.1.0(7), bundlecom.gamedevplayable.ttte; Apple upload/build
  `c7201f8e-95f2-4f67-8525-8b225c75b8c4`: COMPLETE, no upload errors,
  buildVALID, internalIN_BETA_TESTING. Build membership in existing internal
  group`inn` confirmed, one existing tester. Device installation not observed.
- English beta notes updated: ice stops against edges/walls/locked gates or on
  a merge; arrows accept entry from any side but still constrain departure and
  traversal. Existing boards/unlocks/budgets preserved; all36 solvable.
- No external beta/App Store submission, new invitations, signing changes or
  extra service/dependency. Temporary API verification helper deleted after
  recording this compact receipt; unrelatedREVIEW_ANALYSIS.md preserved.


## Build 8 preparation — 2026-11-30

- User explicitly requests push/deploy when finished, including these completed
  changes and future authorized Merge Routes work (internal TestFlight scope).
- Source519709a: prominent terrain, illustrated first-launch/Help guide, repaired
  hints. Analyzer,17 focused checks,36 search comparisons and web build passed.
- Last Apple upload7 verified COMPLETE; no build8 upload exists. Next1.1.0(8).
- Native signing/upload, Apple processing and internal availability pending.


Build8 final interaction correction: workflow46401882386 was intentionally
cancelled during archive, BEFORE upload, after discovering that re-tapping Hint
source1 cleared destination2. Source checks had passed; this was not an Apple
upload failure. Added a source re-tap guard and an explicit tap1-then-tap2 UI
regression; analyzer clean and focused check passed2s. Apple buildUploads still
has no8, so build number8 is safe to reuse for the corrected source below.


## Verified TestFlight build 8 — 2026-11-30

- Feature source519709a; final release source
  `4cebd333821edeca600ab5c2d3b2285b11450244`, pushed to main.
- Successful signed macOS workflow:
  https://github.com/oc-create-deploy/2048/actions/runs/46402466167
  (4m51s; source validation, signing, archive/export and upload passed).
- Version1.1.0(8), bundlecom.gamedevplayable.ttte; upload/build ID
  `dbb49ced-5ae4-48cf-9cc2-af2165533263`: Apple COMPLETE, no upload errors,
  VALID, internalIN_BETA_TESTING. Present in existing internal group`inn`,
  one existing tester. Actual installation on the tester's device unobserved.
- English beta notes updated for illustrated first-launch/Help, prominent
  ice/arrow surfaces and occupied badges, bounded/instant hints, and the final
  tap1-then-tap2 interaction fix. Board/unlocks/budgets preserved.
- First workflow46401882386 intentionally cancelled BEFORE upload for that final
  Hint interaction regression; no duplicate8 upload exists. Do not report it as
  an Apple processing failure. Successful run above contains the corrected code.
- No external beta/App Store review, new tester invitations or signing changes.
  Temporary API helper removed after receipt recording. No local bulky artifacts
  retained; unrelated REVIEW_ANALYSIS.md remains untouched.
- Standing user instruction: future completed authorized Merge Routes changes
  include push and internal TestFlight deployment without routine re-confirmation.

## Merge Routes build 9 candidate — 2026-11-30

Candidate 1.1.0 (9): screen/terrain redesign, interactive onboarding, four revised routes and iOS AdMob banner/UMP integration. Supplied publisher IDs configured; signed internal beta intentionally uses Google test banners via `MERGE_TEST_ADS=true`. Live advertising fill and privacy presentation need native device/provider verification. Current release does not submit a public version; review App Store SDK data labels and AdMob privacy messages before a public submission. See MERGE_ROUTES.md for implementation, save migration and validation scope. Final signed/Apple/group receipt follows after verification.

## Verified Merge Routes TestFlight build 9 — 2026-11-30

- Version **1.1.0 (9)**, source `5837ca9a1338c399ef2069fac44dcdd6bb185d44` pushed to main.
- Workflow [46410585833](https://github.com/oc-create-deploy/2048/actions/runs/46410585833) succeeded in 6m20s: analyzer clean, 22 checks passed on macOS, signed archive/export and upload succeeded.
- Apple upload/build `a799c58e-565f-46e7-80cc-74248c636e79`: COMPLETE and VALID, no processing errors. Only advisory 90725 concerns the future April 2027 iOS 27 SDK requirement; current upload accepted.
- Existing internal group `inn` (`03ff70aa-f3c2-48b4-a2a3-a25abcac45bb`) contains build 9; one existing tester; internal state IN_BETA_TESTING. English beta notes updated. No external beta/public review or new tester invitations. Device installation/ad fill not observed.
- Includes redesigned game/terrain/picker/results, four playable first-launch/Help lessons, route 2/20/26/32 refinements and consent-aware iOS banner integration. Supplied AdMob IDs configured; signed internal beta uses Google test banners. Native ad display/consent presentation remains a device/provider check, not a claim from archive success.
- Updated privacy/support/home and app-ads.txt are live in the existing Pages project (latest deployment 53fa1222). Website responses/security headers and the existing App Store privacy/marketing/support URLs verified. Public privacy labels must be reviewed for the advertising SDK before public submission; this release remains internal beta only.
- Local temporary renders, validation outputs, API helpers and raw logs removed after recording results. Unrelated REVIEW_ANALYSIS.md preserved.

## Verified TestFlight build 10 — 2026-11-30
- Source `5aa498783638ed65fb4dc543143a611f2d6e4c1e`; workflow https://github.com/oc-create-deploy/2048/actions/runs/46430095170 succeeded: analyzer clean, 22 checks, signed archive and upload.
- Apple upload/build `5b585662-2541-4755-8220-284ca0e92cfa`: COMPLETE/VALID/IN_BETA_TESTING; existing internal group inn membership verified; English notes updated. No external/public submission or invitations.
- Live banners explicitly enabled, including TestFlight, using the supplied production unit; debug retains test ads. Consent/privacy controls remain. Native ad fill has not been observed. Game-screen no-scroll/board-above-controls assertions passed on three phone sizes; results use popups and ice uses flat frosted glide streaks. No campaign/save changes.
- Policy live-ad wording deployed to existing Pages project (499ef687), HTTP content verified. Local temporary preview/check/build outputs and API helpers removed; unrelated REVIEW_ANALYSIS.md preserved. Only Apple advisory 90725 concerns the future April 2027 SDK requirement, not this upload's acceptance.

## Verified cartoon release — 1.1.0 (12), 2026-11-30
- Final source `f94fc5ee6bca0e4f66de1b1bf26484d80443fd67` (cartoon UI commit 660b042 plus bundled attribution/menu corrections).
- Workflow https://github.com/oc-create-deploy/2048/actions/runs/46465499304 succeeded: analyzer clean, 22 checks, signed archive/export and upload. Build 11 was an uploaded intermediate, not the final confirmed release; first build-12 run 46465424024 was cancelled before upload.
- Apple upload/build `4d6c76af-77ee-4438-93d8-4e3b23a25792`: COMPLETE/VALID; existing internal group inn membership verified and internal state IN_BETA_TESTING. English notes updated. A transient 404 during first association attempt cleared on recheck; group still existed and final membership/state were verified. No public/external submission or new invitations.
- Bright cartoon sky/hills, Fredoka lettering, candy blocks, outlined cream cards, soft boulders, shared Help/picker/result styling. Individual level names removed from data/UI/accessibility; numbers remain. Font licenses bundled and accessible in settings. Live banners, fixed game viewport, popups, ice behavior, campaign and saves preserved.
- Native ad fill/device installation not observed. Apple advisory 90725 only concerns the future April 2027 SDK requirement. Temporary local preview/check/build outputs and API helpers removed after inspection; unrelated REVIEW_ANALYSIS.md preserved.

## Build 13 candidate — 2026-11-30
Main menu/level selection; gameplay branding/overflow/coach removed; supplied rewarded unit gates one Hint/Undo per earned ad, never dismissal alone. Animated background, parallax, tiles/merges/gate/ice; Reduce Motion and existing saves preserved. Local analyzer and nine focused checks passed; motion/menu renders inspected. Native rewarded fill/completion remains device/provider-unverified; no live ads were exercised by local tests. Updated support/privacy pages published to existing Pages project. Final signed/Apple/group receipt follows.


## Verified menu/reward/animation release — 1.1.0 (13), 2026-11-30
- App source `ab161155f7285111a8a34d6873ffb790ece1c03f`; workflow runner fallback `3866edaac6e16b2aa93e3bc65aa16f95ffb0774e`, both pushed.
- Workflow https://github.com/oc-create-deploy/2048/actions/runs/46475686253 succeeded on standard macos-26-intel: analyzer clean, 24 tests passed, signed archive/export and upload succeeded. ARM run 46473707661 was cancelled while unassigned, before any upload; not a source or Apple failure.
- Apple upload/build `4ab61f97-947c-4267-891c-e016ebed2ee4`: COMPLETE/VALID; membership in existing internal group inn verified, internal state IN_BETA_TESTING. English notes updated. No external/public submission or new invitations. Only advisory90725 concerns April2027's future iOS27 SDK requirement; iOS26.5 upload accepted.
- Main menu/level selection/Help; clean fixed gameplay; supplied production rewarded unit gates one Hint/Undo per earned reward; animated scenery, slides/merges/gates/ice. Saves/campaign unchanged. Support/privacy pages updated. Native device installation, ad fill and reward callback delivery unobserved; tests use injected outcomes, not live ads.
- Temporary local renderer/screenshots/check outputs, build output and ASC helper/receipt removed after recording. Unrelated REVIEW_ANALYSIS.md preserved.


## Build 14 candidate — cartoon branding
Version1.1.0(14), updated main-menu logo and matching cartoon launcher assets. No mechanics/save/ad changes. Local analyzer, menu smoke/render and iOS icon dimension/opacity checks passed. Final TestFlight receipt pending.


## Verified cartoon branding — TestFlight 1.1.0 (14), 2026-11-30
- Source `c1d72694fc4b64e4098080ab13f7897af76a449c` pushed. Workflow https://github.com/oc-create-deploy/2048/actions/runs/46480638419 succeeded on standard Intel macOS26: analyzer clean, 24 checks passed, signed archive/export and upload succeeded.
- Apple build/upload `4f3c217b-bda0-4d88-a9b5-d9fb43193bed` COMPLETE/VALID; existing internal group inn membership verified, internal state IN_BETA_TESTING; English beta notes updated. First association attempt immediately after VALID returned422; after45s, membership and beta state verified successfully. Do not create a replacement group/build for this transient import timing issue. Only advisory90725 concerns April2027 SDK requirements; current iOS26.5 upload accepted.
- Matching cartoon main-menu logo and launcher icon shipped; no gameplay, save or advertising behavior changes. Actual tester device installation unobserved. No public/external submission or tester invitations.
- Temporary preview/check/build outputs, ASC helper/receipt and temporary renderer tooling removed after inspection; distribution source/assets retained, unrelated REVIEW_ANALYSIS.md untouched.


## Verified TestFlight 1.1.0 (15) — 2026-12-01
- Source5f28610; successful workflow https://github.com/oc-create-deploy/2048/actions/runs/46601411374. Apple build351f778b-c619-4e18-8055-e62d13c29543 COMPLETE/VALID/IN_BETA_TESTING; existing internal groupinn membership verified; English notes updated. No public/external submission or invitations. Advisory90725 concerns futureApril2027 SDK requirements, current build accepted.
- Licenses menu button removed, bundled attributions retained; Privacy and required Ad privacy choices now below level selection. Website deployment39a12184 live: Contact/Other data/old-name alias removed from Merge Routes privacy. ETF Radar email removed across shared game pages and generator, no replacement address invented. HTTP200/HTML/nosniff and changed content verified.
- Local analyzer and focusedmenu/Help smoke passed; initial smoke/upload attempt failed due to full disk, recovered after cleaning disposable npm cache and incomplete installer. No app source error. Local temporary smoke log/build outputs and ASC helper/receipt removed after inspection. REVIEW_ANALYSIS.md preserved.


## Verified TestFlight 1.1.0 (16) — 2026-12-01
- Final source277136e (UI1094c2d plus bounded smoke fixture); successful workflow https://github.com/oc-create-deploy/2048/actions/runs/46621054716: analyzer clean,24 checks passed, signed archive/export/upload succeeded. First run46619776240 failed before upload on a slow hint fixture; retained lightweight uncached-isolate coverage instead without changing production search caps.
- Apple build/uploadc2bbe844-caf3-4752-9d74-33e96d5bce22 COMPLETE/VALID; existing internal groupinn membership verified, internal state IN_BETA_TESTING. English notes updated. No public/external submission or tester invitations. Advisory90725 only concerns April2027 SDK requirements; current upload accepted.
- Privacy final Help footer; framed Help without app branding; level-list bottom fade/end spacing; amber selected state/check/semantics; textured ice/stone and separate normal-colored lightly frosted/slippery block above ice. Reduced-motion support, campaign/saves/rules/rewards preserved. Local10 checks/render review passed incl320×568 Help; native24 passed. Actual tester device installation unobserved.
- Site instructions updated for relocated Privacy: existing Pages deployment47157f79, live privacy/support HTTP200 and expected content verified. Temporary local renders/tests/check logs/build output and ASC helper/receipt removed; unrelated REVIEW_ANALYSIS.md preserved.


## Build17 candidate — Endless and Help
Seeded validated Endless mode with separate saves, reproducible current definitions, background prefetch and rewarded hints. Compact non-scrolling Help, small bottom-right Privacy, outside/stone deselection and one loss retry action. Local generator/save/UI/render checks passed. Final signed/Apple/internal-group receipt pending.


## Verified Endless release — TestFlight 1.1.0 (17), 2026-12-01
- Source9d3c1ac0a51078eb80a31c039acd9d13d54ef23a pushed. Workflow https://github.com/oc-create-deploy/2048/actions/runs/46630785046 succeeded on standard Intel macOS26: analyzer clean,30 checks passed, signed archive/export/upload succeeded.
- Apple build/upload301a8001-b96b-4029-9a5a-0b5838344ec2 COMPLETE/VALID; existing internal groupinn membership verified, internal state IN_BETA_TESTING; English beta notes updated. No public/external submission or new testers. Only advisory90725 concerns future April2027 SDK requirements; current upload accepted. Actual tester-device installation unobserved.
- Endless menu entry with independent saved seed/current definition/board, known validated witnesses, background next-two prefetch and bounded fallback. 288 distinct generated fixtures reproduced/replayed; model/save/isolate/custom-hint/reward/progression/restart/relaunch/Campaign-isolation checks passed. Existing Campaign preserved.
- Help titles/Learn by doing/vertical scroll removed, shorter instructions, tiny bottom-right Privacy. Outside/stone deselection (including practice), loss single Try again. Real-font menu/Endless/small Help/tools renders inspected; unsupported infinity text and tiny-font inheritance corrected before release.
- Existing website updated for Endless/local saves, deployment0ca479cd; live home/support/privacy HTTP200 and Endless wording verified. Temporary local previews/check logs/build outputs and release helper/receipt removed after recording. Unrelated REVIEW_ANALYSIS.md preserved.


## Build18 / listing refresh candidate
Centered custom identity and cleaner menu, dedicated https://merge-routes.pages.dev links, updated1.1.0 rejected draft metadata. Existing Classic screenshots awaiting fresh native replacements; App Privacy web labels pending signed-in session. Review submission/release remains unchanged. Capture and final signed/Apple/group receipts follow.


## Verified TestFlight18 / listing refresh — 2026-12-01
- App source79017057c3e73024575358dbb3c059446d0e7f8e; signed workflow https://github.com/oc-create-deploy/2048/actions/runs/46637925454 succeeded. Apple upload COMPLETE, buildd0c56fb7-d24a-423b-8bef-b3e7882e731c VALID; existing internal groupinn membership and IN_BETA_TESTING verified. Build18 selected into existing1.1.0 draftb0eac00a-5931-4226-b69a-50cbb0913d18; subsequent read-back is PREPARE_FOR_SUBMISSION (Apple transitioned it from REJECTED after edits/build selection), with no public review submission. Advisory90725 is the future April2027 SDK requirement, not a rejection.
- Centered custom merge emblem and original route-built MERGE ROUTES lettering; menu route heading/count/progress removed. Dedicated merge-routes.pages.dev root/privacy/support/app-ads verified; legacy privacy redirects.
- App information, subtitle, English description/keywords/promo, support/marketing/privacy URLs, copyright, beta description/review notes and advertising age declaration updated and read back. Public canonical copy in store-assets/merge-routes/listing.json; private reviewer contacts retained, never copied into repository.
- Initial native capture46637930864 passed navigation but failed visual acceptance: first frame was captured after navigation, and native Google test banners appeared. None uploaded. Capture01306c2 now waits for host acknowledgement before navigating and exercises the actual shipped ad-unavailable state using temporary runner DNS blocking (restored afterward); no production UI or ad behavior changed. Replacement run46656105120 pending inspection. Old3 Classic screenshots remain until verified new assets are COMPLETE.
- App Privacy data labels remain unverified/blocked at Apple login. Public API does not expose the questionnaire; signed-in browser requested. Do not represent advertising age flag or policy-page edits as a privacy-label update.


## Screenshot replacement verified — 2026-12-01
- Corrected real native run https://github.com/oc-create-deploy/2048/actions/runs/46656105120 succeeded. All5 captures1320×2868, fully opaque; contact sheet inspected: correct centered identity/menu, Campaign2, Campaign4 ice/arrows, seededEndless1 and playableIceHelp, no loading/consent/test-ad contamination. Existing offline/no-fill behavior exercised with runner ad DNS unavailable, no production UI edits.
- Converted only RGBA→RGB after alpha255 verification. Uploaded5 new screenshots to existing APP_IPHONE_67 set3d52ce43-2756-42fe-9be0-3299645b02f8. All5 COMPLETE before deleting3 explicit Classic assets. Final order01→05, count5, serverMD5 matches distribution files. Receipt and images in store-assets/merge-routes/1.1.0.
- Final draft1.1.0 PREPARE_FOR_SUBMISSION with selectedbuild18 read back. No public review submitted. App Privacy questionnaire handed to user; official Ads13.11–13.13/UMP3.1 manifests audited, but runtime DeviceID tracking interpretation unresolved. Do not equate SDK declarations with a completed runtime audit.
- Privacy wording clarified (no blanket tracking-identifier assurance), deployed newdomain d70d40e7; live text verified. No extra app binary needed.


## Concise product metadata review — 2026-12-01
- Reviewed current App Store and TestFlight English text, including manual remote edits. Replaced the store description with367-character player-facing copy; subtitle “Merge blocks. Find the route.”, short Campaign/Endless promotion and focused keywords. Kept a brief factual banner/rewarded-ad disclosure.
- Removed generation/validation details, save internals, comparisons, repeated promises and lengthy mechanic explanations. TestFlight description matches store copy; build18 notes now only logo/title and level-selection changes. Reviewer notes retain only sign-in, navigation and ad/reward requirements. Required contacts, policy/support URLs, categories and privacy declarations left unchanged.
- Six resources PATCHed and GET-verified. First subtitle PATCH returned Apple500; reconciled state and successful retry. Five screenshots still COMPLETE, build18 still selected, draft PREPARE_FOR_SUBMISSION. No binary rebuild or review submission. Public canonical copy in store-assets/merge-routes/listing.json.
