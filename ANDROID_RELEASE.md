# Android preparation

Android uses the existing Flutter app and Google Mobile Ads plugin. Consent gates banners and rewarded actions on both mobile platforms. Production IDs are platform-specific; debug builds or MERGE_TEST_ADS=true select Google's platform-specific test units. Hint and Undo still require one earned SDK reward; dismissal/failure grants nothing. iOS identifiers and behavior are unchanged.

The Android app ID is configured in android/app/src/main/AndroidManifest.xml; Android banner/rewarded IDs are in lib/route_ad_units.dart. Publisher identifiers are public app configuration, not login credentials.

## Build check
Run the manual Android build check workflow. It creates a debug-signed test-ad APK for installation, not a Google Play release. Artifact retention is two days. Compile success is not device/ad-fill/reward-callback verification.

## Before Google Play upload
- Obtain Play Console access and check whether an existing Merge Routes app/package exists. Current inherited package is com.gamedevplayable.ttte; do not change an existing published identity blindly.
- Set up or recover the upload key for the confirmed package. Release builds reject missing signing configuration instead of falling back to debug keys. Supply MERGE_ANDROID_KEYSTORE (absolute local keystore path), MERGE_ANDROID_STORE_PASSWORD, MERGE_ANDROID_KEY_ALIAS and MERGE_ANDROID_KEY_PASSWORD through protected CI/environment configuration. Never commit the keystore or passwords.
- Build a signed release AAB with MERGE_TEST_ADS=false, verify its certificate/package/version, then upload to an authorized internal-testing track first.
- Verify on an Android device: startup/onboarding, Campaign/Endless saves, back navigation, board fit, consent, banner layout, earned versus cancelled rewarded actions. Use test ads for validation.
- Complete Google Play Data Safety/ads/content declarations for the actual Android SDK and publisher configuration. The earlier iOS SDK manifest audit is not an Android Data Safety declaration. Configure regional consent messages and app readiness in AdMob.

References: https://developers.google.com/admob/flutter/quick-start and https://developers.google.com/admob/flutter/test-ads.

## Build troubleshooting
The initial Android compile (run47098572054) exhausted the inherited1536MB Java heap in JetifyTransform on Flutter engine jars. All current plugins use AndroidX; disabled obsolete Jetifier rewriting and raised Gradle heap to4GB with two workers. This is build configuration, not a failed gameplay or ad-reward check.

## Verified Android test build — 2026-12-03
- Sources324c6b7 (Android AdMob/signing guard) and15dd25d (Gradle memory/Jetifier fix) pushed. Local analyzer, two ad-routing checks and existing menu smoke passed.
- https://github.com/oc-create-deploy/2048/actions/runs/47099500806 completed successfully: focused checks, native Android debug compile and artifact upload. Artifact15714468982 `merge-routes-android-test-apk`, archive80858598bytes, GitHub archive digestsha256:c9d80d262ac0caa982e1df8770781a879b433db2184c4fad3ecf7fcf352975a1. Remote retention2days; no local APK archive retained. This is a debug-signed test-ad build, not a Play-ready release or proof of device/ad/consent/reward behavior.
- Previousrun47098572054 failed with the inherited Javaheap/Jetifier problem before producing a verified APK. Correctedrun passed. No Play upload or signing-key creation occurred.
- Google web sign-in rejected the managed browser before a passkey prompt. Await a user-connected signed-in browser or Play API service-account JSON with app-scoped rights. Confirm existing app/package and upload key before signing a release.

## Signed Android bundle — 2026-12-03
- Source `7a945676f8c3f5a85f34ba9138a44893d12d3c34`; version 1.1.0 (18), package `com.gamedevplayable.ttte`, non-debuggable, production Android ad units.
- [Signed build run](https://github.com/oc-create-deploy/2048/actions/runs/47101504733) passed. Signature, upload-certificate match, merged package, non-debuggable flag and Android AdMob app ID checked in CI. Downloaded bundle size/hash and signing certificate independently read back locally.
- Bundle: 53,311,480 bytes; SHA256 `8203b11278a97cfaa0234d0955f5e170000c4371102ccec1adffc09d4fc8d3d7`.
- [Distribution artifact](https://github.com/oc-create-deploy/2048/actions/runs/47101504733/artifacts/15716480841) contains AAB and receipt, three-day remote retention. A durable local distribution copy is preserved outside git. Private upload key is retained securely; signing passwords and service-account key must never be committed.
- User created the Play Console draft and provided its URL. Service-account OAuth succeeded; app-specific API draft edit, bundle/track/listing reads succeeded. Empty tracks and no bundles were observed. Inspection edit was discarded. Actual device/ad/consent/reward verification remains outstanding.

## Play internal-testing draft saved — 2026-12-03
- The newly created app accepted the first bundle through the API in practice; a manual initial Console upload was not needed here. This corrects the earlier conservative bootstrap instruction based on the general Edits guide.
- Bundle 18 uploaded with the exact verified SHA256 above. Internal track updated to `draft`, validated, committed and read back from a fresh edit: internal release `1.1.0 (18)` remains `draft`; production/beta/alpha tracks have no releases.
- Commit initially rejected `changesNotSentForReview=true` because this app requires the parameter omitted. Retried only after asserting draft status; used `ERROR_IF_IN_REVIEW`. Commit succeeded. No completed track release or rollout was requested; no tester availability is claimed.
- Service-account authentication and app edit/upload rights are now verified. Remaining Console setup includes app-content/Data Safety/ads/age-rating declarations, listing/assets and tester setup. Native Android device behavior remains unverified.

## Google Play listing preparation — 2026-12-03
- Concise en-US title, short/full description and dedicated product website prepared. Product icon512x512 and feature graphic1024x500 rendered from existing editable branding; no unrelated contact address invented.
- [Native Android screenshots](https://github.com/oc-create-deploy/2048/actions/runs/47104890506) passed on Pixel6/API35: actual menu, Campaign level2, ice/arrows level4, Endless and playable Help. Real route solutions earned the Campaign unlocks. Offline/no-fill behavior avoided test-ad banners; no screenshot-only UI or reward grants. All five1080x2400 frames inspected. Opaque alpha removed losslessly for24-bit PNG delivery. Store distribution assets and compact receipt retained under store-assets/merge-routes/android; downloaded temporary capture folder removed.
- Copy, website, icon, feature graphic and five phone screenshots uploaded into an uncommitted Play edit, then read back with1/1/5 image counts. **NOT saved:** validation returned403 because Play requires a public contact email. User was asked which email to display; no answer received. Retained current edit identifier privately for continuation; prepared source assets allow recreating it after expiry. Do not claim the listing is live/saved. Internal1.1.0(18) remains draft.
- Privacy page platform wording now covers both iOS and Android. Its dedicated site deployment excludes the legacy-host _redirects file. An initial direct upload mistakenly included self-redirects; corrected immediately. Final root/privacy/support200, unknown404, one heading/page, no scripts, nosniff verified. Reusable safe publishing script: scripts/publish-merge-site.py. No Data Safety or age-rating certification submitted.
- Remaining Console-only information includes privacy-policy URL https://merge-routes.pages.dev/privacy/, app-content/ads/Data Safety/target-audience/rating declarations and testing setup. A support email is required before committing the product listing.

## Google Play product listing saved — 2026-12-03
User supplied public support email contact@globalistallc.com. Recreated the expired edit, uploaded the prepared copy/icon/feature graphic/five native phone screenshots, set contact email and product website, validated and committed successfully. Fresh edit readback verified email, copy, all seven assets and internal1.1.0(18) still draft; production has no release. Supplied service-account credential used privately. Listing save blocker resolved. App-content/ads/Data Safety/target audience/rating/privacy-link declarations, tester setup and actual ad/reward verification remain before distribution. No testing rollout or public release performed.

## Remaining declaration access check
Live Android Publisher discovery exposes Data Safety CSV upload and Google-Group tester management, but not the ordinary privacy URL/ads/rating/target-audience Console forms. Checked browser profiles: managed sign-in remains rejected, user/chrome unconnected. Prepared console-fields.md and Android-specific Data Safety draft; public sample rejected400 for missing current account-creation field. No Data Safety save claimed; obtain current app CSV or signed-in browser. Internal release remains draft.

## Proappic Android SDK candidate — 2026-12-10

User authorized adding Proappic SDK and checking attribution; approved merge-routes.proappic.com permanent domain. Live Play API readback confirmed production and internal1.1.0(18) completed. New1.1.1(19) integrates the private pinned Android SDK through an app-lifetime Application owner, with durable SDK installs/app_open events and no new advertising identifiers. Public app repository does NOT contain the proprietary SDK source; CI retrieves the pinned private repo via a read-only deploy key. Admin/backend credentials are never shipped.

Sourcebec761384eadb3cfcd5f97b7c476bc6698fb650f. GeneralCI48496639303, signed build48496639566 and actual emulator48496643883 all passed. Independently checked bundletool validation, signature, package/version, non-debuggable flag, Application class and expected app-scoped SDK resource values. Signed AAB is retained outside git in workspace releases/merge-routes/1.1.1-19. SHA256525a6d6cd8e1337ca0752a9dd531b0ecfe5117aad2a2b6fdd1c032040c978dd5,53318824bytes.

Real Android emulator sent to live HTTPS: one unmatched install and two distinct app_open events; restart retained the same SDK installation identity. Backend rows and accepted-request counters independently matched the emulator receipt. Sideload delivery is NOT Google Play/referrer or non-organic attribution proof. There is no connected physical Android node. First SDK activation on an existing app is a measurement registration, not independent proof of a fresh app download.

Play bundle19 uploaded, edit validated/committed, fresh-edit readback verified internal19draft plus existing internal18completed; production18/alpha/beta unchanged. API rejected changesNotSentForReview as unsupported; omitted only that parameter after rechecking the sole change was internal draft19 and retained ERROR_IF_IN_REVIEW. No rollout or tester distribution. Actual Play-referrer verification awaits authorized release and fresh Play install using the prepared validation campaign.

Public privacy disclosure updated and verified390/1200px at https://merge-routes.pages.dev/privacy/. No iOS attribution/native release changes. Raw QA artifacts removed after inspection; compact receipts and PROAPPIC-STATUS.json retained.

## Internal SDK test release authorized — 2026-12-10

Alex replied Release to the explicit internal-testing proposal. Published existing verified bundle19 to internal track completed; fresh edit readback confirmed internal19completed, production18/alpha/beta unchanged and exact bundle hash retained. ERROR_IF_IN_REVIEW guard preserved. Existing internal18 was superseded by19, not a public rollout. Google Groups count0 does not establish Console email-list membership. Actual tester availability/Play propagation remains unverified. Tester opt-in and campaign link are in proappic-internal-release-receipt.json. Fresh genuine Play install/open still needed before claiming campaign attribution.
